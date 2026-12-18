#!/usr/bin/env bash
# Installation, Lint, Tests und (optional) Export für Drachengame.
# Aufruf aus beliebigem Ordner: bash scripts/check.sh
set -euo pipefail
cd "$(dirname "$0")/.."

GODOT_VERSION="4.4.1-stable"
GODOT_ZIP="Godot_v${GODOT_VERSION}_linux.x86_64.zip"
GODOT_SHA512="ef4e76880a514257175544952c61191106fdef3095b909bafed9fcbeb230c3e5533920a0f3012882dd4bbde83028a67549825794e2d2c3cf76eba7918b71370e"
GODOT_URL="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}/${GODOT_ZIP}"
GODOT="build/godot"

mkdir -p build
touch build/.gdignore
python3 scripts/check_assets.py

echo "== 1/6 Godot ${GODOT_VERSION} bereitstellen =="
if [ ! -x "$GODOT" ] || ! "$GODOT" --version | grep -q "^4.4.1"; then
  curl -fsSL --retry 3 -o "build/${GODOT_ZIP}" "$GODOT_URL"
  echo "${GODOT_SHA512}  build/${GODOT_ZIP}" | sha512sum -c -
  unzip -oq "build/${GODOT_ZIP}" -d build
  mv "build/Godot_v${GODOT_VERSION}_linux.x86_64" "$GODOT"
  chmod +x "$GODOT"
fi
"$GODOT" --version

echo "== 2/6 gdtoolkit aus requirements.txt (Hashes) installieren =="
if [ ! -x build/venv/bin/gdlint ]; then
  python3 -m venv build/venv
  build/venv/bin/pip install -q --require-hashes -r requirements.txt
fi

echo "== 3/6 Format und Lint =="
build/venv/bin/gdformat --check scripts tests tools
build/venv/bin/gdlint scripts tests tools

echo "== 4/6 OpenGL-Import und Headless-Tests =="
# Godot 4.4.1 benötigt beim GLB-Erstimport einen Grafiktreiber.
display=()
if command -v xvfb-run >/dev/null 2>&1; then
  display=(xvfb-run -a -s "-screen 0 1280x720x24")
elif [[ -z ${DISPLAY:-} && -z ${WAYLAND_DISPLAY:-} ]]; then
  echo "BLOCKIERT: Für GLB-Import und Render-Test wird xvfb-run oder ein Display benötigt." >&2
  exit 1
fi
"${display[@]}" "$GODOT" --audio-driver Dummy --rendering-driver opengl3 --import --path . 2>&1 | tee build/import-raw.log
# Godot probes Vulkan even during OpenGL import. Only classify the probe's
# own diagnostics as unavailable. Keep all other errors fatal.
missing_vk='no Vulkan devices|vulkan.*not supported|VK_ERROR_INCOMPATIBLE_DRIVER|Required extension VK_KHR_surface not found'
no_vk=false
if grep -Eqi "^ERROR: .*($missing_vk)" build/import-raw.log; then
  no_vk=true
  awk '/^ERROR: / {
    error=$0
    if (getline <= 0) {print error; exit}
    if ($0 !~ /drivers\/vulkan\/rendering_context_driver_vulkan.cpp/ ||
        (tolower(error) !~ pattern && error != "ERROR: Condition \"err != OK\" is true. Returning: err")) print error
  } {print}' pattern="$(echo "$missing_vk" | tr '[:upper:]' '[:lower:]')" build/import-raw.log > build/import.log
else
  cp build/import-raw.log build/import.log
fi
if grep -q "^SHADER ERROR" build/import.log; then exit 1; fi
if grep -qE "^(SCRIPT )?ERROR" build/import.log; then exit 1; fi
"$GODOT" --headless --fixed-fps 60 --path . -s tests/axe_test.gd 2>&1 | tee build/axe.log
grep -q "^AXE: OK" build/axe.log
if grep -qE "^(SCRIPT )?ERROR" build/axe.log; then exit 1; fi

LOG="build/test.log"
"$GODOT" --headless --fixed-fps 60 --audio-driver Dummy --path . -s tests/run_tests.gd 2>&1 | tee "$LOG"
grep -q "^TESTS: OK" "$LOG" || { echo "Tests nicht erfolgreich" >&2; exit 1; }
if grep -qE "^(SCRIPT |SHADER )?ERROR|^WARNING" "$LOG"; then
  echo "Fehler/Warnungen im Godot-Log" >&2
  exit 1
fi

echo "== 5/6 Mobile/Vulkan (A43–A53) =="
"$GODOT" --headless --fixed-fps 60 --path . -s tests/graphics_test.gd 2>&1 | tee build/graphics.log
grep -q "^GRAPHICS: OK" build/graphics.log
if grep -qE "^(SCRIPT |SHADER )?ERROR" build/graphics.log; then exit 1; fi

# Only a missing Vulkan backend may block A53. Never ignore shader or test failures.
if "$no_vk"; then
  echo "BLOCKIERT A53: kein Vulkan-Gerät, nur statische Zählung" >&2
elif "${display[@]}" "$GODOT" --path . --rendering-method mobile --rendering-driver vulkan \
  --audio-driver Dummy -s tests/render_check.gd 2>&1 | tee build/render.log; then
  grep -q "^Vulkan .*Forward Mobile" build/render.log
  grep -q "^RENDER: OK" build/render.log
  if grep -qE "^(SCRIPT |SHADER )?ERROR" build/render.log; then exit 1; fi
elif grep -Eqi "$missing_vk" build/render.log \
  && ! grep -Eq 'SHADER ERROR|SCRIPT ERROR|^FAIL' build/render.log; then
  echo "BLOCKIERT A53: kein Vulkan-Gerät, nur statische Zählung" >&2
else
  exit 1
fi

echo "== 6/6 Android-Export (A13) =="
if [[ ${EXPORT_ANDROID:-0} == 1 ]]; then
  bash scripts/export_android.sh
else
  echo "Android-Export übersprungen (EXPORT_ANDROID=1 nötig)." >&2
fi
echo "ALLE CHECKS OK"

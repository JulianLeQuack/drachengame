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
build/venv/bin/gdformat --check scripts tests
build/venv/bin/gdlint scripts tests

echo "== 4/6 Import und Tests (headless) =="
"$GODOT" --headless --import --path . 2>&1 | tee build/import.log
if grep -qE "^(SCRIPT )?ERROR" build/import.log; then exit 1; fi
LOG="build/test.log"
"$GODOT" --headless --fixed-fps 60 --audio-driver Dummy --path . -s tests/run_tests.gd 2>&1 | tee "$LOG"
grep -q "^TESTS: OK" "$LOG" || { echo "Tests nicht erfolgreich" >&2; exit 1; }
if grep -qE "^(SCRIPT )?ERROR|^WARNING" "$LOG"; then
  echo "Fehler/Warnungen im Godot-Log" >&2
  exit 1
fi

echo "== 5/6 Render-Messung (OpenGL unter xvfb) =="
if command -v xvfb-run >/dev/null 2>&1; then
  xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" --path . --disable-vsync --rendering-driver opengl3 \
    --audio-driver Dummy -s tests/render_check.gd 2>&1 | tee build/render.log
  grep -q "^RENDER: OK" build/render.log || { echo "Render-Messung fehlgeschlagen" >&2; exit 1; }
else
  echo "xvfb-run fehlt: Render-Messung übersprungen (A11 nur statisch geprüft)" >&2
fi

echo "== 6/6 Android-Export (A13) =="
if [ -n "${ANDROID_SDK_ROOT:-${ANDROID_HOME:-}}" ] && [ -n "${EXPORT_ANDROID:-}" ]; then
  "$GODOT" --headless --path . --export-debug "Android" build/drachengame-debug.apk
  size=$(stat -c %s build/drachengame-debug.apk)
  [ "$size" -lt 52428800 ] || { echo "APK >= 50 MB" >&2; exit 1; }
  echo "APK ok: ${size} Bytes"
else
  echo "Export übersprungen (EXPORT_ANDROID=1 und ANDROID_SDK_ROOT nötig). A13 bleibt dann ungeprüft." >&2
fi

echo "ALLE CHECKS OK"

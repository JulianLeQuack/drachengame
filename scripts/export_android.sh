#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sdk=${ANDROID_SDK_ROOT:-${ANDROID_HOME:?Android SDK fehlt}}
java_home=${JAVA_HOME:-$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")}
# Eigene Einstellungen lassen lokale Godot-Profile und private Schlüssel unberührt.
export XDG_CONFIG_HOME="$PWD/build/config"
mkdir -p "$XDG_CONFIG_HOME/godot"
base64 -d scripts/public-debug.p12.b64 > build/public-debug.p12
cat > "$XDG_CONFIG_HOME/godot/editor_settings-4.4.tres" <<SETTINGS
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/debug_keystore = "$PWD/build/public-debug.p12"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "android"
export/android/java_sdk_path = "$java_home"
export/android/android_sdk_path = "$sdk"
SETTINGS
apk=build/drachengame-debug.apk
build/godot --headless --path . --export-debug Android build/template.apk
tools=$(find "$sdk/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)
python3 scripts/android_manifest.py build/template.apk build/unsigned.apk
"$tools/zipalign" -f -P 16 4 build/unsigned.apk "$apk"
"$tools/apksigner" sign --ks build/public-debug.p12 --ks-pass pass:android --ks-key-alias androiddebugkey "$apk"
"$tools/apksigner" verify --print-certs "$apk" | tee build/certs.log
# Build Tools 35 und 37 verwenden unterschiedliche Präfixe für den Signierer.
digest=$(awk '/certificate SHA-256 digest:/ {print $NF}' build/certs.log | sort -u)
if [[ $digest != f036565ef1350ae653f0abed2b39e7e3814b0a53752f39d86a52e662211d9f44 ]]; then
  echo "Unerwartetes Debug-Zertifikat" >&2
  exit 1
fi
"$tools/aapt" dump badging "$apk" > build/badging.log
grep -F "package: name='com.drachengame.prototype'" build/badging.log | grep -F "versionCode='${APK_CODE:-1}'" | grep -F "versionName='${APK_VERSION:-0.1.0}'"
grep -Ex "native-code: 'arm64-v8a'[[:space:]]*" build/badging.log
grep -E "^(sdkVersion|minSdkVersion):'26'" build/badging.log
grep -F "uses-feature: name='android.hardware.vulkan.version' version='4198400'" build/badging.log
size=$(stat -c %s "$apk")
[ "$size" -lt 100000000 ] || { echo "APK >= 100 MB" >&2; exit 1; }
echo "APK ok: $size Bytes"

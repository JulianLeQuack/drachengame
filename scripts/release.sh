#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tag=${1:?Tag fehlt}
[[ $tag =~ ^v[[:alnum:]][[:alnum:].+_-]*$ ]] || { echo "Ungültiger Versionstag" >&2; exit 1; }
export APK_VERSION=${tag#v}
mkdir -p build
cp export_presets.cfg build/original-preset.cfg
trap 'cp build/original-preset.cfg export_presets.cfg' EXIT
sed -i "s/^version\/name=.*/version\/name=\"$APK_VERSION\"/" export_presets.cfg
export APK_CODE=${GITHUB_RUN_NUMBER:-1}
[[ $APK_CODE =~ ^[1-9][0-9]*$ ]] || exit 1
sed -i "s|^version/code=.*|version/code=$APK_CODE|" export_presets.cfg
EXPORT_ANDROID=1 bash scripts/check.sh
(
  cd build
  apk="drachengame-$tag-debug.apk"
  cp drachengame-debug.apk "$apk"
  sha256sum "$apk" > "$apk.sha256"
  sha256sum -c "$apk.sha256"
)

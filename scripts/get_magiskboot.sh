#!/usr/bin/env bash
# Download magiskboot (Linux x86_64) dari APK Magisk, versi dipin.
set -euo pipefail
OUT="${1:-$PWD/tools}"
VER="v27.0"
mkdir -p "$OUT"
if [ ! -x "$OUT/magiskboot" ]; then
  curl -fsSL -o "$OUT/magisk.apk" "https://github.com/topjohnwu/Magisk/releases/download/${VER}/Magisk-${VER}.apk"
  unzip -o -j "$OUT/magisk.apk" "lib/x86_64/libmagiskboot.so" -d "$OUT" >/dev/null
  mv "$OUT/libmagiskboot.so" "$OUT/magiskboot"
  chmod +x "$OUT/magiskboot"
  rm -f "$OUT/magisk.apk"
fi
echo "magiskboot siap: $OUT/magiskboot"

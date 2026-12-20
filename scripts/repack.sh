#!/usr/bin/env bash
# usage: repack.sh stock.img built_recovery.img out.img
# Ambil ramdisk TWRP dari hasil build, tempel ke image stock (kernel/dtb/header stock tetap).
set -euo pipefail
STOCK="$(readlink -f "$1")"
BUILT="$(readlink -f "$2")"
OUT="$(readlink -m "$3")"
MB="$(readlink -f "${MAGISKBOOT:-tools/magiskboot}")"
PART_SIZE="${PART_SIZE:-$(stat -c %s "$STOCK")}"
WORK="$(mktemp -d)"
mkdir -p "$WORK/built" "$WORK/stock"

echo ">> unpack image hasil build"
( cd "$WORK/built" && "$MB" unpack "$BUILT" )
[ -s "$WORK/built/ramdisk.cpio" ] || { echo "ERR: ramdisk.cpio tidak ada di image hasil build"; exit 1; }

echo ">> unpack image stock"
( cd "$WORK/stock" && "$MB" unpack "$STOCK" )

echo ">> ganti ramdisk + repack"
cp "$WORK/built/ramdisk.cpio" "$WORK/stock/ramdisk.cpio"
# buang kernel hasil unpack supaya magiskboot pakai byte kernel ASLI (nggak direkompres)
rm -f "$WORK/stock/kernel" "$WORK/stock/kernel_dtb"
( cd "$WORK/stock" && "$MB" repack "$STOCK" "$OUT" )

SZ="$(stat -c %s "$OUT")"
if [ "$SZ" -gt "$PART_SIZE" ]; then
  echo "ERR: hasil $SZ byte > partisi $PART_SIZE byte"; exit 1
fi
truncate -s "$PART_SIZE" "$OUT"
echo ">> selesai: $OUT ($SZ byte isi, dipad ke $PART_SIZE)"
sha256sum "$OUT"

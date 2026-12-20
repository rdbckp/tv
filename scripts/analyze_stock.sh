#!/usr/bin/env bash
# usage: analyze_stock.sh stock/recovery.img out_dir
# Bongkar recovery stock, tulis laporan ke out_dir/stock_info.txt
set -u
STOCK="$(readlink -f "$1")"
OUT="$(readlink -f "$2")"
MB="$(readlink -f "${MAGISKBOOT:-tools/magiskboot}")"
mkdir -p "$OUT/unpack" "$OUT/ramdisk"
REPORT="$OUT/stock_info.txt"
cd "$OUT/unpack" || exit 1

{
echo "== FILE"
sha256sum "$STOCK"
stat -c '%n = %s byte' "$STOCK"
echo
echo "== MAGISKBOOT UNPACK"
"$MB" unpack -h "$STOCK" 2>&1; echo "exit=$?"
echo
echo "== HEADER"
cat header 2>/dev/null || echo "(tidak ada file header)"
echo
echo "== HASIL UNPACK"
ls -l
echo
echo "== KERNEL"
file kernel 2>/dev/null || echo "(tidak ada kernel)"
python3 - <<'PY'
import re, zlib
try:
    d = open("kernel", "rb").read()
except Exception as e:
    print("baca kernel gagal:", e); raise SystemExit
def find(b):
    m = re.search(rb"Linux version [\x20-\x7e]{0,120}", b)
    return m.group(0).decode(errors="replace") if m else None
v = find(d)
if v:
    print("Linux version (raw):", v)
else:
    for m in re.finditer(rb"\x1f\x8b\x08", d):
        try:
            b = zlib.decompressobj(31).decompress(d[m.start():])
        except Exception:
            continue
        v = find(b)
        if v:
            print("Linux version (dari gzip @%d):" % m.start(), v)
            print("Image di dalam gzip:", "ARM64 (magic ARM\\x64)" if b[56:60] == b"ARM\x64" else "bukan arm64 Image / 32-bit")
            break
    else:
        print("Linux version: BELUM ketemu (kernel mungkin terkompres format lain)")
print("ukuran kernel:", len(d), "byte")
PY
echo
echo "== SECOND / DTB"
for f in second kernel_dtb extra recovery_dtbo dtb; do
  [ -e "$f" ] && { echo "-- $f:"; ls -l "$f"; file "$f"; }
done
[ -e second ] || [ -e kernel_dtb ] || [ -e dtb ] || echo "(tidak ada second/dtb terpisah; mungkin dtb nempel di kernel)"
echo
} > "$REPORT" 2>&1

# ramdisk
if [ -f ramdisk.cpio ]; then
  ( cd "$OUT/ramdisk" && cpio -idm --no-absolute-filenames --no-preserve-owner < ../unpack/ramdisk.cpio ) >/dev/null 2>&1 || true
  cd "$OUT/ramdisk" || exit 1
  {
  echo "== RAMDISK ISI (maks 2 level)"
  find . -maxdepth 2 | sort | head -n 300
  echo
  echo "== FSTAB / RC yang ada"
  ls -l ./*.rc ./*fstab* ./etc/*fstab* ./etc/*.fstab 2>/dev/null
  for f in ./etc/recovery.fstab ./etc/twrp.fstab ./fstab.* ./*.fstab ./etc/fstab*; do
    [ -f "$f" ] && { echo; echo "---- $f"; head -n 80 "$f"; }
  done
  echo
  for f in ./default.prop ./prop.default ./etc/prop.default; do
    [ -f "$f" ] && { echo "---- $f"; head -n 80 "$f"; }
  done
  echo
  echo "== INIT RC stock (lengkap)"
  for f in ./init.rc ./init.recovery.*.rc; do
    [ -f "$f" ] && { echo "---- $f"; cat "$f"; echo; }
  done
  echo "== ueventd.amlogic.rc (80 baris)"
  head -n 80 ./ueventd.amlogic.rc 2>/dev/null
  echo
  echo "== ls boot sbin lib etc vendor system res"
  ls -l boot sbin lib etc vendor system res 2>/dev/null
  echo
  echo "== file (arsitektur binary)"
  file sbin/recovery sbin/adbd sbin/systemcontrol_static sbin/remotecfg sbin/busybox sbin/sh boot/*.ko 2>/dev/null
  echo
  echo "== vermagic modul .ko"
  for ko in boot/*.ko; do [ -f "$ko" ] && { echo "$ko:"; strings -a "$ko" | grep -m2 -E "vermagic|depends"; }; done
  echo
  echo "== etc/mesondisplay.cfg"; head -n 60 etc/mesondisplay.cfg 2>/dev/null
  echo; echo "== etc/remote.conf (30 baris)"; head -n 30 etc/remote.conf 2>/dev/null
  echo; echo "== etc/recovery.kl (30 baris)"; head -n 30 etc/recovery.kl 2>/dev/null
  echo; echo "== sepolicy / file_contexts"; ls -l sepolicy file_contexts.bin property_contexts seapp_contexts 2>/dev/null
  } >> "$REPORT" 2>&1
else
  echo "== RAMDISK: tidak ada ramdisk.cpio hasil unpack" >> "$REPORT"
fi
echo "Laporan: $REPORT"

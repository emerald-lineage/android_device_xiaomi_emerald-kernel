#!/bin/bash
# B13 sub-batch 1 (5 modules):
#   mt6375 (mfd), mt6397 (mfd), mt63xx_debug (mfd),
#   mtk_heap_debug (dma-buf heaps), mtk_jpeg (media/platform/mtk-jpeg).
# B13 sub-batch 2 (5 modules):
#   mtk_cqdma (dma/mediatek), mtk_dramc (memory/mediatek),
#   mtk_dvfsrc_devfreq (devfreq), mtk_kpd (input/keyboard),
#   mtk_mbox_mailbox (mailbox).
# Build from the sources in src/, patch exported CRCs to the stock 305 values,
# reorder modinfo depends to stock, strip debug info and verify each .ko.
# Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b13/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b13-build):
#   vendor_ramdisk: mt6375 (mt6375.ko, dep —), mt6397 (mt6397.ko, dep —),
#                   mt63xx_debug (mt63xx-debug.ko, dep —),
#                   mtk_dramc (mtk_dramc.ko, dep —),
#                   mtk_dvfsrc_devfreq (mtk-dvfsrc-devfreq.ko, dep mtk-dvfsrc),
#                   mtk_kpd (mtk-kpd.ko, dep —),
#                   mtk_mbox_mailbox (mtk-mbox-mailbox.ko, dep —)
#   vendor_dlkm:    mtk_heap_debug (mtk_heap_debug.ko,
#                   dep system_heap,mtk_sec_heap,mrdump,monitor_hang),
#                   mtk_jpeg (mtk_jpeg.ko, dep mtk-icc-core,mtk-smi),
#                   mtk_cqdma (mtk-cqdma.ko, dep —)
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b13-build}
mkdir -p "$B"
LOG=${LOG:-$B/build-$(date +%Y%m%d).log}
exec > >(tee "$LOG") 2>&1
echo "=== $(date '+%F %T') b13 sub1 build"
OUT=${OUT:-/mnt/ssd/kernel-src/out}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
MKM=${MKM:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_modules}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/stock305/stock.symvers.all}
STOCK_RAMDISK=${STOCK_RAMDISK:-/mnt/ssd/kernel-src/stock-vramdisk}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
TOOLS=${TOOLS:-$HERE/../tools}
VERIFY=${VERIFY:-/home/ramdll/projects/emerald-build/tools/kernel-mod/verify_mod.py}
export PATH=/home/ramdll/lineage/prebuilts/clang/host/linux-x86/clang-r547379/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export B13=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="mt6375 mt6397 mt63xx_debug mtk_heap_debug mtk_jpeg mtk_cqdma mtk_dramc mtk_dvfsrc_devfreq mtk_kpd mtk_mbox_mailbox"
MODS=${@:-$ALL}

module_dir() { case $1 in
  mt6375) echo "mt6375/MTK_kernel_device_modules/drivers/mfd" ;;
  mt6397) echo "mt6397/MTK_kernel_device_modules/drivers/mfd" ;;
  mt63xx_debug) echo "mt63xx_debug/MTK_kernel_device_modules/drivers/mfd" ;;
  mtk_heap_debug) echo "mtk_heap_debug/MTK_kernel_device_modules/drivers/dma-buf/heaps" ;;
  mtk_jpeg) echo "mtk_jpeg/MTK_kernel_device_modules/drivers/media/platform/mtk-jpeg" ;;
  mtk_cqdma) echo "mtk_cqdma/MTK_kernel_device_modules/drivers/dma/mediatek" ;;
  mtk_dramc) echo "mtk_dramc/MTK_kernel_device_modules/drivers/memory/mediatek" ;;
  mtk_dvfsrc_devfreq) echo "mtk_dvfsrc_devfreq/MTK_kernel_device_modules/drivers/devfreq" ;;
  mtk_kpd) echo "mtk_kpd/MTK_kernel_device_modules/drivers/input/keyboard" ;;
  mtk_mbox_mailbox) echo "mtk_mbox_mailbox/MTK_kernel_device_modules/drivers/mailbox" ;;
esac; }

stock_dir() { case $1 in
  mt6375|mt6397|mt63xx_debug|mtk_dramc|mtk_dvfsrc_devfreq|mtk_kpd|mtk_mbox_mailbox) echo "$STOCK_RAMDISK" ;;
  mtk_heap_debug|mtk_jpeg|mtk_cqdma) echo "$STOCK_DLKM" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped" "$B/verify"; mkdir -p "$B/mods" "$B/stripped" "$B/verify"
  local d

  d=$B/mods/$(module_dir mt6375); mkdir -p "$d"
  cp "$MD/drivers/mfd/mt6375.c" "$d/"

  d=$B/mods/$(module_dir mt6397); mkdir -p "$d"
  cp "$MD/drivers/mfd/"{mt6397-core.c,mt6397-irq.c,mt6358-irq.c} "$d/"

  d=$B/mods/$(module_dir mt63xx_debug); mkdir -p "$d"
  cp "$MD/drivers/mfd/mt63xx-debug.c" "$d/"

  d=$B/mods/$(module_dir mtk_heap_debug); mkdir -p "$d"
  cp "$MD/drivers/dma-buf/heaps/"{mtk_heap_debug.c,mtk_heap.h,mtk_heap_priv.h,mtk_page_pool.h,mtk-deferred-free-helper.h} "$d/"

  d=$B/mods/$(module_dir mtk_jpeg); mkdir -p "$d"
  cp "$MD/drivers/media/platform/mtk-jpeg/"*.c "$MD/drivers/media/platform/mtk-jpeg/"*.h "$d/"

  d=$B/mods/$(module_dir mtk_cqdma); mkdir -p "$d"
  cp "$MD/drivers/dma/mediatek/mtk-cqdma.c" "$d/"

  d=$B/mods/$(module_dir mtk_dramc); mkdir -p "$d"
  cp "$MD/drivers/memory/mediatek/"{dramc.c,dramc_bin.c} "$d/"

  d=$B/mods/$(module_dir mtk_dvfsrc_devfreq); mkdir -p "$d"
  cp "$MD/drivers/devfreq/mtk-dvfsrc-devfreq.c" "$d/"

  d=$B/mods/$(module_dir mtk_kpd); mkdir -p "$d"
  cp "$MD/drivers/input/keyboard/mtk-kpd.c" "$d/"

  d=$B/mods/$(module_dir mtk_mbox_mailbox); mkdir -p "$d"
  cp "$MD/drivers/mailbox/mtk-mbox-mailbox.c" "$d/"

  for m in $ALL; do
    cp "$HERE/mk/$m.mk" "$B/mods/$(module_dir $m)/Makefile"
  done
}

build_one() {
  local m=$1 M=$B/mods/$(module_dir $1)
  echo "=== $m"
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$M" \
    DEVICE_MODULES_PATH="$DMP" MTK_PLATFORM=mt6789 DMP="$DMP" MKM="$MKM" \
    KBUILD_EXTRA_SYMBOLS="$SYMVERS" NOSTDINC_FLAGS="-nostdinc -I$DMP/include" clean >/dev/null 2>&1 || true
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$M" \
    DEVICE_MODULES_PATH="$DMP" MTK_PLATFORM=mt6789 DMP="$DMP" MKM="$MKM" \
    KBUILD_EXTRA_SYMBOLS="$SYMVERS" NOSTDINC_FLAGS="-nostdinc -I$DMP/include" modules -j4
}

prepare
for m in $MODS; do build_one "$m"; done

declare -A KO=( [mt6375]=mt6375 [mt6397]=mt6397 [mt63xx_debug]=mt63xx-debug [mtk_heap_debug]=mtk_heap_debug [mtk_jpeg]=mtk_jpeg [mtk_cqdma]=mtk-cqdma [mtk_dramc]=mtk_dramc [mtk_dvfsrc_devfreq]=mtk-dvfsrc-devfreq [mtk_kpd]=mtk-kpd [mtk_mbox_mailbox]=mtk-mbox-mailbox )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  stock=$(stock_dir $m)/$n.ko
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  python3 "$HERE/patch_depends_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done

# --- verify every .ko against the stock 305 module
echo
echo "=== verify_mod"
VJ=$B/verify; mkdir -p "$VJ"
ok=0; total=0
for m in $MODS; do
  n=${KO[$m]}
  vstock=$(stock_dir $m)/$n.ko
  total=$((total + 1))
  python3 "$VERIFY" "$B/stripped/$n.ko" --stock "$vstock" --json > "$VJ/$n.json" || true
  verdict=''; row=''
  read -r verdict row < <(python3 - "$VJ/$n.json" "$n" <<'PY'
import json, sys
name = sys.argv[2]
try:
    r = json.load(open(sys.argv[1]))
except Exception as ex:
    print('FAIL', f"{name}: FAIL (verify_mod: {ex})")
    sys.exit(0)
i, k, e = r['imports'], r['kcfi'], r['exports']
imp = f"{i['common']}/{i['stock']}"
if i['crc_diff'] or i['missing'] or i['extra']:
    imp += f" (crc-diff {len(i['crc_diff'])}, missing {len(i['missing'])}, extra {len(i['extra'])})"
kc = f"{k['common']}/{k['stock']} real-diff {len(k['real_diff'])}"
exp = f"{e['common']}/{e['stock']}"
if e['crc_diff'] or e['missing'] or e['extra']:
    exp += f" (crc-diff {len(e['crc_diff'])}, missing {len(e['missing'])}, extra {len(e['extra'])})"
ds, db = r['depends']['stock'], r['depends']['built']
dep = db or '—'
if ds != db:
    dep = f"'{db}' != stock '{ds}'"
print(r['verdict'], f"{name}: {r['verdict']} (имп. {imp}, kCFI {kc}, эксп. {exp}, depends {dep})")
PY
)
  echo "$row"
  if [ "$verdict" = OK ]; then ok=$((ok + 1)); fi
done
echo "ИТОГ: $ok/$total OK"
echo BUILD_OK

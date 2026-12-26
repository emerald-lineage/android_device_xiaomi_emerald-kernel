#!/bin/bash
# B05 mtk-misc (10 modules, wave of 2 batches): build from the sources in src/,
# patch exported CRCs to the stock 305 values and strip debug info.
# Batch 2 added: load_track, log_store, main2af, main3af, mainaf.
# Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b05_misc/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b05-misc-build):
#   vendor_ramdisk: hqsys_pcba, hqsysfs, irq-dbg, log_store
#   vendor_dlkm: iorap2, lm3643, load_track, main2af, main3af, mainaf
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b05-misc-build}
OUT=${OUT:-/mnt/ssd/kernel-src/out}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
MKM=${MKM:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_modules}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/stock305/stock.symvers.all}
STOCK_RAMDISK=${STOCK_RAMDISK:-/mnt/ssd/kernel-src/stock-vramdisk}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
TOOLS=${TOOLS:-$HERE/../tools}
export PATH=/home/ramdll/lineage/prebuilts/clang/host/linux-x86/clang-r547379/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export B05=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="hqsys_pcba hqsysfs iorap2 irq_dbg lm3643 load_track log_store main2af main3af mainaf"
MODS=${@:-$ALL}

module_dir() { case $1 in
  hqsys_pcba|hqsysfs) echo "$1/drivers/misc/hqsysfs" ;;
  iorap2) echo "iorap2/drivers/misc/xiaomi/iorap2" ;;
  irq_dbg) echo "irq_dbg/drivers/misc/mediatek/sda" ;;
  lm3643) echo "lm3643/drivers/misc/mediatek/flashlight/v4l2" ;;
  load_track) echo "load_track/drivers/misc/mediatek/performance/load_track" ;;
  log_store) echo "log_store/drivers/misc/mediatek/log_store" ;;
  main2af) echo "main2af/drivers/misc/mediatek/lens/vcm/proprietary/main2" ;;
  main3af) echo "main3af/drivers/misc/mediatek/lens/vcm/proprietary/main3" ;;
  mainaf) echo "mainaf/drivers/misc/mediatek/lens/vcm/proprietary/main" ;;
esac; }

src_subtree() { case $1 in
  hqsys_pcba|hqsysfs) echo drivers/misc/hqsysfs ;;
  iorap2) echo drivers/misc/xiaomi/iorap2 ;;
  irq_dbg) echo drivers/misc/mediatek/sda ;;
  lm3643) echo drivers/misc/mediatek/flashlight/v4l2 ;;
  load_track) echo drivers/misc/mediatek/performance/load_track ;;
  log_store) echo drivers/misc/mediatek/log_store ;;
  main2af) echo drivers/misc/mediatek/lens/vcm/proprietary/main2 ;;
  main3af) echo drivers/misc/mediatek/lens/vcm/proprietary/main3 ;;
  mainaf) echo drivers/misc/mediatek/lens/vcm/proprietary/main ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped"; mkdir -p "$B/mods" "$B/stripped"
  for m in $ALL; do
    local d=$B/mods/$(module_dir $m)
    mkdir -p "$d"
    cp -a "$MD/$(src_subtree $m)/." "$d/"
    cp "$HERE/mk/$m.mk" "$d/Makefile"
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

declare -A KO=( [hqsys_pcba]=hqsys_pcba [hqsysfs]=hqsysfs [iorap2]=iorap2 [irq_dbg]=irq-dbg [lm3643]=lm3643 [load_track]=load_track [log_store]=log_store [main2af]=main2af [main3af]=main3af [mainaf]=mainaf )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $m in
    hqsys_pcba|hqsysfs|irq_dbg|log_store) stock=$STOCK_RAMDISK/$n.ko ;;
    *) stock=$STOCK_DLKM/$n.ko ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

#!/bin/bash
# B04 mtk-misc (12 modules): build from the sources in src/, patch exported CRCs
# to the stock 305 values and strip debug info. Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b04_misc/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b04-misc-build):
#   vendor_dlkm: flashlight, flashlights-mt6789, gz_ipc_mod, gz_irq_mod,
#                gz_log_mod, gz_main_mod, gz_trusty_mod, gz_tz_system,
#                gz_virtio_mod, hf_manager
#   vendor_ramdisk: ffa_v11, hqsys_misc
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b04-misc-build}
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
MKM=${MKM:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_modules}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
STOCK_RAMDISK=${STOCK_RAMDISK:-/mnt/ssd/kernel-src/stock-vramdisk}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
TOOLS=${TOOLS:-$HERE/../tools}
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
export B04=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="ffa_v11 flashlight flashlights_mt6789 gz_ipc_mod gz_irq_mod gz_log_mod gz_main_mod gz_trusty_mod gz_tz_system gz_virtio_mod hf_manager hqsys_misc"
MODS=${@:-$ALL}

module_dir() { case $1 in
  ffa_v11) echo "ffa_v11/drivers/misc/mediatek/trusted_mem/ffa_v11" ;;
  flashlight|flashlights_mt6789) echo "$1/drivers/misc/mediatek/flashlight" ;;
  gz_*) echo "$1/drivers/misc/mediatek/geniezone" ;;
  hf_manager) echo "hf_manager/drivers/misc/mediatek/sensor/2.0/core" ;;
  hqsys_misc) echo "hqsys_misc/drivers/misc/hqsysfs" ;;
esac; }

src_subtree() { case $1 in
  ffa_v11) echo drivers/misc/mediatek/trusted_mem/ffa_v11 ;;
  flashlight|flashlights_mt6789) echo drivers/misc/mediatek/flashlight ;;
  gz_*) echo drivers/misc/mediatek/geniezone ;;
  hf_manager) echo drivers/misc/mediatek/sensor/2.0/core ;;
  hqsys_misc) echo drivers/misc/hqsysfs ;;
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

declare -A KO=( [ffa_v11]=ffa_v11 [flashlight]=flashlight [flashlights_mt6789]=flashlights-mt6789 \
  [gz_ipc_mod]=gz_ipc_mod [gz_irq_mod]=gz_irq_mod [gz_log_mod]=gz_log_mod \
  [gz_main_mod]=gz_main_mod [gz_trusty_mod]=gz_trusty_mod [gz_tz_system]=gz_tz_system \
  [gz_virtio_mod]=gz_virtio_mod [hf_manager]=hf_manager [hqsys_misc]=hqsys_misc )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $n in
    ffa_v11|hqsys_misc) stock=$STOCK_RAMDISK/$n.ko ;;
    *) stock=$STOCK_DLKM/$n.ko ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

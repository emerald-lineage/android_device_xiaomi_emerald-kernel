#!/bin/bash
# B03 (12 mtk-misc modules): build from the sources in src/, patch exported CRCs
# to the stock 305 values and strip debug info. Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b03/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b03-misc-build):
#   vendor_dlkm: ccci_ccif, ccci_dpmaif, ccci_fsm_scp, ccci_md_all, ccci_util_lib,
#                ccidvfs, ccmni, cpudvfs, cpuqos_v3, elliptic-ultrasound
#   vendor_ramdisk: clkbuf, extcon-mtk-usb
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b03-misc-build}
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
export B03=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="ccci_ccif ccci_dpmaif ccci_fsm_scp ccci_md_all ccci_util_lib ccidvfs ccmni clkbuf cpudvfs cpuqos_v3 elliptic_ultrasound extcon_mtk_usb"
MODS=${@:-$ALL}

module_dir() { case $1 in
  ccci_ccif) echo "ccci_ccif/drivers/misc/mediatek/eccci" ;;
  ccci_dpmaif) echo "ccci_dpmaif/drivers/misc/mediatek/eccci" ;;
  ccci_fsm_scp) echo "ccci_fsm_scp/drivers/misc/mediatek/eccci" ;;
  ccci_md_all) echo "ccci_md_all/drivers/misc/mediatek/eccci" ;;
  ccci_util_lib) echo "ccci_util_lib/drivers/misc/mediatek/ccci_util" ;;
  ccidvfs) echo "ccidvfs/drivers/misc/mediatek/cci_lite" ;;
  ccmni) echo "ccmni/drivers/misc/mediatek/ccmni" ;;
  clkbuf) echo "clkbuf/drivers/misc/mediatek/clkbuf" ;;
  cpudvfs) echo "cpudvfs/drivers/misc/mediatek/cpufreq_lite" ;;
  cpuqos_v3) echo "cpuqos_v3/drivers/misc/mediatek/cache-auditor" ;;
  elliptic_ultrasound) echo "elliptic_ultrasound/drivers/misc/mediatek/elliptic" ;;
  extcon_mtk_usb) echo "extcon_mtk_usb/drivers/misc/mediatek/extcon" ;;
esac; }

src_subtree() { case $1 in
  ccci_ccif|ccci_dpmaif|ccci_fsm_scp|ccci_md_all) echo drivers/misc/mediatek/eccci ;;
  ccci_util_lib) echo drivers/misc/mediatek/ccci_util ;;
  ccidvfs) echo drivers/misc/mediatek/cci_lite ;;
  ccmni) echo drivers/misc/mediatek/ccmni ;;
  clkbuf) echo drivers/misc/mediatek/clkbuf ;;
  cpudvfs) echo drivers/misc/mediatek/cpufreq_lite ;;
  cpuqos_v3) echo drivers/misc/mediatek/cache-auditor ;;
  elliptic_ultrasound) echo drivers/misc/mediatek/elliptic ;;
  extcon_mtk_usb) echo drivers/misc/mediatek/extcon ;;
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

declare -A KO=( [ccci_ccif]=ccci_ccif [ccci_dpmaif]=ccci_dpmaif \
  [ccci_fsm_scp]=ccci_fsm_scp [ccci_md_all]=ccci_md_all \
  [ccci_util_lib]=ccci_util_lib [ccidvfs]=ccidvfs [ccmni]=ccmni \
  [clkbuf]=clkbuf [cpudvfs]=cpudvfs [cpuqos_v3]=cpuqos_v3 \
  [elliptic_ultrasound]=elliptic-ultrasound [extcon_mtk_usb]=extcon-mtk-usb )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $m in
    clkbuf|extcon_mtk_usb) stock=$STOCK_RAMDISK/$n.ko ;;
    *) stock=$STOCK_DLKM/$n.ko ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

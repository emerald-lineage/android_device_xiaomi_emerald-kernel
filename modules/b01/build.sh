#!/bin/bash
# B01 (platform-mtk, 12 modules): build from the sources in src/, patch exported CRCs
# to the stock 305 values and strip debug info. Run inside the memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b01/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b01-build):
#   vendor_ramdisk: mt6789_dcm, mtk-cmdq-drv-ext, mtk_dcm, mtk-dvfsrc, mtk-mbox,
#                   mtk-mmdvfs, mtk-scpsys, mtk-scpsys-bringup, mtk-scpsys-mt6789, mtk-socinfo
#   vendor_dlkm:    mtk-dvfsrc-start, mtk-mbox, mtk-pm-domain-disable-unused
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b01-build}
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
export B01=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="mt6789_dcm mtk_cmdq_drv_ext mtk_dcm mtk_dvfsrc mtk_dvfsrc_start mtk_mbox mtk_mmdvfs mtk_pm_domain_disable_unused mtk_scpsys mtk_scpsys_bringup mtk_scpsys_mt6789 mtk_socinfo"
MODS=${@:-$ALL}

module_dir() { case $1 in
  mtk_dcm|mt6789_dcm) echo "$1/drivers/misc/mediatek/dcm" ;;
  mtk_cmdq_drv_ext) echo "mtk_cmdq_drv_ext/drivers/misc/mediatek/cmdq/mailbox" ;;
  *) echo "$1/drivers/soc/mediatek" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped"; mkdir -p "$B/mods" "$B/stripped"
  local d

  for m in mtk_dcm mt6789_dcm; do
    d=$B/mods/$(module_dir $m); mkdir -p "$d"
    cp "$MD/drivers/misc/mediatek/dcm/"*.c "$MD/drivers/misc/mediatek/dcm/include/"*.h "$d/"
  done

  d=$B/mods/$(module_dir mtk_cmdq_drv_ext); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/cmdq/mailbox/"*.h "$d/"
  cp "$MD/drivers/misc/mediatek/cmdq/mailbox/"{mtk-cmdq-mailbox-ext.c,mtk-cmdq-helper-ext.c,cmdq-util.c} "$d/"

  for m in mtk_dvfsrc mtk_dvfsrc_start mtk_mbox mtk_mmdvfs mtk_pm_domain_disable_unused \
           mtk_scpsys mtk_scpsys_bringup mtk_scpsys_mt6789 mtk_socinfo; do
    d=$B/mods/$(module_dir $m); mkdir -p "$d"
    cp "$MD/drivers/soc/mediatek/"*.c "$MD/drivers/soc/mediatek/"*.h "$d/"
  done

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

declare -A KO=( [mt6789_dcm]=mt6789_dcm [mtk_cmdq_drv_ext]=mtk-cmdq-drv-ext \
  [mtk_dcm]=mtk_dcm [mtk_dvfsrc]=mtk-dvfsrc [mtk_dvfsrc_start]=mtk-dvfsrc-start \
  [mtk_mbox]=mtk-mbox [mtk_mmdvfs]=mtk-mmdvfs \
  [mtk_pm_domain_disable_unused]=mtk-pm-domain-disable-unused \
  [mtk_scpsys]=mtk-scpsys [mtk_scpsys_bringup]=mtk-scpsys-bringup \
  [mtk_scpsys_mt6789]=mtk-scpsys-mt6789 [mtk_socinfo]=mtk-socinfo )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $m in
    mtk_dvfsrc_start|mtk_pm_domain_disable_unused) stock=$STOCK_DLKM/$n.ko ;;
    *) stock=$STOCK_RAMDISK/$n.ko ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

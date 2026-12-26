#!/bin/bash
# B09 (IOMMU/TCPC/USB, 12 modules): build from the sources in src/, patch
# exported CRCs to the stock 305 values and strip debug info.  Run inside the memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b09/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b09-build):
#   vendor_dlkm: iommu_gz
#   vendor_ramdisk: iommu_debug, pd_dbg_info, phy-generic, rt_pd_manager, rt-regmap,
#                   tcpc_ba41a, tcpc_class, tcpci_late_sync, tcpc_nu6601, tcpc_sc660x, usb_meta
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b09-build}
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
STOCK_RAMDISK=${STOCK_RAMDISK:-/mnt/ssd/kernel-src/stock-vramdisk}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
TOOLS=${TOOLS:-$HERE/../tools}
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
export B09=$HERE DMP DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
XD=$SRC/Xiaomi_Kernel_OpenSource

module_dir() { case $1 in
  iommu_debug|iommu_gz) echo "$1/drivers/misc/mediatek/iommu" ;;
  pd_dbg_info|rt_pd_manager|rt_regmap|tcpc_ba41a|tcpc_class|tcpci_late_sync|tcpc_nu6601|tcpc_sc660x)
    echo "$1/drivers/misc/hq_typec/tcpc" ;;
  phy_generic) echo "phy_generic/drivers/usb/phy" ;;
  usb_meta) echo "usb_meta/drivers/misc/mediatek/usb/usb_meta" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped"; mkdir -p "$B/mods" "$B/stripped"
  local d

  d=$B/mods/$(module_dir iommu_debug); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/iommu/"{iommu-debug.c,mtk-smmu-ela.c,iommu_debug.h,iommu_port.h,mtk-smmu-ela.h,mtk-iommu-util.h,smmu_reg.h} "$d/"
  mkdir -p "$B/mods/iommu_debug/drivers"
  ln -sfn "$DMP/drivers/iommu" "$B/mods/iommu_debug/drivers/iommu"

  d=$B/mods/$(module_dir iommu_gz); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/iommu/"{iommu_gz_dummy.c,iommu_gz_sec.c,iommu_gz_sec.h,iommu_pseudo.c,iommu_pseudo.h} "$d/"

  for m in pd_dbg_info rt_pd_manager rt_regmap tcpc_ba41a tcpc_class tcpci_late_sync tcpc_nu6601 tcpc_sc660x; do
    d=$B/mods/$(module_dir $m); mkdir -p "$d"
    cp -r "$MD/drivers/misc/hq_typec/tcpc/"{*.c,*.h,inc} "$d/"
  done

  d=$B/mods/$(module_dir phy_generic); mkdir -p "$d"
  cp "$XD/drivers/usb/phy/"{phy-generic.c,phy-generic.h} "$d/"

  d=$B/mods/$(module_dir usb_meta); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/usb/usb_meta/usb_meta.c" "$d/"

  for m in iommu_debug iommu_gz pd_dbg_info rt_pd_manager rt_regmap tcpc_ba41a \
           tcpc_class tcpci_late_sync tcpc_nu6601 tcpc_sc660x phy_generic usb_meta; do
    cp "$HERE/mk/$m.mk" "$B/mods/$(module_dir $m)/Makefile"
  done
}

build_one() {
  local m=$1 M=$B/mods/$(module_dir $1)
  echo "=== $m"
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$M" \
    DEVICE_MODULES_PATH="$DMP" MTK_PLATFORM=mt6789 DMP="$DMP" \
    KBUILD_EXTRA_SYMBOLS="$SYMVERS" NOSTDINC_FLAGS="-nostdinc -I$DMP/include" clean >/dev/null 2>&1 || true
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$M" \
    DEVICE_MODULES_PATH="$DMP" MTK_PLATFORM=mt6789 DMP="$DMP" \
    KBUILD_EXTRA_SYMBOLS="$SYMVERS" NOSTDINC_FLAGS="-nostdinc -I$DMP/include" modules -j4
}

prepare
ALL="iommu_debug iommu_gz pd_dbg_info phy_generic rt_pd_manager rt_regmap tcpc_ba41a tcpc_class tcpci_late_sync tcpc_nu6601 tcpc_sc660x usb_meta"
MODS=${@:-$ALL}
for m in $MODS; do build_one "$m"; done

declare -A KO=( [iommu_debug]=iommu_debug [iommu_gz]=iommu_gz [pd_dbg_info]=pd_dbg_info \
  [phy_generic]=phy-generic [rt_pd_manager]=rt_pd_manager [rt_regmap]=rt-regmap \
  [tcpc_ba41a]=tcpc_ba41a [tcpc_class]=tcpc_class [tcpci_late_sync]=tcpci_late_sync \
  [tcpc_nu6601]=tcpc_nu6601 [tcpc_sc660x]=tcpc_sc660x [usb_meta]=usb_meta )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $m in
    iommu_gz) stock=$STOCK_DLKM/$n.ko ;;
    *) stock=$STOCK_RAMDISK/$n.ko ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

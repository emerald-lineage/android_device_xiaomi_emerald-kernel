#!/bin/bash
# B10 (connectivity/iommu/interconnect, 12 modules): build from the sources in src/,
# patch exported CRCs to the stock 305 values and strip debug info. Run inside the
# memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b10/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b10-build):
#   vendor_dlkm: bt_drv_connac1x, connadp, connfem, iommu_test
#   vendor_ramdisk: iommu_secure, mmqos-common, mmqos-mt6789, mmqos_wrapper,
#                   mtk-emi, mtk-icc-core, mtk_iommu, mtk_iommu_util
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b10-build}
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
export B10=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
MKS=$SRC/MTK_kernel_modules

module_dir() { case $1 in
  iommu_secure|iommu_test|mtk_iommu_util) echo "$1/drivers/misc/mediatek/iommu" ;;
  mtk_iommu) echo "mtk_iommu/drivers/iommu" ;;
  mmqos_common|mmqos_mt6789) echo "$1/drivers/interconnect/mediatek" ;;
  mtk_emi) echo "mtk_emi/drivers/interconnect/mediatek" ;;
  mmqos_wrapper) echo "mmqos_wrapper/drivers/misc/mediatek/mmqos" ;;
  mtk_icc_core) echo "mtk_icc_core/drivers/misc/mediatek/mtk-interconnect" ;;
  connadp) echo "connadp/drivers/misc/mediatek/connectivity" ;;
  connfem) echo "connfem/connectivity/connfem" ;;
  bt_drv_connac1x) echo "bt_drv_connac1x/connectivity/bt/mt66xx/wmt" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped"; mkdir -p "$B/mods" "$B/stripped"
  local d

  for m in iommu_secure iommu_test mtk_iommu_util; do
    d=$B/mods/$(module_dir $m); mkdir -p "$d"
    cp "$MD/drivers/misc/mediatek/iommu/"{iommu-secure.c,iommu_secure.h,iommu_debug.h,iommu_test.c,mtk-iommu-util.c,mtk-iommu-util.h} "$d/"
  done

  d=$B/mods/$(module_dir mtk_iommu); mkdir -p "$d"
  cp "$MD/drivers/iommu/"{mtk_iommu.c,mtk_iommu.h} "$d/"

  for m in mmqos_common mmqos_mt6789; do
    d=$B/mods/$(module_dir $m); mkdir -p "$d"
    cp "$MD/drivers/interconnect/mediatek/"{mmqos-mtk.c,mmqos-hrt.c,mmqos-test.c,mmqos-mt6789.c,mtk-emi.c} "$d/"
    cp "$MD/drivers/interconnect/mediatek/"{mmqos-global.h,mmqos-mtk.h,mmqos-test.h,mmqos-vcp.h,mmqos-vcp-memory.h,mmqos-mmup.h,mmqos_events.h,mmqos_hrt_events.h} "$d/"
  done

  d=$B/mods/$(module_dir mtk_emi); mkdir -p "$d"
  cp "$MD/drivers/interconnect/mediatek/mtk-emi.c" "$d/"
  cp "$MD/drivers/interconnect/mediatek/"{mmqos-global.h,mmqos-mtk.h,mmqos-test.h,mmqos-vcp.h,mmqos-vcp-memory.h,mmqos-mmup.h,mmqos_events.h,mmqos_hrt_events.h} "$d/"

  d=$B/mods/$(module_dir mmqos_wrapper); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/mmqos/"{mmqos_wrapper.c,mmqos_wrapper.h,smi_master_port.h} "$d/"

  d=$B/mods/$(module_dir mtk_icc_core); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/mtk-interconnect/"{core.c,internal.h,mtk-interconnect.h,mtk-interconnect-provider.h,trace.h} "$d/"

  d=$B/mods/$(module_dir connadp); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/connectivity/common/"{connectivity_build_in_adapter.c,connectivity_build_in_adapter.h,wmt_build_in_adapter.c,wmt_build_in_adapter.h,conn_dbg.h} "$d/"
  cp "$MD/drivers/misc/mediatek/connectivity/power_throttling/"{adapter.c,core.c,conn_power_throttling.h} "$d/"

  d=$B/mods/$(module_dir connfem); mkdir -p "$d/include"
  cp "$MKS/connectivity/connfem/"{connfem_api.c,connfem_cfg.c,connfem_container.c,connfem_dt_parser.c,connfem_epaelna.c,connfem_module.c,connfem_sku.c,connfem_subsys_bt.c,connfem_subsys_common.c,connfem_subsys_wifi.c} "$d/"
  cp "$MKS/connectivity/connfem/include/"*.h "$d/include/"

  d=$B/mods/$(module_dir bt_drv_connac1x); mkdir -p "$d"
  cp "$MKS/connectivity/bt/mt66xx/wmt/"{stp_chrdev_bt.c,btmtk_dbg.c,btmtk_dbg_tp_evt_if.c,fw_log_bt.c,bt.h} "$d/"

  for m in iommu_secure mtk_iommu_util; do
    mkdir -p "$B/mods/$m/drivers"
    ln -sfn "$DMP/drivers/iommu" "$B/mods/$m/drivers/iommu"
  done

  for m in iommu_secure iommu_test mtk_iommu_util mtk_iommu mmqos_common mmqos_mt6789 \
           mtk_emi mmqos_wrapper mtk_icc_core connadp connfem bt_drv_connac1x; do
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
ALL="iommu_secure iommu_test mtk_iommu_util mtk_iommu mmqos_common mmqos_mt6789 mtk_emi mmqos_wrapper mtk_icc_core connadp connfem bt_drv_connac1x"
MODS=${@:-$ALL}
for m in $MODS; do build_one "$m"; done

declare -A KO=( [iommu_secure]=iommu_secure [iommu_test]=iommu_test \
  [mtk_iommu_util]=mtk_iommu_util [mtk_iommu]=mtk_iommu \
  [mmqos_common]=mmqos-common [mmqos_mt6789]=mmqos-mt6789 [mtk_emi]=mtk-emi \
  [mmqos_wrapper]=mmqos_wrapper [mtk_icc_core]=mtk-icc-core \
  [connadp]=connadp [connfem]=connfem [bt_drv_connac1x]=bt_drv_connac1x )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $m in
    bt_drv_connac1x|connadp|connfem|iommu_test) stock=$STOCK_DLKM/$n.ko ;;
    *) stock=$STOCK_RAMDISK/$n.ko ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

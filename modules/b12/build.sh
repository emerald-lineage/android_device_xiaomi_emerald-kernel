#!/bin/bash
# B12 (camera/platform-mtk/display, 12 modules): build from the sources in src/,
# patch exported CRCs to the stock 305 values and strip debug info. Run inside the
# memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b12/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b12-build):
#   vendor_dlkm: camera_mem, camera_rsc_isp6s, cmdq-sec-drv, devmpu, imgsensor_isp6s
#   vendor_ramdisk: cmdq-platform-mt6789, cmdq_helper_inf, device-apc-common,
#                   device-apc-mt6789, drm_dma_helper, mtk-mml, mtk_sync
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b12-build}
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
export B12=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ED=$SRC/emerald510/kernel
ALL="camera_mem camera_rsc_isp6s cmdq_helper_inf cmdq_platform_mt6789 cmdq_sec_drv device_apc_common device_apc_mt6789 devmpu drm_dma_helper mtk_mml mtk_sync imgsensor_isp6s"
MODS=${@:-$ALL}

module_dir() { case $1 in
  camera_mem) echo "camera_mem/drivers/misc/mediatek/camera_mem" ;;
  camera_rsc_isp6s) echo "camera_rsc_isp6s/drivers/misc/mediatek/cameraisp/rsc" ;;
  cmdq_helper_inf) echo "cmdq_helper_inf/drivers/misc/mediatek/mdp" ;;
  cmdq_platform_mt6789) echo "cmdq_platform_mt6789/drivers/misc/mediatek/cmdq/mailbox" ;;
  cmdq_sec_drv) echo "cmdq_sec_drv/drivers/misc/mediatek/cmdq/mailbox" ;;
  device_apc_common) echo "device_apc_common/drivers/soc/mediatek/devapc" ;;
  device_apc_mt6789) echo "device_apc_mt6789/drivers/soc/mediatek/devapc" ;;
  devmpu) echo "devmpu/drivers/soc/mediatek/devmpu" ;;
  drm_dma_helper) echo "drm_dma_helper/Xiaomi_Kernel_OpenSource/drivers/gpu/drm" ;;
  mtk_mml) echo "mtk_mml/drivers/gpu/drm/mediatek/mml" ;;
  mtk_sync) echo "mtk_sync/drivers/gpu/drm/mediatek/mediatek_v2" ;;
  imgsensor_isp6s) echo "imgsensor_isp6s/imgsensor" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped"; mkdir -p "$B/mods" "$B/stripped"
  local d

  d=$B/mods/$(module_dir camera_mem); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/camera_mem/"{camera_mem.c,camera_mem.h} "$d/"

  d=$B/mods/$(module_dir camera_rsc_isp6s); mkdir -p "$d/isp_6s"
  cp "$MD/drivers/misc/mediatek/cameraisp/rsc/"{engine_request.c,engine_request.h} "$d/"
  cp "$MD/drivers/misc/mediatek/cameraisp/rsc/isp_6s/"{camera_rsc.c,camera_rsc.h} "$d/isp_6s/"

  d=$B/mods/$(module_dir cmdq_helper_inf); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/mdp/"*.h "$d/"
  cp "$MD/drivers/misc/mediatek/mdp/cmdq_helper_inf.c" "$d/"

  for m in cmdq_platform_mt6789 cmdq_sec_drv; do
    d=$B/mods/$(module_dir $m); mkdir -p "$d"
    cp "$MD/drivers/misc/mediatek/cmdq/mailbox/"*.h "$d/"
    cp "$MD/drivers/misc/mediatek/cmdq/mailbox/"{cmdq_sec_mtee.c,cmdq_sec_pkvm.c,cmdq-sec-mailbox.c,cmdq-sec-helper.c,cmdq-platform-mt6789.c} "$d/"
  done

  for m in device_apc_common device_apc_mt6789; do
    d=$B/mods/$(module_dir $m); mkdir -p "$d"
    cp "$MD/drivers/soc/mediatek/devapc/"{devapc-mtk-common.c,devapc-mtk-common.h,devapc-mtk-multi-ao.c,devapc-mtk-multi-ao.h,devapc-mt6789.c,devapc-mt6789.h} "$d/"
  done

  d=$B/mods/$(module_dir devmpu); mkdir -p "$d"
  cp "$MD/drivers/soc/mediatek/devmpu/"{devmpu.c,devmpu.h} "$d/"

  d=$B/mods/$(module_dir drm_dma_helper); mkdir -p "$d"
  cp "$SRC/Xiaomi_Kernel_OpenSource/drivers/gpu/drm/"{drm_gem_dma_helper.c,drm_fb_dma_helper.c} "$d/"

  d=$B/mods/$(module_dir mtk_mml); mkdir -p "$d"
  cp "$MD/drivers/gpu/drm/mediatek/mml/"*.c "$MD/drivers/gpu/drm/mediatek/mml/"*.h "$d/"

  d=$B/mods/$(module_dir mtk_sync); mkdir -p "$d"
  cp "$MD/drivers/gpu/drm/mediatek/mediatek_v2/"{mtk_sync.c,mtk_sync.h} "$d/"

  d=$B/mods/$(module_dir imgsensor_isp6s); mkdir -p "$d/inc" "$d/common/v1_1" "$d/isp6s"
  IS=$MD/drivers/misc/mediatek/imgsensor
  cp "$IS/inc/kd_imgsensor.h" "$d/inc/"
  cp "$IS/src/common/v1_1/"*.h "$IS/src/common/v1_1/"*.c "$d/common/v1_1/"
  cp -r "$IS/src/common/v1_1/camera_hw" "$d/common/v1_1/"
  cp -r "$IS/src/common/v1_1/n3d_fsync" "$d/common/v1_1/"
  cp -r "$IS/src/isp6s/"* "$d/isp6s/"
  EIS=$ED/drivers/misc/mediatek/imgsensor/src/common/v1_1
  for m in gc16b3_aac_front_mipi_raw gc16b3_ofilm_front_mipi_raw ov02b10_aac_macro_mipi_raw \
           ov02b10_truly_macro_mipi_raw ov08d10_aac_ultra_mipi_raw ov08d10_ofilm_ultra_mipi_raw \
           ov16a1q_aac_front_mipi_raw ov16a1q_ofilm_front_mipi_raw ov64b40_sunny_main_mipi_raw \
           s5khp3_ofilm_main_mipi_raw s5khp3_samsung_main_mipi_raw s5khpx_sunny_main_mipi_raw; do
    cp -r "$EIS/$m" "$d/common/v1_1/"
  done
  cp "$EIS/imgsensor_sensor_list.c" "$EIS/imgsensor_sensor_list.h" \
     "$EIS/imgsensor_pwr_seq.c" "$d/common/v1_1/"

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

declare -A KO=( [camera_mem]=camera_mem [camera_rsc_isp6s]=camera_rsc_isp6s \
  [cmdq_helper_inf]=cmdq_helper_inf [cmdq_platform_mt6789]=cmdq-platform-mt6789 \
  [cmdq_sec_drv]=cmdq-sec-drv [device_apc_common]=device-apc-common \
  [device_apc_mt6789]=device-apc-mt6789 [devmpu]=devmpu \
  [drm_dma_helper]=drm_dma_helper [mtk_mml]=mtk-mml [mtk_sync]=mtk_sync \
  [imgsensor_isp6s]=imgsensor_isp6s )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $m in
    camera_mem|camera_rsc_isp6s|cmdq_sec_drv|devmpu|imgsensor_isp6s) stock=$STOCK_DLKM/$n.ko ;;
    *) stock=$STOCK_RAMDISK/$n.ko ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

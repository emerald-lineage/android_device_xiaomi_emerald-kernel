#!/bin/bash
# B11 (camera/connectivity/wlan, 12 modules): build from the sources in src/,
# patch exported CRCs to the stock 305 values and strip debug info. Run inside the
# memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b11/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b11-build):
# all 12 modules go to vendor_dlkm: cam_qos, camera_dip_isp6s, camera_fdvt_isp51,
# camera_isp, fmradio_drv_mt6631_6635, gps_drv_stp, gps_pwr, mac80211, mddp,
# wlan_drv_gen4m_6789, wmt_chrdev_wifi, wmt_drv
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b11-build}
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
MKM=${MKM:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_modules}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
TOOLS=${TOOLS:-$HERE/../tools}
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
export B11=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
MKS=$SRC/MTK_kernel_modules
XOS=$SRC/Xiaomi_Kernel_OpenSource

module_dir() { case $1 in
  cam_qos|camera_isp) echo "$1/drivers/misc/mediatek/cameraisp/src/isp_6s" ;;
  camera_dip_isp6s) echo "camera_dip_isp6s/drivers/misc/mediatek/cameraisp/dip/isp_6s" ;;
  camera_fdvt_isp51) echo "camera_fdvt_isp51/drivers/misc/mediatek/cameraisp/fdvt/5.1" ;;
  mddp) echo "mddp/drivers/misc/mediatek/mddp" ;;
  fmradio_drv_mt6631_6635) echo "fmradio/connectivity/fmradio" ;;
  gps_drv_stp) echo "gps_drv_stp/connectivity/gps/gps_stp" ;;
  gps_pwr) echo "gps_pwr/connectivity/gps/gps_pwr" ;;
  wmt_chrdev_wifi) echo "wmt_chrdev_wifi/connectivity/wlan/adaptor/build/connac1x" ;;
  wmt_drv) echo "wmt_drv/connectivity/common" ;;
  wlan_drv_gen4m_6789) echo "wlan_drv_gen4m_6789/connectivity/wlan/core/gen4m" ;;
  mac80211) echo "mac80211/net/mac80211" ;;
esac; }

ALL="cam_qos camera_dip_isp6s camera_fdvt_isp51 camera_isp fmradio_drv_mt6631_6635 gps_drv_stp gps_pwr mac80211 mddp wlan_drv_gen4m_6789 wmt_chrdev_wifi wmt_drv"
MODS=${@:-$ALL}

prepare() {
  rm -rf "$B/mods" "$B/stripped"; mkdir -p "$B/mods" "$B/stripped"
  local d m

  for m in cam_qos camera_isp; do
    d=$B/mods/$(module_dir $m); mkdir -p "$d/inc"
    cp "$MD/drivers/misc/mediatek/cameraisp/src/isp_6s/$m.c" "$d/"
    cp "$MD/drivers/misc/mediatek/cameraisp/src/isp_6s/inc/"*.h "$d/inc/"
  done

  d=$B/mods/$(module_dir camera_dip_isp6s); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/cameraisp/dip/isp_6s/"{camera_dip.c,camera_dip.h} "$d/"

  d=$B/mods/$(module_dir camera_fdvt_isp51); mkdir -p "$d/inc"
  cp "$MD/drivers/misc/mediatek/cameraisp/fdvt/5.1/camera_fdvt.c" "$d/"
  cp "$MD/drivers/misc/mediatek/cameraisp/fdvt/5.1/inc/"*.h "$d/inc/"

  d=$B/mods/$(module_dir mddp); mkdir -p "$d"
  cp -r "$MD/drivers/misc/mediatek/mddp/"{ctrl,filter,include,usage} "$d/"

  d=$B/mods/$(module_dir fmradio_drv_mt6631_6635); mkdir -p "$d"
  cp -r "$MKS/connectivity/fmradio/"{core,chips,plat,inc,dummy.c} "$d/"

  d=$B/mods/$(module_dir gps_drv_stp); mkdir -p "$d"
  cp -r "$MKS/connectivity/gps/gps_stp/"{stp_chrdev_gps.c,stp_chrdev_gps2.c,gps_emi.c,fw_log_gps.c,gps.h,lna_ctrl} "$d/"

  d=$B/mods/$(module_dir gps_pwr); mkdir -p "$d"
  cp "$MKS/connectivity/gps/gps_pwr/gpspwr.c" "$d/"

  d=$B/mods/$(module_dir wmt_chrdev_wifi); mkdir -p "$d"
  cp "$MKS/connectivity/wlan/adaptor/"{wmt_cdev_wifi.c,wifi_pwr_on.c,wifi_pwr_on.h} "$d/"

  d=$B/mods/$(module_dir wmt_drv); mkdir -p "$d"
  cp "$MKS/connectivity/common/"*.h "$d/"
  cp -r "$MKS/connectivity/common/"{common_detect,common_main,debug_utility} "$d/"

  d=$B/mods/$(module_dir wlan_drv_gen4m_6789); mkdir -p "$d"
  cp -r "$MKS/connectivity/wlan/core/gen4m/." "$d/"

  d=$B/mods/$(module_dir mac80211); mkdir -p "$d"
  cp "$XOS/net/mac80211/"*.c "$XOS/net/mac80211/"*.h "$d/"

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

for m in $MODS; do
  ko=$B/mods/$(module_dir $m)/$m.ko
  stock=$STOCK_DLKM/$m.ko
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$m.ko"
  llvm-strip --strip-debug "$B/stripped/$m.ko"
done
echo BUILD_OK

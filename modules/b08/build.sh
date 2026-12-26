#!/bin/bash
# B08 (USB/UFS, 12 modules): build from the sources in src/, patch
# exported CRCs to the stock 305 values and strip debug info.  Run inside the memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b08/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b08-build):
#   vendor_dlkm: c2k_usb, c2k_usb_f_via_atc, c2k_usb_f_via_ets, c2k_usb_f_via_modem,
#                mtk_u_ether, mtk_usb_f_rndis, musb_boost
#   vendor_ramdisk: musb_hdrc, musb_main, phy-mtk-ufs, ufs-mediatek-dbg, ufs-mediatek-mod
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b08-build}
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
STOCK_RAMDISK=${STOCK_RAMDISK:-/mnt/ssd/kernel-src/stock-vramdisk}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
TOOLS=${TOOLS:-$HERE/../tools}
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
export B08=$HERE DMP DEVICE_MODULES_PATH=$DMP
# mi_ufs_trace.h uses ../../../kernel_device_modules-6.12/... relative to include/trace
[ -e /mnt/ssd/kernel-src/kernel_device_modules-6.12 ] || ln -s "$DMP" /mnt/ssd/kernel-src/kernel_device_modules-6.12

MD=$SRC/MTK_kernel_device_modules
XD=$SRC/Xiaomi_Kernel_OpenSource

module_dir() { case $1 in
  c2k_usb|c2k_usb_f_via_atc|c2k_usb_f_via_ets|c2k_usb_f_via_modem) echo "$1/drivers/misc/mediatek/usb/c2k_usb" ;;
  mtk_u_ether|mtk_usb_f_rndis) echo "$1/drivers/misc/mediatek/usb/usb_rndis" ;;
  musb_boost) echo "musb_boost/drivers/misc/mediatek/usb/usb_boost" ;;
  musb_hdrc) echo "musb_hdrc/drivers/misc/mediatek/usb/usb20" ;;
  musb_main) echo "musb_main/drivers/misc/mediatek/usb/usb20/musb_main" ;;
  phy_mtk_ufs) echo "phy_mtk_ufs/drivers/phy/mediatek" ;;
  ufs_mediatek_dbg|ufs_mediatek_mod) echo "$1/drivers/ufs" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped"; mkdir -p "$B/mods" "$B/stripped"
  local d

  for m in c2k_usb c2k_usb_f_via_atc c2k_usb_f_via_ets c2k_usb_f_via_modem; do
    d=$B/mods/$(module_dir $m); mkdir -p "$d"
    cp "$MD/drivers/misc/mediatek/usb/c2k_usb/"{f_rawbulk.c,f_via_atc.c,f_via_ets.c,f_via_modem.c,rawbulk.c,rawbulk_transfer.c,viatel_rawbulk.h} "$d/"
  done

  for m in mtk_u_ether mtk_usb_f_rndis; do
    d=$B/mods/$(module_dir $m); mkdir -p "$d"
    cp "$MD/drivers/misc/mediatek/usb/usb_rndis/"{u_ether.c,f_rndis.c,rndis.c,ndis.h,rndis.h,u_ether.h,u_ether_configfs.h,u_rndis.h} "$d/"
  done

  d=$B/mods/$(module_dir musb_boost); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/usb/usb_boost/"{musb_boost_common.c,usb_boost_plat.c,usb_boost.h} "$d/"

  d=$B/mods/$(module_dir musb_hdrc); mkdir -p "$d"
  cp -r "$MD/drivers/misc/mediatek/usb/usb20/"{*.c,*.h} "$d/"
  mkdir -p "$d/musb_main"
  cp "$MD/drivers/misc/mediatek/usb/usb20/musb_main/"{musb.c,musb_main.h} "$d/musb_main/"

  d=$B/mods/$(module_dir musb_main); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/usb/usb20/musb_main/"{musb.c,musb_main.h} "$d/"

  d=$B/mods/$(module_dir phy_mtk_ufs); mkdir -p "$d"
  cp "$XD/drivers/phy/mediatek/"{phy-mtk-ufs.c,phy-mtk-io.h} "$d/"

  for m in ufs_mediatek_dbg ufs_mediatek_mod; do
    d=$B/mods/$(module_dir $m); mkdir -p "$d"
    cp -r "$MD/drivers/ufs/"{*.c,*.h,mi_ufs,vendor} "$d/" 2>/dev/null || true
  done

  for m in c2k_usb c2k_usb_f_via_atc c2k_usb_f_via_ets c2k_usb_f_via_modem \
           mtk_u_ether mtk_usb_f_rndis musb_boost musb_hdrc musb_main \
           phy_mtk_ufs ufs_mediatek_dbg ufs_mediatek_mod; do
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
ALL="c2k_usb c2k_usb_f_via_atc c2k_usb_f_via_ets c2k_usb_f_via_modem mtk_u_ether mtk_usb_f_rndis musb_boost musb_hdrc musb_main phy_mtk_ufs ufs_mediatek_dbg ufs_mediatek_mod"
MODS=${@:-$ALL}
for m in $MODS; do build_one "$m"; done

declare -A KO=( [c2k_usb]=c2k_usb [c2k_usb_f_via_atc]=c2k_usb_f_via_atc \
  [c2k_usb_f_via_ets]=c2k_usb_f_via_ets [c2k_usb_f_via_modem]=c2k_usb_f_via_modem \
  [mtk_u_ether]=mtk_u_ether [mtk_usb_f_rndis]=mtk_usb_f_rndis [musb_boost]=musb_boost \
  [musb_hdrc]=musb_hdrc [musb_main]=musb_main [phy_mtk_ufs]=phy-mtk-ufs \
  [ufs_mediatek_dbg]=ufs-mediatek-dbg [ufs_mediatek_mod]=ufs-mediatek-mod )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $m in
    musb_hdrc|musb_main|phy_mtk_ufs|ufs_mediatek_dbg|ufs_mediatek_mod) stock=$STOCK_RAMDISK/$n.ko ;;
    *) stock=$STOCK_DLKM/$n.ko ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

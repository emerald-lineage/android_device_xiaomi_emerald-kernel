#!/bin/bash
# B02 (12 modules): build from the sources in src/, patch exported CRCs to the
# stock 305 values and strip debug info. Run inside the memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b02/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b02-build):
#   vendor_dlkm: adsp, archcounter_timesync, atf_logger, btif_drv, camera_eeprom, mtk_tinysys_ipi
#   vendor_ramdisk: aee_aed, aee_hangdet, aee_rs, blocktag, bootprof, cache-parity, mtk_tinysys_ipi
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b02-build}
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
export B02=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="adsp aee_aed aee_hangdet aee_rs archcounter_timesync atf_logger blocktag bootprof btif_drv cache_parity camera_eeprom mtk_tinysys_ipi"
MODS=${@:-$ALL}

module_dir() { case $1 in
  adsp) echo "adsp/drivers/misc/mediatek/adsp" ;;
  aee_aed|aee_rs) echo "$1/drivers/misc/mediatek/aee/aed" ;;
  aee_hangdet) echo "aee_hangdet/drivers/misc/mediatek/aee/hangdet" ;;
  archcounter_timesync) echo "archcounter_timesync/drivers/misc/mediatek/cam_timesync" ;;
  atf_logger) echo "atf_logger/drivers/misc/mediatek/atf" ;;
  blocktag) echo "blocktag/drivers/misc/mediatek/blocktag" ;;
  bootprof) echo "bootprof/drivers/misc/mediatek/mtprof" ;;
  btif_drv) echo "btif_drv/drivers/misc/mediatek/btif" ;;
  cache_parity) echo "cache_parity/drivers/misc/mediatek/sda" ;;
  camera_eeprom) echo "camera_eeprom/drivers/misc/mediatek/cam_cal/src" ;;
  mtk_tinysys_ipi) echo "mtk_tinysys_ipi/drivers/soc/mediatek" ;;
esac; }

copy_tree() { # src_relative_path dst_module_name
  local rel=$1 m=$2 d
  d=$B/mods/$(module_dir "$m")
  mkdir -p "$d"
  cp -r "$MD/$rel"/* "$d/" 2>/dev/null || true
}

prepare() {
  rm -rf "$B/mods" "$B/stripped"; mkdir -p "$B/mods" "$B/stripped"

  copy_tree drivers/misc/mediatek/adsp adsp
  # adsp: only the 17 sources listed in BUILD.bazel
  d=$B/mods/$(module_dir adsp)
  find "$d" -maxdepth 1 -name '*.c' ! -name 'adsp_core.c' ! -name 'adsp_fs.c' \
    ! -name 'adsp_semaphore.c' ! -name 'adsp_logger.c' ! -name 'adsp_feature_table.c' \
    ! -name 'adsp_timesync.c' ! -name 'adsp_awake.c' ! -name 'adsp_reserved_mem.c' \
    ! -name 'adsp_platform_wrap.c' ! -name 'adsp_mbox.c' ! -name 'adsp_platform_driver.c' \
    ! -name 'adsp_excep.c' ! -name 'adsp_qos.c' ! -name 'adsp_bus_monitor.c' \
    ! -name 'adsp_ipic.c' ! -name 'adsp_dbg_dump.c' ! -name 'adsp_dbg.c' -delete

  for m in aee_aed aee_rs; do
    d=$B/mods/$(module_dir $m); mkdir -p "$d"
    cp "$MD/drivers/misc/mediatek/aee/aed/"{aed.h,aed-main.c,aed-debug.c,aee-common.c,aee_rs.c,slog.c} "$d/"
  done
  copy_tree drivers/misc/mediatek/aee/hangdet aee_hangdet
  copy_tree drivers/misc/mediatek/cam_timesync archcounter_timesync
  copy_tree drivers/misc/mediatek/atf atf_logger
  copy_tree drivers/misc/mediatek/blocktag blocktag
  copy_tree drivers/misc/mediatek/mtprof bootprof
  copy_tree drivers/misc/mediatek/btif btif_drv
  d=$B/mods/$(module_dir cache_parity); mkdir -p "$d/include"
  cp "$MD/drivers/misc/mediatek/sda/cache-parity.c" "$d/"
  cp "$MD/drivers/misc/mediatek/sda/include/"*.h "$d/include/"
  copy_tree drivers/misc/mediatek/cam_cal/src camera_eeprom
  d=$B/mods/$(module_dir mtk_tinysys_ipi); mkdir -p "$d"
  cp "$MD/drivers/soc/mediatek/mtk_tinysys_ipi.c" "$d/"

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

declare -A KO=( [adsp]=adsp [aee_aed]=aee_aed [aee_hangdet]=aee_hangdet \
  [aee_rs]=aee_rs [archcounter_timesync]=archcounter_timesync [atf_logger]=atf_logger \
  [blocktag]=blocktag [bootprof]=bootprof [btif_drv]=btif_drv \
  [cache_parity]=cache-parity [camera_eeprom]=camera_eeprom \
  [mtk_tinysys_ipi]=mtk_tinysys_ipi )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $m in
    aee_aed|aee_hangdet|aee_rs|blocktag|bootprof|cache_parity) stock=$STOCK_RAMDISK/$n.ko ;;
    *) stock=$STOCK_DLKM/$n.ko ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

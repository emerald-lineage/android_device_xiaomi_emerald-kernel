#!/bin/bash
# B04 (audio/thermal-sensors, 12 modules): build from the sources in src/, patch exported
# CRCs to the stock 305 values and strip debug info.  Run inside the memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b04/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b04-build):
#   vendor_dlkm: board_temp, ccci_auxadc, md_cooling_all, mi_thermal_message,
#                snd-soc-mtk-common, snd-soc-mtk-scp-ultra, snd-soc-rt5512, snd-soc-tfa98xx
#   vendor_ramdisk: kfifo_buf, industrialio-triggered-buffer, mt635x-auxadc
#   both: switch_class
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b04-build}
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
STOCK_RAMDISK=${STOCK_RAMDISK:-/mnt/ssd/kernel-src/stock-vramdisk}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
TOOLS=${TOOLS:-$HERE/../tools}
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
export B04=$HERE DMP DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
XI=$SRC/Xiaomi_Kernel_OpenSource

link() { ln -sfn "$1" "$2"; }
module_dir() { case $1 in
  board_temp) echo board_temp/drivers/thermal/mediatek ;;
  ccci_auxadc) echo ccci_auxadc/drivers/misc/mediatek/eccci ;;
  md_cooling_all) echo md_cooling_all/drivers/thermal/mediatek ;;
  mi_thermal_message) echo mi_thermal_message/drivers/thermal/mediatek ;;
  mt635x_auxadc) echo mt635x_auxadc/drivers/iio/adc ;;
  kfifo_buf) echo kfifo_buf/drivers/iio/buffer ;;
  industrialio_triggered_buffer) echo industrialio_triggered_buffer/drivers/iio/buffer ;;
  snd_soc_mtk_common) echo snd_soc_mtk_common/sound/soc/mediatek/common ;;
  snd_soc_mtk_scp_ultra) echo snd_soc_mtk_scp_ultra/sound/soc/mediatek/ultrasound/ultra_scp ;;
  snd_soc_rt5512) echo snd_soc_rt5512/sound/soc/codecs/richtek ;;
  snd_soc_tfa98xx) echo snd_soc_tfa98xx/sound/soc/codecs/tfa98xx ;;
  switch_class) echo switch_class/sound/soc/codecs/switch ;;
esac; }
apply_patch() { patch -s --no-backup-if-mismatch "$1" < "$HERE/patches/$2"; }

prepare() {
  rm -rf "$B/mods" "$B/stripped"; mkdir -p "$B/mods" "$B/stripped"

  # thermal-sensors
  local d
  d=$B/mods/$(module_dir board_temp); mkdir -p "$d"
  cp "$MD/drivers/thermal/mediatek/board_temp.c" "$d/"

  d=$B/mods/$(module_dir md_cooling_all); mkdir -p "$d"
  cp "$MD/drivers/thermal/mediatek/"{md_cooling.c,md_cooling.h,md_cooling_debugfs.c,thermal_trace.h} "$d/"

  d=$B/mods/$(module_dir mi_thermal_message); mkdir -p "$d"
  cp "$MD/drivers/thermal/mediatek/mi_thermal_message.c" "$d/"
  link "$DMP/drivers/base" "$B/mods/mi_thermal_message/drivers/base"
  link "$DMP/drivers/misc" "$B/mods/mi_thermal_message/drivers/misc"
  link "$DMP/drivers/gpu" "$B/mods/mi_thermal_message/drivers/gpu"

  d=$B/mods/$(module_dir ccci_auxadc); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/eccci/ccci_auxadc.c" "$d/"
  cp -a "$MD/drivers/misc/mediatek/eccci/inc" "$d/inc"

  d=$B/mods/$(module_dir mt635x_auxadc); mkdir -p "$d"
  cp "$MD/drivers/iio/adc/mt635x-auxadc.c" "$d/"

  d=$B/mods/$(module_dir kfifo_buf); mkdir -p "$d"
  cp "$XI/drivers/iio/buffer/kfifo_buf.c" "$d/"

  d=$B/mods/$(module_dir industrialio_triggered_buffer); mkdir -p "$d"
  cp "$XI/drivers/iio/buffer/industrialio-triggered-buffer.c" "$d/"

  # snd-soc-mtk-common
  d=$B/mods/$(module_dir snd_soc_mtk_common); mkdir -p "$d"
  cp -a "$MD/sound/soc/mediatek/common/"*.c "$MD/sound/soc/mediatek/common/"*.h "$d/"
  apply_patch "$d/mtk-afe-fe-dai.c" 0001-snd-soc-mtk-common-stock305.patch
  link "$DMP/sound/soc/mediatek/audio_dsp" "$B/mods/snd_soc_mtk_common/sound/soc/mediatek/audio_dsp"
  link "$DMP/sound/soc/mediatek/audio_scp" "$B/mods/snd_soc_mtk_common/sound/soc/mediatek/audio_scp"
  link "$DMP/sound/soc/mediatek/ultrasound" "$B/mods/snd_soc_mtk_common/sound/soc/mediatek/ultrasound"
  link "$DMP/sound/soc/mediatek/vow" "$B/mods/snd_soc_mtk_common/sound/soc/mediatek/vow"

  # snd-soc-mtk-scp-ultra
  d=$B/mods/$(module_dir snd_soc_mtk_scp_ultra); mkdir -p "$d"
  cp -a "$MD/sound/soc/mediatek/ultrasound/ultra_scp/"*.c "$MD/sound/soc/mediatek/ultrasound/ultra_scp/"*.h "$d/"
  link "$MD/sound/soc/mediatek/common" "$B/mods/snd_soc_mtk_scp_ultra/sound/soc/mediatek/common"
  link "$DMP/sound/soc/mediatek/ultrasound/ultra_common" "$B/mods/snd_soc_mtk_scp_ultra/sound/soc/mediatek/ultrasound/ultra_common"

  # snd-soc-rt5512
  d=$B/mods/$(module_dir snd_soc_rt5512); mkdir -p "$d"
  cp -a "$MD/sound/soc/codecs/richtek/"*.c "$MD/sound/soc/codecs/richtek/"*.h "$d/"

  # snd-soc-tfa98xx
  d=$B/mods/$(module_dir snd_soc_tfa98xx); mkdir -p "$d/inc"
  cp "$MD/sound/soc/codecs/tfa98xx/src/tfa98xx.c" "$MD/sound/soc/codecs/tfa98xx/src/tfa_container.c" \
     "$MD/sound/soc/codecs/tfa98xx/src/tfa_dsp.c" "$MD/sound/soc/codecs/tfa98xx/src/tfa_init.c" "$d/"
  cp -a "$MD/sound/soc/codecs/tfa98xx/inc/." "$d/inc/"

  # switch_class
  d=$B/mods/$(module_dir switch_class); mkdir -p "$d"
  cp "$MD/sound/soc/codecs/switch/switch_class.c" "$d/"

  # per-module Makefile from mk/
  for m in board_temp ccci_auxadc md_cooling_all mi_thermal_message mt635x_auxadc \
           kfifo_buf industrialio_triggered_buffer snd_soc_mtk_common \
           snd_soc_mtk_scp_ultra snd_soc_rt5512 snd_soc_tfa98xx switch_class; do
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
ALL="board_temp ccci_auxadc md_cooling_all mi_thermal_message mt635x_auxadc kfifo_buf industrialio_triggered_buffer snd_soc_mtk_common snd_soc_mtk_scp_ultra snd_soc_rt5512 snd_soc_tfa98xx switch_class"
MODS=${@:-$ALL}
for m in $MODS; do build_one "$m"; done

declare -A KO=( [board_temp]=board_temp [ccci_auxadc]=ccci_auxadc [md_cooling_all]=md_cooling_all \
  [mi_thermal_message]=mi_thermal_message [mt635x_auxadc]=mt635x-auxadc [kfifo_buf]=kfifo_buf \
  [industrialio_triggered_buffer]=industrialio-triggered-buffer \
  [snd_soc_mtk_common]=snd-soc-mtk-common [snd_soc_mtk_scp_ultra]=snd-soc-mtk-scp-ultra \
  [snd_soc_rt5512]=snd-soc-rt5512 [snd_soc_tfa98xx]=snd-soc-tfa98xx [switch_class]=switch_class )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $n in
    kfifo_buf|industrialio-triggered-buffer|mt635x-auxadc) stock=$STOCK_RAMDISK/$n.ko ;;
    *) stock=$STOCK_DLKM/$n.ko ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

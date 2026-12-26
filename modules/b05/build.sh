#!/bin/bash
# B05 (PMIC/regulators/thermal-sensors, 12 modules): build from the sources in src/, patch
# exported CRCs to the stock 305 values and strip debug info.  Run inside the memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b05/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b05-build):
#   vendor_dlkm: pmic_temp, thermal-generic-adc, thermal_trace
#   vendor_ramdisk: extdev_io_class, leds-mtk, mt6358-regulator, mt6375-adc, mt6375-auxadc,
#                   mt6577_auxadc, mtk-dvfsrc-regulator, mtk-pmic-keys, regulator-vibrator
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b05-build}
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
STOCK_RAMDISK=${STOCK_RAMDISK:-/mnt/ssd/kernel-src/stock-vramdisk}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
TOOLS=${TOOLS:-$HERE/../tools}
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
export B05=$HERE DMP DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
XI=$SRC/Xiaomi_Kernel_OpenSource

module_dir() { case $1 in
  extdev_io_class) echo extdev_io_class/drivers/misc/mediatek/subpmic ;;
  leds_mtk) echo leds_mtk/drivers/leds ;;
  mt6358_regulator) echo mt6358_regulator/drivers/regulator ;;
  mt6375_adc) echo mt6375_adc/drivers/iio/adc ;;
  mt6375_auxadc) echo mt6375_auxadc/drivers/iio/adc ;;
  mt6577_auxadc) echo mt6577_auxadc/drivers/iio/adc ;;
  mtk_dvfsrc_regulator) echo mtk_dvfsrc_regulator/drivers/regulator ;;
  mtk_pmic_keys) echo mtk_pmic_keys/drivers/input/keyboard ;;
  pmic_temp) echo pmic_temp/drivers/thermal/mediatek ;;
  regulator_vibrator) echo regulator_vibrator/drivers/leds ;;
  thermal_generic_adc) echo thermal_generic_adc/drivers/thermal ;;
  thermal_trace) echo thermal_trace/drivers/thermal/mediatek ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped"; mkdir -p "$B/mods" "$B/stripped"
  local d

  d=$B/mods/$(module_dir extdev_io_class); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/subpmic/extdev_io_class.c" "$d/"

  d=$B/mods/$(module_dir leds_mtk); mkdir -p "$d"
  cp "$MD/drivers/leds/"{leds-mtk.c,leds-mtk.h} "$d/"

  d=$B/mods/$(module_dir regulator_vibrator); mkdir -p "$d"
  cp "$MD/drivers/leds/regulator-vibrator.c" "$d/"

  d=$B/mods/$(module_dir mt6358_regulator); mkdir -p "$d"
  cp "$MD/drivers/regulator/mt6358-regulator.c" "$d/"

  d=$B/mods/$(module_dir mtk_dvfsrc_regulator); mkdir -p "$d"
  cp "$MD/drivers/regulator/mtk-dvfsrc-regulator.c" "$d/"

  d=$B/mods/$(module_dir mt6375_adc); mkdir -p "$d"
  cp "$MD/drivers/iio/adc/mt6375-adc.c" "$d/"

  d=$B/mods/$(module_dir mt6375_auxadc); mkdir -p "$d"
  cp "$MD/drivers/iio/adc/mt6375-auxadc.c" "$d/"

  d=$B/mods/$(module_dir mt6577_auxadc); mkdir -p "$d"
  cp "$MD/drivers/iio/adc/mt6577_auxadc.c" "$d/"

  d=$B/mods/$(module_dir mtk_pmic_keys); mkdir -p "$d"
  cp "$MD/drivers/input/keyboard/mtk-pmic-keys.c" "$d/"

  d=$B/mods/$(module_dir pmic_temp); mkdir -p "$d"
  cp "$MD/drivers/thermal/mediatek/pmic_temp.c" "$d/"

  d=$B/mods/$(module_dir thermal_trace); mkdir -p "$d"
  cp "$MD/drivers/thermal/mediatek/"{thermal_trace.c,thermal_trace.h} "$d/"

  d=$B/mods/$(module_dir thermal_generic_adc); mkdir -p "$d"
  cp "$XI/drivers/thermal/thermal-generic-adc.c" "$d/"

  for m in extdev_io_class leds_mtk mt6358_regulator mt6375_adc mt6375_auxadc mt6577_auxadc \
           mtk_dvfsrc_regulator mtk_pmic_keys pmic_temp regulator_vibrator \
           thermal_generic_adc thermal_trace; do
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
ALL="extdev_io_class leds_mtk mt6358_regulator mt6375_adc mt6375_auxadc mt6577_auxadc mtk_dvfsrc_regulator mtk_pmic_keys pmic_temp regulator_vibrator thermal_generic_adc thermal_trace"
MODS=${@:-$ALL}
for m in $MODS; do build_one "$m"; done

declare -A KO=( [extdev_io_class]=extdev_io_class [leds_mtk]=leds-mtk \
  [mt6358_regulator]=mt6358-regulator [mt6375_adc]=mt6375-adc \
  [mt6375_auxadc]=mt6375-auxadc [mt6577_auxadc]=mt6577_auxadc \
  [mtk_dvfsrc_regulator]=mtk-dvfsrc-regulator [mtk_pmic_keys]=mtk-pmic-keys \
  [pmic_temp]=pmic_temp [regulator_vibrator]=regulator-vibrator \
  [thermal_generic_adc]=thermal-generic-adc [thermal_trace]=thermal_trace )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $n in
    pmic_temp|thermal-generic-adc|thermal_trace) stock=$STOCK_DLKM/$n.ko ;;
    *) stock=$STOCK_RAMDISK/$n.ko ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

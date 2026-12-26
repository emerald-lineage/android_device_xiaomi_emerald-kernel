#!/bin/bash
# B06 (clock/pwrap/pmic, 12 modules): build from the sources in src/, patch
# exported CRCs to the stock 305 values and strip debug info.  Run inside the memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b06/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b06-build):
#   vendor_dlkm: clk-disable-unused
#   vendor_ramdisk: clk-bringup, clk-chk-mt6789, clk-common, clk-dbg-mt6789,
#                   clk-fmeter-mt6789, clk-mt6789, clk-mt6789-bus, mtk-pmic-wrap,
#                   pmic_lbat_service, pmic_lvsys_notify, rt5133-regulator
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b06-build}
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
STOCK_RAMDISK=${STOCK_RAMDISK:-/mnt/ssd/kernel-src/stock-vramdisk}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
TOOLS=${TOOLS:-$HERE/../tools}
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
export B06=$HERE DMP DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules

module_dir() { case $1 in
  clk_bringup) echo clk_bringup/drivers/clk/mediatek ;;
  clk_chk_mt6789) echo clk_chk_mt6789/drivers/clk/mediatek ;;
  clk_common) echo clk_common/drivers/clk/mediatek ;;
  clk_dbg_mt6789) echo clk_dbg_mt6789/drivers/clk/mediatek ;;
  clk_disable_unused) echo clk_disable_unused/drivers/clk/mediatek ;;
  clk_fmeter_mt6789) echo clk_fmeter_mt6789/drivers/clk/mediatek ;;
  clk_mt6789) echo clk_mt6789/drivers/clk/mediatek ;;
  clk_mt6789_bus) echo clk_mt6789_bus/drivers/clk/mediatek ;;
  mtk_pmic_wrap) echo mtk_pmic_wrap/drivers/soc/mediatek ;;
  pmic_lbat_service) echo pmic_lbat_service/drivers/misc/mediatek/power_throttling ;;
  pmic_lvsys_notify) echo pmic_lvsys_notify/drivers/misc/mediatek/power_throttling ;;
  rt5133_regulator) echo rt5133_regulator/drivers/regulator ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped"; mkdir -p "$B/mods" "$B/stripped"
  local d c=$MD/drivers/clk/mediatek

  d=$B/mods/$(module_dir clk_bringup); mkdir -p "$d"
  cp "$c/clk-bringup.c" "$d/"

  d=$B/mods/$(module_dir clk_chk_mt6789); mkdir -p "$d"
  cp "$c/"{clkchk-mt6789.c,clkchk-mt6789.h,clkchk.h} "$d/"

  d=$B/mods/$(module_dir clk_common); mkdir -p "$d"
  cp "$c/"{clk-mtk.c,clk-pll.c,clk-gate.c,clk-mux.c,clkchk.c,clk-fmeter.c,mtk-pd-chk.c,clkdbg.c} "$d/"
  cp "$c/"{clk-mtk.h,clk-pll.h,clk-gate.h,clk-mux.h,clkchk.h,clk-fmeter.h,mtk-pd-chk.h,clkdbg.h} "$d/"

  d=$B/mods/$(module_dir clk_dbg_mt6789); mkdir -p "$d"
  cp "$c/"{clkdbg-mt6789.c,clkdbg.h,clkchk.h,clk-fmeter.h} "$d/"

  d=$B/mods/$(module_dir clk_disable_unused); mkdir -p "$d"
  cp "$c/clk-disable-unused.c" "$d/"

  d=$B/mods/$(module_dir clk_fmeter_mt6789); mkdir -p "$d"
  cp "$c/"{clk-fmeter-mt6789.c,clk-fmeter.h,clk-mt6789-fmeter.h} "$d/"

  d=$B/mods/$(module_dir clk_mt6789); mkdir -p "$d"
  cp "$c/"{clk-mt6789.c,clk-mtk.h,clk-mux.h,clk-gate.h} "$d/"

  d=$B/mods/$(module_dir clk_mt6789_bus); mkdir -p "$d"
  cp "$c/"{clk-mt6789-bus.c,clk-mtk.h,clk-gate.h} "$d/"

  d=$B/mods/$(module_dir mtk_pmic_wrap); mkdir -p "$d"
  cp "$MD/drivers/soc/mediatek/mtk-pmic-wrap.c" "$d/"

  d=$B/mods/$(module_dir pmic_lbat_service); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/power_throttling/"{pmic_lbat_service.c,pmic_lbat_service.h} "$d/"

  d=$B/mods/$(module_dir pmic_lvsys_notify); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/power_throttling/"{pmic_lvsys_notify.c,pmic_lvsys_notify.h} "$d/"

  d=$B/mods/$(module_dir rt5133_regulator); mkdir -p "$d"
  cp "$MD/drivers/regulator/rt5133-regulator.c" "$d/"

  for m in clk_bringup clk_chk_mt6789 clk_common clk_dbg_mt6789 clk_disable_unused \
           clk_fmeter_mt6789 clk_mt6789 clk_mt6789_bus mtk_pmic_wrap \
           pmic_lbat_service pmic_lvsys_notify rt5133_regulator; do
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
ALL="clk_bringup clk_chk_mt6789 clk_common clk_dbg_mt6789 clk_disable_unused clk_fmeter_mt6789 clk_mt6789 clk_mt6789_bus mtk_pmic_wrap pmic_lbat_service pmic_lvsys_notify rt5133_regulator"
MODS=${@:-$ALL}
for m in $MODS; do build_one "$m"; done

declare -A KO=( [clk_bringup]=clk-bringup [clk_chk_mt6789]=clk-chk-mt6789 \
  [clk_common]=clk-common [clk_dbg_mt6789]=clk-dbg-mt6789 \
  [clk_disable_unused]=clk-disable-unused [clk_fmeter_mt6789]=clk-fmeter-mt6789 \
  [clk_mt6789]=clk-mt6789 [clk_mt6789_bus]=clk-mt6789-bus \
  [mtk_pmic_wrap]=mtk-pmic-wrap [pmic_lbat_service]=pmic_lbat_service \
  [pmic_lvsys_notify]=pmic_lvsys_notify [rt5133_regulator]=rt5133-regulator )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $n in
    clk-disable-unused) stock=$STOCK_DLKM/$n.ko ;;
    *) stock=$STOCK_RAMDISK/$n.ko ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

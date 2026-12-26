#!/bin/bash
# B07 (clock/mmc/usb-part, 12 modules): build from the sources in src/, patch
# exported CRCs to the stock 305 values and strip debug info.  Run inside the memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b07/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b07-build):
#   vendor_dlkm: fhctl
#   vendor_ramdisk: clk-mt6789-cam, clk-mt6789-i2c, clk-mt6789-img, clk-mt6789-impen,
#                   clk-mt6789-mfgcfg, clk-mt6789-mmsys, clk-mt6789-vcodec, cqhci,
#                   mtk-mmc, mtk-mmc-dbg, pd-chk-mt6789
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b07-build}
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
XI=${XI:-/mnt/ssd/kernel-src/tanzanite/Xiaomi_Kernel_OpenSource}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
STOCK_RAMDISK=${STOCK_RAMDISK:-/mnt/ssd/kernel-src/stock-vramdisk}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
TOOLS=${TOOLS:-$HERE/../tools}
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
export B07=$HERE DMP DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules

module_dir() { case $1 in
  clk_mt6789_cam) echo clk_mt6789_cam/drivers/clk/mediatek ;;
  clk_mt6789_i2c) echo clk_mt6789_i2c/drivers/clk/mediatek ;;
  clk_mt6789_img) echo clk_mt6789_img/drivers/clk/mediatek ;;
  clk_mt6789_impen) echo clk_mt6789_impen/drivers/clk/mediatek ;;
  clk_mt6789_mfgcfg) echo clk_mt6789_mfgcfg/drivers/clk/mediatek ;;
  clk_mt6789_mmsys) echo clk_mt6789_mmsys/drivers/clk/mediatek ;;
  clk_mt6789_vcodec) echo clk_mt6789_vcodec/drivers/clk/mediatek ;;
  pd_chk_mt6789) echo pd_chk_mt6789/drivers/clk/mediatek ;;
  fhctl) echo fhctl/drivers/clk/mediatek ;;
  cqhci) echo cqhci/drivers/mmc/host ;;
  mtk_mmc) echo mtk_mmc/drivers/mmc/host ;;
  mtk_mmc_dbg) echo mtk_mmc_dbg/drivers/mmc/host ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped"; mkdir -p "$B/mods" "$B/stripped"
  local d c=$MD/drivers/clk/mediatek h=$MD/drivers/mmc/host

  for s in cam i2c img impen mfgcfg mmsys vcodec; do
    d=$B/mods/$(module_dir clk_mt6789_$s); mkdir -p "$d"
    cp "$c/clk-mt6789-$s.c" "$c/"{clk-mtk.h,clk-mux.h,clk-gate.h} "$d/"
  done

  d=$B/mods/$(module_dir pd_chk_mt6789); mkdir -p "$d"
  cp "$c/"{mtk-pd-chk-mt6789.c,mtk-pd-chk.h,clkchk.h,clkchk-mt6789.h,clk-mtk.h,clk-mux.h,clk-gate.h} "$d/"

  d=$B/mods/$(module_dir fhctl); mkdir -p "$d"
  cp "$c/"{clk-fhctl.c,clk-fhctl-ap.c,clk-fhctl-pll.c,clk-fhctl-debug.c,clk-fhctl-mcupm.c} "$d/"
  cp "$c/"{clk-fhctl.h,clk-fhctl-pll.h,clk-fhctl-util.h,clk-mtk.h,clk-mux.h,clk-gate.h} "$d/"

  d=$B/mods/$(module_dir cqhci); mkdir -p "$d"
  cp "$h/"{cqhci-core.c,cqhci-crypto.c,cqhci.h,cqhci-crypto.h} "$d/"

  d=$B/mods/$(module_dir mtk_mmc); mkdir -p "$d"
  cp "$h/"{mtk-mmc.c,mtk-mmc.h,mtk-mmc-dbg.h,mtk-mmc-swcqhci.h,cqhci.h} "$d/"

  d=$B/mods/$(module_dir mtk_mmc_dbg); mkdir -p "$d"
  cp "$h/"{mtk-mmc-dbg.c,mtk-mmc.h,mtk-mmc-dbg.h,mtk-mmc-swcqhci.h,cqhci.h} "$d/"

  for m in clk_mt6789_cam clk_mt6789_i2c clk_mt6789_img clk_mt6789_impen \
           clk_mt6789_mfgcfg clk_mt6789_mmsys clk_mt6789_vcodec pd_chk_mt6789 \
           fhctl cqhci mtk_mmc mtk_mmc_dbg; do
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
ALL="clk_mt6789_cam clk_mt6789_i2c clk_mt6789_img clk_mt6789_impen clk_mt6789_mfgcfg clk_mt6789_mmsys clk_mt6789_vcodec pd_chk_mt6789 fhctl cqhci mtk_mmc mtk_mmc_dbg"
MODS=${@:-$ALL}
for m in $MODS; do build_one "$m"; done

declare -A KO=( [clk_mt6789_cam]=clk-mt6789-cam [clk_mt6789_i2c]=clk-mt6789-i2c \
  [clk_mt6789_img]=clk-mt6789-img [clk_mt6789_impen]=clk-mt6789-impen \
  [clk_mt6789_mfgcfg]=clk-mt6789-mfgcfg [clk_mt6789_mmsys]=clk-mt6789-mmsys \
  [clk_mt6789_vcodec]=clk-mt6789-vcodec [pd_chk_mt6789]=pd-chk-mt6789 \
  [fhctl]=fhctl [cqhci]=cqhci [mtk_mmc]=mtk-mmc [mtk_mmc_dbg]=mtk-mmc-dbg )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $n in
    fhctl) stock=$STOCK_DLKM/$n.ko ;;
    *) stock=$STOCK_RAMDISK/$n.ko ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

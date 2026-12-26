#!/bin/bash
# Build the 6 B02 (rest) modules from source, patch export CRCs to the stock 305 values
# and strip debug info.  Run inside the memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b02_rest/build.sh
#
# Outputs .ko next to their sources; the 2 vendor_ramdisk ones (clk-mt6789-audiosys,
# xiaomi) and the 5 vendor_dlkm ones (audio_ipi, mt6358-accdet, ts_scp_common,
# tui-common, xiaomi) are copied from there.
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
TOOLS=$HERE/../tools
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
STOCK_RAMDISK=${STOCK_RAMDISK:-/mnt/ssd/kernel-src/stock-vramdisk}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
export DMP DEVICE_MODULES_PATH=$DMP

build() {
  local m=$1
  echo "=== $m"
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$HERE/$m" \
    DMP="$DMP" DEVICE_MODULES_PATH="$DMP" MTK_PLATFORM=mt6789 \
    KBUILD_EXTRA_SYMBOLS="$SYMVERS" clean >/dev/null 2>&1 || true
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$HERE/$m" \
    DMP="$DMP" DEVICE_MODULES_PATH="$DMP" MTK_PLATFORM=mt6789 \
    KBUILD_EXTRA_SYMBOLS="$SYMVERS" modules -j4
}

for m in audio_ipi clk-audiosys mt6358-accdet ts_scp_common tui_common xiaomi; do
  build "$m"
done

# Patch exported-symbol CRCs to the stock values and strip debug info (like stock .ko).
for ko in $(find "$HERE" -name '*.ko' | sort); do
  b=$(basename "$ko")
  case "$b" in
    clk-mt6789-audiosys.ko) stock="$STOCK_RAMDISK/$b" ;;
    *)                      stock="$STOCK_DLKM/$b" ;;
  esac
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  llvm-strip --strip-debug "$ko"
done
echo BUILD_OK

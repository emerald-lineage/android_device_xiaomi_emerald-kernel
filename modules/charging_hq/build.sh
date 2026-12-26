#!/bin/bash
# Build all 27 charging modules (wave C) from sources, patch export CRCs to the stock
# 305 values and strip debug info.  Run inside the memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/charging_hq/build.sh
#
# Outputs .ko next to their sources; copy the 27 of them to vendor_ramdisk/.
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
TOOLS=$HERE/../tools
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
STOCK=${STOCK:-/mnt/ssd/kernel-src/stock-vramdisk}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
CHG_SYMVERS=${CHG_SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
export DMP DEVICE_MODULES_PATH=$DMP

build() {
  local m=$1 extra=$2
  echo "=== ${m#$HERE/}"
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$m" \
    DMP="$DMP" DEVICE_MODULES_PATH="$DMP" KBUILD_EXTRA_SYMBOLS="$extra" clean >/dev/null 2>&1 || true
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$m" \
    DMP="$DMP" DEVICE_MODULES_PATH="$DMP" KBUILD_EXTRA_SYMBOLS="$extra" modules -j4
}

# Wave C step 1: 8 class/common modules (7 from emerald510 5.10 + hq_notify from tanzanite).
for d in charger_class common; do
  build "$HERE/wave/$d" "$CHG_SYMVERS"
done

# B01/B02: 18 modules from the adapted 5.10 hq_chg tree + MTK charging/battery pieces.
for d in fuelgauge charger_policy nu_charger/chargerpump nu_charger/subpmic \
         sc_charger sc_charger/protocol/bc12 sc_charger/subpmic; do
  build "$HERE/b01/hq_chg/$d" "$SYMVERS"
done
for d in mtk_chg_type_det mtk_battery_manager mt6358_battery; do
  build "$HERE/b01/$d" "$SYMVERS"
done

# main_chg: 5.10 charger_policy ported to emerald 305 ABI (hq_notify/product_name/rsoc).
build "$HERE/main_chg/hq_chg/charger_policy" "$SYMVERS"

# Patch exported-symbol CRCs to the stock values and strip debug info (like stock .ko).
for ko in $(find "$HERE" -name '*.ko' | sort); do
  b=$(basename "$ko")
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$STOCK/$b"
  llvm-strip --strip-debug "$ko"
done
echo BUILD_OK

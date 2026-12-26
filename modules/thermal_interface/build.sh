#!/bin/bash
# Build patched thermal_interface.ko in the P2 shadow farm (run inside emerald-kernel-mod unit).
set -e
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
D=/mnt/ssd/kernel-src/display-stack
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules
EXTRA=${EXTRA_SYMVERS:-$D/display.symvers}
M=$D/mods/thermal_interface/drivers/thermal/mediatek
make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP MTK_PLATFORM=mt6789 \
  KBUILD_EXTRA_SYMBOLS=$EXTRA NOSTDINC_FLAGS="-nostdinc -I$DMP/include" clean >/dev/null 2>&1 || true
make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP MTK_PLATFORM=mt6789 \
  KBUILD_EXTRA_SYMBOLS=$EXTRA NOSTDINC_FLAGS="-nostdinc -I$DMP/include" modules

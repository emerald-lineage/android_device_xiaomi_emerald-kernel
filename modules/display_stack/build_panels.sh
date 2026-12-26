#!/bin/bash
set -e
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules
EXTRA=${EXTRA_SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
M=/mnt/ssd/kernel-src/display-stack/panels/M/drivers/gpu/drm/panel
make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP MTK_PLATFORM=mt6789 \
  KBUILD_EXTRA_SYMBOLS=$EXTRA NOSTDINC_FLAGS="-nostdinc -I$DMP/include" clean >/dev/null 2>&1 || true
make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP MTK_PLATFORM=mt6789 \
  KBUILD_EXTRA_SYMBOLS=$EXTRA NOSTDINC_FLAGS="-nostdinc -I$DMP/include" modules

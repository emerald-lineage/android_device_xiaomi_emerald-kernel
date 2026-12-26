#!/bin/bash
# Build ft3683g/gt9916 from tanzanite source aligned to stock 305 (B133-touch).
# Run inside systemd unit emerald-kernel-mod (OOMScoreAdjust=800 MemoryHigh=11G ceil).
set -e
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
export OUT
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
export DEVICE_MODULES_PATH=/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules
for m in "$@"; do
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld \
    M=/mnt/ssd/kernel-src/touch-build/$m DEVICE_MODULES_PATH=$DEVICE_MODULES_PATH \
    KBUILD_EXTRA_SYMBOLS=${SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers} \
    modules -j4 > /mnt/ssd/kernel-src/touch-build/$m-build.log 2>&1
done
echo BUILD_OK

#!/bin/bash
# usage: build_g2.sh <dir-name> [...]
set -e
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules
SW=/mnt/ssd/kernel-src/stock305
EXTRA=${EXTRA_SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
MAKEARGS=()
if [ -n "$NOSTDINC_EXTRA" ]; then
  MAKEARGS+=("NOSTDINC_FLAGS=-nostdinc $NOSTDINC_EXTRA")
fi
for m in "$@"; do
  M=/mnt/ssd/kernel-src/g2-stack/$m
  echo "=== $m"
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP \
    KBUILD_EXTRA_SYMBOLS=$EXTRA "${MAKEARGS[@]}" clean >/dev/null
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP \
    KBUILD_EXTRA_SYMBOLS=$EXTRA "${MAKEARGS[@]}" modules
done

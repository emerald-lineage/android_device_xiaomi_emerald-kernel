#!/bin/bash
set -e
export PATH=/home/ramdll/lineage/prebuilts/clang/host/linux-x86/clang-r547379/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
OUT=/mnt/ssd/kernel-src/out
DMP=/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules
SW=/mnt/ssd/kernel-src/stock305
for m in "$@"; do
  M=/mnt/ssd/kernel-src/gpu-stack/$m
  echo "=== $m"
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP \
    KBUILD_EXTRA_SYMBOLS=$SW/stock.symvers.all clean >/dev/null
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP \
    KBUILD_EXTRA_SYMBOLS=$SW/stock.symvers.all modules
done

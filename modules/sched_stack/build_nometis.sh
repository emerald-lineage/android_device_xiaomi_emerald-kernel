#!/bin/bash
# Build the 4 scheduler-family modules without closed metis/mi_schedule hooks.
set -e
export PATH=/home/ramdll/lineage/prebuilts/clang/host/linux-x86/clang-r547379/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
OUT=/mnt/ssd/kernel-src/out
DMP=/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules
SW=/mnt/ssd/kernel-src/stock305
BASE=/mnt/ssd/kernel-src/nometis
EXTRA=$SW/stock.symvers.all
MODS="$*"
[ -n "$MODS" ] || MODS="cpufreq scheduler task-turbo corectl"
for m in $MODS; do
  M=$BASE/$m
  echo "=== $m"
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP \
    KBUILD_EXTRA_SYMBOLS=$EXTRA clean >/dev/null 2>&1 || true
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP \
    KBUILD_EXTRA_SYMBOLS=$EXTRA modules
done
echo "=== done"

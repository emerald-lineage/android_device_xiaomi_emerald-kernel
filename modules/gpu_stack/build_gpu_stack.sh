#!/bin/bash
set -e
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules
SW=/mnt/ssd/kernel-src/stock305
for m in "$@"; do
  M=/mnt/ssd/kernel-src/gpu-stack/$m
  echo "=== $m"
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP \
    KBUILD_EXTRA_SYMBOLS=${EXTRA_SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers} clean >/dev/null
  # prebuilt .o_shipped get no .cmd from kbuild; modpost needs empty .cmd (as in tanzanite)
  if [ "$m" = fpsgo ]; then
    : > "$M/.xgf_v8_ko_k612.o.cmd"
    : > "$M/.power_rl_k612.o.cmd"
  fi
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP \
    KBUILD_EXTRA_SYMBOLS=${EXTRA_SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers} modules
done

#!/bin/bash
set -e
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
MB=/mnt/ssd/kernel-src/mali-build/a16w_jm
DMP=/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules
SW=/mnt/ssd/kernel-src/stock305
make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$MB/drivers/base/arm/memory_group_manager \
  DEVICE_MODULES_PATH=$DMP KBUILD_EXTRA_SYMBOLS=${EXTRA_SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers} \
  KCFLAGS="-DCONFIG_MALI_MTK_MGMM=1 -DCONFIG_MALI_MTK_PREVENT_PRINTK_TOO_MUCH=1 -DCONFIG_MALI_MTK_SLC_ALL_CACHE_MODE=0" \
  clean >/dev/null
make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$MB/drivers/base/arm/memory_group_manager \
  DEVICE_MODULES_PATH=$DMP KBUILD_EXTRA_SYMBOLS=${EXTRA_SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers} \
  KCFLAGS="-DCONFIG_MALI_MTK_MGMM=1 -DCONFIG_MALI_MTK_PREVENT_PRINTK_TOO_MUCH=1" \
  modules
make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$MB/drivers/base/arm/protected_memory_allocator \
  DEVICE_MODULES_PATH=$DMP KBUILD_EXTRA_SYMBOLS=${EXTRA_SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers} \
  KCFLAGS="-DCONFIG_MALI_MTK_GPU_PROTECTED_MEMORY_SUPPORT=1" \
  clean >/dev/null
make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$MB/drivers/base/arm/protected_memory_allocator \
  DEVICE_MODULES_PATH=$DMP KBUILD_EXTRA_SYMBOLS=${EXTRA_SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers} \
  KCFLAGS="-DCONFIG_MALI_MTK_GPU_PROTECTED_MEMORY_SUPPORT=1" \
  modules

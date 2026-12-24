#!/bin/bash
set -e
export PATH=/home/ramdll/lineage/prebuilts/clang/host/linux-x86/clang-r547379/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
OUT=/mnt/ssd/kernel-src/out
DMP=/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules
SYM=/mnt/ssd/kernel-src/gpu-stack/met.symvers
for m in met_backlight_api met_emi_api met_gpu_adv_api met_gpu_api met_ipi_api met_mcupm_api met_scmi_api met_sspm_api met_vcore_api; do
  M=/mnt/ssd/kernel-src/gpu-stack/met-api/$m
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP KBUILD_EXTRA_SYMBOLS=$SYM clean >/dev/null
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP KBUILD_EXTRA_SYMBOLS=$SYM modules >/dev/null
done

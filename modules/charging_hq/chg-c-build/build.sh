#!/bin/bash
set -e
export PATH=/home/ramdll/lineage/prebuilts/clang/host/linux-x86/clang-r547379/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
OUT=/mnt/ssd/kernel-src/out
B=/mnt/ssd/kernel-src/chg-c-build
for d in ${TARGETS:-charger_class common charger_policy}; do
  echo "=== $d"
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$B/$d \
    KBUILD_EXTRA_SYMBOLS=/mnt/ssd/kernel-src/stock305/main_chg.symvers.all clean >/dev/null 2>&1 || true
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$B/$d \
    KBUILD_EXTRA_SYMBOLS=/mnt/ssd/kernel-src/stock305/main_chg.symvers.all modules
done

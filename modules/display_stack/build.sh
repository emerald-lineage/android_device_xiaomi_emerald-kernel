#!/bin/bash
set -e
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules
SW=/mnt/ssd/kernel-src/stock305
EXTRA=${EXTRA_SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
declare -A REL=(
 [mtk_panel_ext]=drivers/gpu/drm/mediatek/mediatek_v2
 [mtk_disp_notify]=drivers/gpu/drm/mediatek/mediatek_v2
 [mediatek_drm_v1]=drivers/gpu/drm/mediatek/mediatek_v2/v1
 [mtk_disp_sec]=drivers/gpu/drm/mediatek/mediatek_v2
 [leds-mtk-disp]=drivers/leds
 [leds-mtk-pwm]=drivers/leds
 [pwm-mtk-disp]=drivers/pwm
 [clk-mt6789-disp_dsc]=drivers/clk/mediatek
 [dbgtop-drm]=drivers/misc/mediatek/sda
 [backlight_cooling]=drivers/thermal/mediatek
 [drm_display_helper]=drivers/gpu/drm/display
)
for m in "$@"; do
  M=/mnt/ssd/kernel-src/display-stack/mods/$m/${REL[$m]}
  echo "=== $m"
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP MTK_PLATFORM=mt6789 \
    KBUILD_EXTRA_SYMBOLS=$EXTRA NOSTDINC_FLAGS="-nostdinc -I$DMP/include" clean >/dev/null 2>&1 || true
  make -C $OUT ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M=$M DEVICE_MODULES_PATH=$DMP MTK_PLATFORM=mt6789 \
    KBUILD_EXTRA_SYMBOLS=$EXTRA NOSTDINC_FLAGS="-nostdinc -I$DMP/include" modules
done

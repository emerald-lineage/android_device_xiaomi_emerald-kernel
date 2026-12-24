#!/bin/bash
set -e
cd /mnt/ssd/kernel-src/display-stack
export EXTRA_SYMVERS=/mnt/ssd/kernel-src/display-stack/display.symvers
python3 symvers.py init
symv() {
  case $1 in
    mediatek_drm_v1) echo mods/mediatek_drm_v1/drivers/gpu/drm/mediatek/mediatek_v2/v1/Module.symvers ;;
    mtk_panel_ext|mtk_disp_notify|mtk_disp_sec) echo mods/$1/drivers/gpu/drm/mediatek/mediatek_v2/Module.symvers ;;
    leds-mtk-disp|leds-mtk-pwm) echo mods/$1/drivers/leds/Module.symvers ;;
    pwm-mtk-disp) echo mods/$1/drivers/pwm/Module.symvers ;;
    clk-mt6789-disp_dsc) echo mods/$1/drivers/clk/mediatek/Module.symvers ;;
    dbgtop-drm) echo mods/$1/drivers/misc/mediatek/sda/Module.symvers ;;
    backlight_cooling) echo mods/$1/drivers/thermal/mediatek/Module.symvers ;;
    drm_display_helper) echo mods/$1/drivers/gpu/drm/display/Module.symvers ;;
  esac
}
LEAF="drm_display_helper mtk_panel_ext mtk_disp_notify pwm-mtk-disp clk-mt6789-disp_dsc dbgtop-drm backlight_cooling"
./build.sh $LEAF
for m in $LEAF; do python3 symvers.py add $(symv $m) >/dev/null; done
./build.sh mediatek_drm_v1
python3 symvers.py add $(symv mediatek_drm_v1) >/dev/null
REST="leds-mtk-disp leds-mtk-pwm mtk_disp_sec"
./build.sh $REST
for m in $REST; do python3 symvers.py add $(symv $m) >/dev/null; done
echo "=== ALL BUILT; display.symvers:"; wc -l display.symvers

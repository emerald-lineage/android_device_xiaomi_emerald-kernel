include $(B09)/mgk_defs.mk
DMP := $(DEVICE_MODULES_PATH)
DEFS := $(MGK_DEFS)
INCS := -I$(DMP)/include \
  -I$(srctree)/drivers/regulator \
  -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat/mt6789/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat/mt6789/include/mach \
  -I$(DMP)/drivers/misc/mediatek/eccci \
  -I$(DMP)/drivers/misc/mediatek/eccci/inc \
  -I$(DMP)/drivers/misc/mediatek/audio_ipi/include \
  -I$(DMP)/drivers/misc/mediatek/adsp/include \
  -I$(DMP)/drivers/misc/mediatek/adsp \
  -I$(DMP)/drivers/misc/mediatek/scp/include \
  -I$(DMP)/drivers/misc/mediatek/scp/rv \
  -I$(DMP)/drivers/misc/mediatek/base/power/include \
  -I$(DMP)/drivers/misc/mediatek/elliptic \
  -I$(DMP)/drivers/misc/mediatek/slbc \
  -I$(DMP)/drivers/misc/mediatek/aee/aed \
  -I$(DMP)/drivers/misc/mediatek/vow/ver02 \
  -I$(DMP)/drivers/misc/mediatek/vow \
  -I$(DMP)/drivers/misc/xiaomi/miev \
  -I$(DMP)/drivers/misc/hq_typec/tcpc/inc \
  -I$(DMP)/drivers/gpu/drm/mediatek/mediatek_v2 \
  -I$(DMP)/drivers/gpu/mediatek/gpufreq/v2/include \
  -I$(DMP)/drivers/gpu/mediatek/gpufreq/v2_legacy/include \
  -I$(DMP)/drivers/power/supply/hq_chg/charger_policy \
  -I$(DMP)/drivers/power/supply/hq_chg/charger_class \
  -I$(DMP)/drivers/power/supply/hq_chg/common/include \
  -I$(DMP)/drivers/power/supply/hq_chg/include \
  -I$(DMP)/drivers/power/supply/hq_chg/tiny_battery_secrete \
  -I$(DMP)/drivers/power/supply/hq_chg/fuelgauge \
  -I$(DMP)/drivers/thermal/mediatek \
  -I$(DMP)/sound/soc/mediatek/common \
  -I$(DMP)/sound/soc/mediatek/audio_dsp \
  -I$(DMP)/sound/soc/mediatek/audio_scp \
  -I$(DMP)/sound/soc/mediatek/ultrasound/ultra_common \
  -I$(DMP)/sound/soc/mediatek/ultrasound/ultra_scp \
  -I$(DMP)/sound/soc/mediatek/vow \
  -I$(DMP)/sound/soc/codecs \
  -I$(DMP)/sound/soc/codecs/richtek \
  -I$(DMP)/sound/soc/codecs/switch \
  -I$(DMP)/sound/soc/codecs/tfa98xx/inc \
  -I$(DMP)/sound/soc/codecs/sipa \
  -I$(DMP)/sound/soc/codecs/fs18xx
WARN := -Wno-unused-but-set-parameter -Wno-dangling-else -Wno-unused-variable -Wno-unused-label \
  -Wno-uninitialized -Wno-shift-op-parentheses -Wno-format -Wno-format-insufficient-args \
  -Wno-unused-function -Wno-missing-braces -Wno-macro-redefined -Wno-frame-larger-than \
  -Wno-undefined-internal -Wno-implicit-function-declaration -Wno-switch \
  -Wno-misleading-indentation -Wno-int-conversion -Wno-visibility -Wno-c23-extensions \
  -Wno-implicit-fallthrough -Wno-compare-distinct-pointer-types -Wno-logical-op-parentheses \
  -Wno-error -Wno-address-of-packed-member -Wno-unused-result -Wno-enum-conversion \
  -Wno-pointer-sign -Wno-sizeof-pointer-memaccess -Wno-unused-const-variable
ccflags-y += -I$(DMP)/drivers/clk/mediatek -I$(DMP)/include/linux/soc/mediatek \
  -I$(DMP)/drivers/misc/mediatek/power_throttling -I$(DMP)/drivers/misc/mediatek/soc \
  -I$(srctree)/drivers/mmc/host -I$(srctree)/drivers/mmc/core \
  -I$(DMP)/drivers/char/rpmb \
  -I$(DMP)/drivers/misc/mediatek/mcupm/include \
  -I$(DMP)/drivers/misc/mediatek/blocktag \
  -I$(DMP)/drivers/ufs
ccflags-y += -I$(srctree)/drivers/usb/gadget -I$(srctree)/drivers/usb/gadget/function \
  -I$(srctree)/drivers/usb/gadget/udc -I$(srctree)/drivers/usb/core -I$(srctree)/drivers/usb/host \
  -I$(DMP)/drivers/misc/mediatek/rps \
  -I$(DMP)/drivers/misc/mediatek/include/spm \
  -I$(DMP)/drivers/misc/mediatek/usb/usb20 -I$(DMP)/drivers/misc/mediatek/usb/usb20/musb_main \
  -I$(DMP)/drivers/ufs/vendor \
  -I$(DMP)/drivers/ufs/mi_ufs/core -I$(DMP)/drivers/ufs/mi_ufs/host -I$(DMP)/drivers/ufs/mi_ufs/include \
  -I$(srctree)/drivers/devfreq -I$(srctree)/kernel -I$(srctree)/drivers/scsi -I$(srctree)/drivers/ufs/core

obj-m += mtk_peak_power_budget.o
ccflags-y += -I$(M) -DCONFIG_MTK_TINYSYS_SCMI=1 -DCONFIG_MTK_GPU_LEGACY=1 -DCONFIG_MTK_BATTERY_PERCENT_THROTTLING=1 -DCONFIG_MTK_LOW_BATTERY_POWER_THROTTLING=1 -DCONFIG_MTK_BATTERY_OC_POWER_THROTTLING=1 \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/power_throttling \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/mdpm_v1/inc \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpueb \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq/v2/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq/v2_legacy/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/cg_ppt \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/mbraink \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/tinysys_scmi \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/mcupm/include \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include/mt-plat \
  -I$(DEVICE_MODULES_PATH)/include \
  -Wno-unused-variable -Wno-unused-function -Wno-unused-but-set-variable -Wno-unused-label

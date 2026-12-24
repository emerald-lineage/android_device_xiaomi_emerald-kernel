obj-m += mtk_gpu_power_throttling.o
ccflags-y += -DCONFIG_MTK_GPUFREQ_V2=1 -DCONFIG_MTK_LOW_BATTERY_POWER_THROTTLING=1 \
  -DCONFIG_MTK_BATTERY_OC_POWER_THROTTLING=1 -DCONFIG_MTK_BATTERY_PERCENT_THROTTLING=1 -DCONFIG_MTK_DEVINFO=1 \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/power_throttling \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq/v2/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq \
  -I$(DEVICE_MODULES_PATH)/include \
  -Wno-unused-variable -Wno-unused-function

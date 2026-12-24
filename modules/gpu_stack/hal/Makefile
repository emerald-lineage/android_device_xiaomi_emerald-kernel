obj-m += mtk_gpu_hal.o
mtk_gpu_hal-y := mtk_gpu_utility.o
ccflags-y += -DCONFIG_MTK_GPUFREQ_V2=1 -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/ged/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/mt-plat \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq/v2/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq/v2_legacy/include \
  -Wno-unused-variable -Wno-unused-function

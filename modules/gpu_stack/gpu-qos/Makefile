obj-m += mtk_gpu_qos.o
mtk_gpu_qos-y := gpu_bm.o
ccflags-y += -DCONFIG_MTK_GPUFREQ_V2=1 -DCONFIG_MTK_QOS_FRAMEWORK=1 -DCONFIG_MTK_TINYSYS_SSPM_V3=1 \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpu_bm \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/ged/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq/v2/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq/v2_legacy/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/mt-plat \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/qos \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/sspm/v2 \
  -I$(DEVICE_MODULES_PATH)/include \
  -Wno-unused-variable -Wno-unused-function

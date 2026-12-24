obj-m += mtk_gpufreq_wrapper_legacy.o
mtk_gpufreq_wrapper_legacy-y := gpufreq_v2_legacy.o gpufreq_history_legacy.o gpufreq_debug_legacy.o
ccflags-y += -I$(DEVICE_MODULES_PATH)/include \
 -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq/v2_legacy/include \
 -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/ged/include \
 -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpueb/include \
 -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/mt-plat \
 -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq \
 -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include \
 -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include/mt-plat \
 -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/base/power/include \
 -I$(DEVICE_MODULES_PATH)/drivers/clk/mediatek \
 -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/power_throttling \
 -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/pbm \
 -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/aee/aed \
 -Wno-unused-variable -Wno-unused-function -Wno-unused-but-set-variable

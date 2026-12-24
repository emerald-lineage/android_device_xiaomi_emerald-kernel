obj-m += mtk_gpufreq_mt6789.o
mtk_gpufreq_mt6789-y := gpufreq_mt6789.o gpuppm_legacy.o gpufreq_history_mt6789.o
ccflags-y += -DCONFIG_MTK_DEVINFO=1 -DCONFIG_MTK_AEE_IPANIC=1 -DCONFIG_MTK_AEE_FEATURE=1 -DCONFIG_COMMON_CLK_MT6789=1 -Wno-unused-label -I$(DEVICE_MODULES_PATH)/include \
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

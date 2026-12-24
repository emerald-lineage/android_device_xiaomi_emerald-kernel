obj-m += mtk_perf_ioctl.o
mtk_perf_ioctl-y := perf_ioctl.o
ccflags-y += -DCONFIG_MTK_FPSGO_V3=1 \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/performance/fpsgo_v8/base/include \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/performance/perf_ioctl \
  -Wno-unused-variable -Wno-unused-function -Wno-unused-but-set-variable -Wno-unused-label

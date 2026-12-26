obj-m := mtk_ioctl_touch_boost.o
mtk_ioctl_touch_boost-y := ioctl_touch_boost.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/performance -I$(DMP)/drivers/misc/mediatek/performance/perf_ioctl

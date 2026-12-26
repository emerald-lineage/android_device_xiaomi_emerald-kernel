obj-m := mtk_ioctl_powerhal.o
mtk_ioctl_powerhal-y := ioctl_powerhal.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/performance -I$(DMP)/drivers/misc/mediatek/performance/perf_ioctl

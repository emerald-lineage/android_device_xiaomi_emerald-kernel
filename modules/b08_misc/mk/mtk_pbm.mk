obj-m := mtk_pbm.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/power_throttling \
  -I$(DMP)/drivers/misc/mediatek/mdpm \
  -I$(DMP)/drivers/gpu/mediatek/gpufreq \
  -I$(DMP)/drivers/gpu/mediatek/gpueb

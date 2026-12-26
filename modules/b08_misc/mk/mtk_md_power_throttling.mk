obj-m := mtk_md_power_throttling.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/power_throttling \
  -I$(DMP)/drivers/gpu/mediatek/gpufreq \
  -I$(DMP)/drivers/misc/mediatek/sched/core_ctl \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat

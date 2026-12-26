obj-m := mtk-ssc.o
mtk-ssc-y := ssc_module.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/inc \
  -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat \
  -I$(DMP)/drivers/misc/mediatek/tinysys_scmi \
  -I$(DMP)/drivers/gpu/mediatek/gpufreq/v2/include \
  -I$(DMP)/drivers/misc/mediatek/aee/aed

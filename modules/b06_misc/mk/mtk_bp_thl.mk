obj-m := mtk_bp_thl.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/power_throttling -I$(DMP)/drivers/misc/mediatek/include/mt-plat

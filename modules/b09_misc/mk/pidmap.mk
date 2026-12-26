obj-m := pidmap.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat

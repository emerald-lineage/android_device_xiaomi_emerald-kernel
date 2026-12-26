obj-m := mm-monitor-platform-mt6789.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/include -I$(DMP)/include/dt-bindings/memory

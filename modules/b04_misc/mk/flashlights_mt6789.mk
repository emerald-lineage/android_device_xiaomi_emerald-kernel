obj-m := flashlights-mt6789.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)

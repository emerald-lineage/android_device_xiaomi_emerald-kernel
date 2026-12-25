obj-m := ccci_auxadc.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCCCI_KMODULE_ENABLE=1 -I$(src)/inc

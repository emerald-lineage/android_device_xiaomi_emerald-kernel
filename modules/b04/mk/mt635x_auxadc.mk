obj-m := mt635x-auxadc.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

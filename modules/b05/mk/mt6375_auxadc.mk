obj-m := mt6375-auxadc.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

obj-m := mt6577_auxadc.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

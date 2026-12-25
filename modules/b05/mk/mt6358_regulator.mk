obj-m := mt6358-regulator.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

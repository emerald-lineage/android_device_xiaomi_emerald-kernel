obj-m := regulator-vibrator.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

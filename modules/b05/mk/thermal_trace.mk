obj-m := thermal_trace.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

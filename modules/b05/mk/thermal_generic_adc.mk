obj-m := thermal-generic-adc.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(srctree)/drivers/thermal

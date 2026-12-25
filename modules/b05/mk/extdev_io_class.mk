obj-m := extdev_io_class.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

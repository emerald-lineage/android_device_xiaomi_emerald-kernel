obj-m := industrialio-triggered-buffer.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_IIO_TRIGGERED_BUFFER=1

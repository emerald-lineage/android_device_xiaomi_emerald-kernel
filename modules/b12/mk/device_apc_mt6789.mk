obj-m := device-apc-mt6789.o
device-apc-mt6789-y := devapc-mt6789.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -DDBG_ENABLE=1

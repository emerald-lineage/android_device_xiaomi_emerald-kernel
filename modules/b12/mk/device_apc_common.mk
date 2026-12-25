obj-m := device-apc-common.o
device-apc-common-y := devapc-mtk-multi-ao.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -DDBG_ENABLE=1

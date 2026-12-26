obj-m := log_store.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/aee/mrdump -I$(DMP)/drivers/misc/mediatek/mtprof
ccflags-y += -DCONFIG_MTK_DRAM_LOG_STORE_SIZE=0x100

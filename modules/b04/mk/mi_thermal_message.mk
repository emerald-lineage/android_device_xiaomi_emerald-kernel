obj-m := mi_thermal_message.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_MTK_GPU_LEGACY=1 -DCONFIG_XIAOMI_SMART_CHG=1

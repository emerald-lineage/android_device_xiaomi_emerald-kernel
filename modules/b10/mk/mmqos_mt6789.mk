obj-m := mmqos-mt6789.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -UCONFIG_MTK_MMQOS_VCP -DCONFIG_INTERCONNECT_MTK_MMQOS_COMMON=1

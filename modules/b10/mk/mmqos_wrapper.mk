obj-m := mmqos_wrapper.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_INTERCONNECT_MTK_MMQOS_COMMON=1

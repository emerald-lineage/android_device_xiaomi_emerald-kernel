obj-m := tcpci_late_sync.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_PD_DBG_INFO=1 -UCONFIG_MTK_TYPEC_WATER_DETECT

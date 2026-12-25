obj-m := mmqos-common.o
mmqos-common-y := mmqos-mtk.o mmqos-hrt.o mmqos-test.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -UCONFIG_MTK_MMQOS_VCP -DCONFIG_INTERCONNECT_MTK_MMQOS_COMMON=1

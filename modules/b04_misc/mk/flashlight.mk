obj-m := flashlight.o
flashlight-y := flashlight-core.o flashlight-device.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_MTK_FLASHLIGHT_SUBPMIC=1
ccflags-y += -UCONFIG_MTK_FLASHLIGHT_PT -UCONFIG_MTK_FLASHLIGHT_PT_STRICT
ccflags-y += -UCONFIG_MTK_FLASHLIGHT_DLPT -UCONFIG_MTK_FLASHLIGHT_PPB
ccflags-y += -I$(src)

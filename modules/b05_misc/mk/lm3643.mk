obj-m := lm3643.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/flashlight
ccflags-y += -DCONFIG_MTK_FLASHLIGHT_SUBPMIC=1
ccflags-y += -UCONFIG_MTK_FLASHLIGHT_PT -UCONFIG_MTK_FLASHLIGHT_PT_STRICT -UCONFIG_MTK_FLASHLIGHT_DLPT -UCONFIG_MTK_FLASHLIGHT_PPB

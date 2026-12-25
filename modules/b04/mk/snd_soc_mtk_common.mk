obj-m := snd-soc-mtk-common.o
snd-soc-mtk-common-y := mtk-afe-platform-driver.o mtk-afe-fe-dai.o mtk-mmap-ion.o \
  mtk-usb-offload-ops.o mtk-sram-manager.o mtk-sp-pcm-ops.o mtk-afe-debug.o mtk-usip.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_MTK_ECCI_DRIVER=1 -DCONFIG_SND_SOC_MTK_SRAM=1

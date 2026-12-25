obj-m := snd-soc-mtk-scp-ultra.o
snd-soc-mtk-scp-ultra-y := mtk-scp-ultra-pcm.o mtk-scp-ultra-mem-control.o \
  mtk-scp-ultra-platform-driver.o mtk-scp-ultra-common.o ultra_ipi.o \
  mtk-scp-ultra_dump.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_MTK_ULTRASND_PROXIMITY=1

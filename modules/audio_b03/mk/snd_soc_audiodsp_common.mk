obj-m := snd-soc-audiodsp-common.o
snd-soc-audiodsp-common-y := audio_buf.o mtk-dsp-dai.o mtk-dsp-pcm.o mtk-dsp-common.o \
  mtk-dsp-platform-driver.o mtk-dsp-mem-control.o
include $(AUDIO_B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_SND_SOC_MTK_AUDIO_DSP=1 -DCONFIG_MTK_AUDIODSP_SUPPORT=1 -DCONFIG_MTK_TINYSYS_SCP_SUPPORT=1

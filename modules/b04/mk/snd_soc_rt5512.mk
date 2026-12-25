obj-m := snd-soc-rt5512.o
snd-soc-rt5512-y := rt5512.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_SND_SOC_MTK_AUDIO_DSP=1 -DCONFIG_SND_SOC_RT5512=1

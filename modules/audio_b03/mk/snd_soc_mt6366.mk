obj-m := snd-soc-mt6366.o
snd-soc-mt6366-y := mt6358.o
include $(AUDIO_B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_SND_SOC_AW87XXX=1 \
  -DCONFIG_SND_SOC_MT6366_ACCDET=1 -DCONFIG_MTK_VOW_SUPPORT=1

obj-m := richtek_spm_cls.o
include $(AUDIO_B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_SND_SOC_MTK_AUDIO_DSP=1 -DCONFIG_MTK_AUDIODSP_SUPPORT=1

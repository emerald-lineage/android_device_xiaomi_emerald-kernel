obj-m := mt6789-mt6366.o
include $(AUDIO_B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_MIEV=1 -DCONFIG_SND_SOC_MT6366_ACCDET=1

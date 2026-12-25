obj-m := snd-soc-aw87xxx.o
snd-soc-aw87xxx-y := aw87xxx.o aw_device.o aw_monitor.o aw_bin_parse.o aw_dsp.o aw_acf_bin.o
include $(AUDIO_B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_SND_SOC_AW87XXX=1

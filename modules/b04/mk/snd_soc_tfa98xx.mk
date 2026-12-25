obj-m := snd-soc-tfa98xx.o
snd-soc-tfa98xx-y := tfa98xx.o tfa_container.o tfa_dsp.o tfa_init.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_SND_SOC_TFA9874=1 -I$(src)/inc

obj-m := snd-soc-mt6789-afe.o
snd-soc-mt6789-afe-y := mt6789-afe-pcm.o mt6789-afe-clk.o mt6789-afe-gpio.o \
  mt6789-dai-adda.o mt6789-afe-control.o mt6789-dai-i2s.o mt6789-dai-hw-gain.o \
  mt6789-dai-src.o mt6789-dai-pcm.o mt6789-dai-hostless.o mt6789-misc-control.o
include $(AUDIO_B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_MTK_ULTRASND_PROXIMITY=1

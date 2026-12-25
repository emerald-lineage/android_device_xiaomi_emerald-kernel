obj-m := mtk-btcvsd.o
include $(AUDIO_B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

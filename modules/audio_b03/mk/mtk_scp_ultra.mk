obj-m := mtk-scp-ultra.o
include $(AUDIO_B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_MTK_TINYSYS_SCP_SUPPORT=1

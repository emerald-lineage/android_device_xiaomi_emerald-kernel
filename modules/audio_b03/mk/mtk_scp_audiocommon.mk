obj-m := mtk-scp-audiocommon.o
mtk-scp-audiocommon-y := audio_mbox.o scp_audio_driver.o scp_audio_fs.o scp_audio_ipi.o scp_audio_logger.o
include $(AUDIO_B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_MTK_TINYSYS_SCP_SUPPORT=1

obj-m := pd-chk-mt6789.o
pd-chk-mt6789-y := mtk-pd-chk-mt6789.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

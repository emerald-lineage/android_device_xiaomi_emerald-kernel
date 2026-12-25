obj-m := mtk-mmc.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

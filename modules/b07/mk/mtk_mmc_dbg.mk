obj-m := mtk-mmc-dbg.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

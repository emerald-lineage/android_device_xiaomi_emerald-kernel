obj-m := clk-mt6789-mmsys.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

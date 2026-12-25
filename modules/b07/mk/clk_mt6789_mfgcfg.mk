obj-m := clk-mt6789-mfgcfg.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

obj-m := clk-mt6789-impen.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

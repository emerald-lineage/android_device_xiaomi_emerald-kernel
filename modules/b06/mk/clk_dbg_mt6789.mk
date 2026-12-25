obj-m := clk-dbg-mt6789.o
clk-dbg-mt6789-y := clkdbg-mt6789.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

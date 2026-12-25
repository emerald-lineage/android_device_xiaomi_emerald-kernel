obj-m := clk-chk-mt6789.o
clk-chk-mt6789-y := clkchk-mt6789.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

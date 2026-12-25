obj-m := clk-common.o
clk-common-y := clk-mtk.o clk-pll.o clk-gate.o clk-mux.o clkchk.o clk-fmeter.o mtk-pd-chk.o clkdbg.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

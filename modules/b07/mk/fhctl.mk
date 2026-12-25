obj-m := fhctl.o
fhctl-y := clk-fhctl.o clk-fhctl-ap.o clk-fhctl-pll.o clk-fhctl-debug.o clk-fhctl-mcupm.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

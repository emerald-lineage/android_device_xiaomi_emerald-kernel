obj-m := clk-fmeter-mt6789.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

obj-m := clk-mt6789-i2c.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

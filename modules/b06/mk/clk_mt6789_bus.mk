obj-m := clk-mt6789-bus.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

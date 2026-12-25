obj-m := clk-disable-unused.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

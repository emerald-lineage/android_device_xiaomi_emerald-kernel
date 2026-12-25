obj-m := clk-bringup.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

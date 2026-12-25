obj-m := board_temp.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

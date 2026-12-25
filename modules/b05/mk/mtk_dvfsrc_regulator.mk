obj-m := mtk-dvfsrc-regulator.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

ccflags-y += -I$(src)
obj-m := mtk-icc-core.o
mtk-icc-core-y := core.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

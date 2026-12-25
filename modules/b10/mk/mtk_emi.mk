obj-m := mtk-emi.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

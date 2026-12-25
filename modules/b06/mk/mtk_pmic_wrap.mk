obj-m := mtk-pmic-wrap.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

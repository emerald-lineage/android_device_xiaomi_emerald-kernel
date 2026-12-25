obj-m := mtk-pmic-keys.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

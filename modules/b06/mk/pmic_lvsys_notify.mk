obj-m := pmic_lvsys_notify.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

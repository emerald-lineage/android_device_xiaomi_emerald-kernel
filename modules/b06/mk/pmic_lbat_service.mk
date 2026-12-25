obj-m := pmic_lbat_service.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

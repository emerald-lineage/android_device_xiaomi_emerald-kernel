obj-m := phy-generic.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

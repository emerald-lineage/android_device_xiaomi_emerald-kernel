obj-m := phy-mtk-ufs.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

obj-m := ufs-mediatek-dbg.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

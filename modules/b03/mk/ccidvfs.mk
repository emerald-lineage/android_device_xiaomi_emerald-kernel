obj-m := ccidvfs.o
ccidvfs-y := cci-dbg-lite.o
include $(B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)

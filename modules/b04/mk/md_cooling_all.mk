obj-m := md_cooling_all.o
md_cooling_all-y := md_cooling.o md_cooling_debugfs.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

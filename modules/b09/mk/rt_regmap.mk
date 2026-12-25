obj-m := rt-regmap.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

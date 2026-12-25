obj-m := rt5133-regulator.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

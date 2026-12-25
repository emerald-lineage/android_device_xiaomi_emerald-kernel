obj-m := bootprof.o
bootprof-y := bootprof_main.o
include $(B02)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)

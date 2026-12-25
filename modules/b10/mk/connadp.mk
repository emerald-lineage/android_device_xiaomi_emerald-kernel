obj-m := connadp.o
connadp-y := connectivity_build_in_adapter.o wmt_build_in_adapter.o adapter.o core.o
ccflags-y += -I$(srctree)
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

obj-m := aee_hangdet.o
aee_hangdet-y := hangdet.o sched_debug.o timer_list_debug.o
include $(B02)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/aee/mrdump
ccflags-y += -DMTK_HANGDET_TEST_ENABLED=0

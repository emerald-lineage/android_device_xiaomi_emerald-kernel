obj-m := iorap2.o
iorap2-y := launch_boost.o launch_boost_com.o launch_boost_collect.o launch_boost_preread.o launch_boost_clear.o launch_boost_flush.o launch_boost_dbg.o pte_hot_preread.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(srctree)

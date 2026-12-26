obj-m := gz_tz_system.o
gz_tz_system-y := dummy.o tz_system.o mtee-kree/tz_mmap.o mtee-kree/kree_mem.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -UCONFIG_TEE -DCONFIG_TEE=0
ccflags-y += -I$(src) -I$(src)/mtee-kree

obj-m := gz_main_mod.o
gz_main_mod-y := dummy.o gz_main.o mtee_ut/gz_ut.o mtee_ut/gz_shmem_ut.o mtee_ut/gz_vreg_ut.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -UCONFIG_ARM_FFA_TRANSPORT
ccflags-y += -DGZ_CHMEM_UT=0 -DGZ_SEC_STORAGE_UT=1
ccflags-y += -I$(src) -I$(src)/mtee_ut -I$(src)/include

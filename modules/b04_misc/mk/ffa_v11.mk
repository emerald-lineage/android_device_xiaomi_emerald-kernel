obj-m := ffa_v11.o
ffa_v11-y := bus.o driver.o smccc.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_ARM_FFA_SMCCC=1 -DCONFIG_ARM_FFA_TRANSPORT=1 -DMTK_ADAPTED=1 -DMTK_ADAPTED_WA=1
ccflags-y += -I$(src)

obj-m := mt6789_dcm.o
mt6789_dcm-y := mt6789_dcm_internal.o mt6789_dcm_autogen.o
include $(B01)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)

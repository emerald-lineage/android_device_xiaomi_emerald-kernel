obj-m := ccmni.o
include $(B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCCCI_CCMNI_MODULE -DMET_USER_EVENT_SUPPORT
ccflags-y += -I$(src)

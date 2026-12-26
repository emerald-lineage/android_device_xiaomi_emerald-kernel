obj-m := miev.o
miev-y := midevice.o mievent.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)

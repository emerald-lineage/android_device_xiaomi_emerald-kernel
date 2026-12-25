obj-m := c2k_usb_f_via_ets.o
c2k_usb_f_via_ets-y := f_via_ets.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

obj-m := c2k_usb_f_via_atc.o
c2k_usb_f_via_atc-y := f_via_atc.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

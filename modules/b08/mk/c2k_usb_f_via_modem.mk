obj-m := c2k_usb_f_via_modem.o
c2k_usb_f_via_modem-y := f_via_modem.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

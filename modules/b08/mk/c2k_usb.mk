obj-m := c2k_usb.o
c2k_usb-y := f_rawbulk.o rawbulk.o rawbulk_transfer.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

obj-m := mtk_usb_f_rndis.o
mtk_usb_f_rndis-y := f_rndis.o rndis.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

obj-m := extcon-mtk-usb.o
include $(B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)

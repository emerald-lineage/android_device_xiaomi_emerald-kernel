obj-m := musb_boost.o
musb_boost-y := musb_boost_common.o usb_boost_plat.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

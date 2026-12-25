obj-m := musb_main.o
musb_main-y := musb.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

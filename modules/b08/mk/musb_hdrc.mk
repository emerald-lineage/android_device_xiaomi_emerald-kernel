obj-m := musb_hdrc.o
musb_hdrc-y := musb_core.o musb_virthub.o musb_host.o musb_gadget_ep0.o musb_gadget.o \
  musb_trace.o musbhsdma.o usb20_host.o musb_dr.o mtk_qmu.o musb_qmu.o
musb_hdrc-$(CONFIG_PROC_FS) += musb_debugfs.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -UCONFIG_TCPC_CLASS

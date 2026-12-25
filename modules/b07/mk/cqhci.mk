obj-m := cqhci.o
cqhci-y := cqhci-core.o cqhci-crypto.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

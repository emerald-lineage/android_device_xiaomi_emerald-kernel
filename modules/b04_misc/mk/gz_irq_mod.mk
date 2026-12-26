obj-m := gz_irq_mod.o
gz_irq_mod-y := gz-trusty/dummy.o gz-trusty/trusty-irq.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/gz-trusty

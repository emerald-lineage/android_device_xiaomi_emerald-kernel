obj-m := gz_trusty_mod.o
gz_trusty_mod-y := gz-trusty/dummy.o gz-trusty/trusty.o gz-trusty/smcnr-table.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/gz-trusty

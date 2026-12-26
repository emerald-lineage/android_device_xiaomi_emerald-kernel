obj-m := gz_ipc_mod.o
gz_ipc_mod-y := gz-trusty/dummy.o gz-trusty/trusty-ipc.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/gz-trusty

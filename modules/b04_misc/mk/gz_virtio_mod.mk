obj-m := gz_virtio_mod.o
gz_virtio_mod-y := gz-trusty/dummy.o gz-trusty/trusty-virtio.o gz-trusty/trusty-mem.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/gz-trusty

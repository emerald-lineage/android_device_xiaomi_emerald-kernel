obj-m := gz_log_mod.o
gz_log_mod-y := gz-trusty/dummy.o gz-trusty/gz-log.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/gz-trusty

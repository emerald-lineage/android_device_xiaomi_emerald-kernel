obj-m := mi_rmap_efficiency.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)

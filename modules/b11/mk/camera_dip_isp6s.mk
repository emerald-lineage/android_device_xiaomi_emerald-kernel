obj-m := camera_dip_isp6s.o
camera_dip_isp6s-y := camera_dip.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)

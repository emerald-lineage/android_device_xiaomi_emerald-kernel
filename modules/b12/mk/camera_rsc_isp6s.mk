obj-m := camera_rsc_isp6s.o
camera_rsc_isp6s-y := engine_request.o isp_6s/camera_rsc.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)

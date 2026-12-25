obj-m := camera_fdvt_isp51.o
camera_fdvt_isp51-y := camera_fdvt.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)/inc

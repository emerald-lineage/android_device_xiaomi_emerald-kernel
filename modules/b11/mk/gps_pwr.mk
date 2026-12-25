obj-m := gps_pwr.o
gps_pwr-y := gpspwr.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

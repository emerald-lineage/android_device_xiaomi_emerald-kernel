obj-m := mcupm.o
mcupm-y := v2/mcupm_driver.o v2/mcupm_logger.o v2/mcupm_plt.o v2/mcupm_timesync.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/include -I$(src)/v2/include
ccflags-y += -DCONFIG_MTK_EMI_LEGACY=1

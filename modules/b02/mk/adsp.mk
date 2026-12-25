obj-m := adsp.o
adsp-y := adsp_core.o adsp_fs.o adsp_semaphore.o adsp_logger.o adsp_feature_table.o \
  adsp_timesync.o adsp_awake.o adsp_reserved_mem.o adsp_platform_wrap.o adsp_mbox.o \
  adsp_platform_driver.o adsp_excep.o adsp_qos.o adsp_bus_monitor.o adsp_ipic.o \
  adsp_dbg_dump.o adsp_dbg.o
include $(B02)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/include
ccflags-y += -DCONFIG_DEVICE_MODULES_MTK_DEVAPC=1
ccflags-y += -I$(DMP)/drivers/memory/mediatek
ccflags-y += -DCONFIG_MTK_EMI_LEGACY=1

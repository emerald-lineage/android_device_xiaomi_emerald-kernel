obj-m := sensorhub.o
sensorhub-y := tiny_crc8.o tiny_crc32.o ready.o ipi_comm.o sensor_comm.o \
  sensor_list.o transceiver.o share_memory.o timesync.o debug.o custom_cmd.o \
  sensor_freq.o sap_custom_cmd.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/misc/mediatek/sensor/2.0/core \
  -I$(DMP)/drivers/misc/mediatek/scp/include \
  -I$(DMP)/drivers/misc/mediatek/scp/rv \
  -I$(DMP)/drivers/misc/mediatek/include
# CONFIG_BUILD_TARGET_TANZANITE в стоке не включён (в stock sensorhub.ko нет charge_current_*
# строк/импортов); CONFIG_MTK_SENSORHUB=1 и CONFIG_MTK_TINYSYS_SAP_SUPPORT=1 уже в mgk_defs.

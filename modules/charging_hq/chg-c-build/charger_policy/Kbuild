obj-m := main_chg.o
main_chg-y := hq_charger_manager.o hq_jeita.o hq_charge_sysfs.o xm_smart_chg.o
DMP := /mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules
ccflags-y += -I$(src) -I$(src)/.. -I$(src)/../charger_class -I$(src)/../common -I$(src)/../common/include -I$(src)/../fuelgauge \
  -I$(DMP)/include -I$(DMP)/drivers/power/supply \
  -I$(DMP)/drivers/misc/hq_typec/tcpc -I$(DMP)/drivers/misc/hq_typec/tcpc/inc \
  -I$(DMP)/drivers/misc/mediatek/typec/tcpc/inc -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/power_throttling -I$(DMP)/drivers/misc/hqsysfs \
  -I$(DMP)/drivers/gpu/drm/mediatek/mediatek_v2 \
  -DCONFIG_XIAOMI_SMART_CHG=1 -DCONFIG_XM_FG_I2C_ERR=1 -DCONFIG_PD_BATTERY_SECRET=1 \
  -DCONFIG_TCPC_CLASS=1 -DCONFIG_XM_CHG_ANIMATION=1 -DCONFIG_USB_MTK_HDRC=1 -DCONFIG_MIEV=1

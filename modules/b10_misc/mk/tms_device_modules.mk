obj-m := tms_device_modules.o
tms_device_modules-y := tms_common.o nfc/nfc_common.o nfc/nfc_driver.o \
  guidev/guide_driver.o debuger/logger.o debuger/debuger.o debuger/checker.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# BUILD/Makefile донора: 7 объектов (tms_common, nfc/nfc_common, nfc/nfc_driver,
# guidev/guide_driver, debuger/{logger,debuger,checker}).
# Сверка со стоком 305: TMS_DEBUGER_LOGGER/TMS_DEBUGER_CHECKER НЕ заданы — в стоковом
# .ko нет logger_cache/checker_trace/logger_init/checker_trace и импортов
# __kfifo_in/__kfifo_out/ktime_get_real_ts64/seq_write/vsnprintf/memcpy/__kmalloc_noprof.
# CONFIG_TMS_GUIDE_DEVICE=1 — в стоке guidev активен (sysfs_create_link из guide_driver,
# а не sysfs_remove_link из ветки !GUIDE в nfc_driver.c), tms_common вызывает tms_guide_init.
# CONFIG_TMS_NFC_DEVICE не задан (в коде не используется); CONFIG_TMS_ESE_DEVICE не задан
# (в стоке нет ese_* символов, только nfc_ioctl_*_ese_state из nfc_driver.c).
# depends nfc_i2c: guide_driver.c (ветка OTHER_NFC) вызывает внешние nfc_i2c_dev_{probe,
# remove,suspend,resume} из nfc_i2c.ko (B09); их symvers-строки уже есть в stock.symvers.all,
# экспортов нет.
ccflags-y += -DCONFIG_TMS_GUIDE_DEVICE=1

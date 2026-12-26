obj-m := nfc_i2c.o
nfc_i2c-y := common.o common_ese.o i2c_drv.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat/mt6789/include \
  -I$(DMP)/drivers/misc/mediatek/pmic/include
# Стоковый nfc_i2c.ko (53776 Б, depends —, 32 kCFI, 6 экспортов: nfc_ese_pwr,
# perform_ese_cold_reset, nfc_i2c_dev_{probe,remove,suspend,resume}) НЕ содержит cold_reset.c
# (cold_reset_thread_handler/nfc_dev_func/...), nfc_vbat_monitor.o и module_init/exit:
# в его импортах нет i2c_register/del_driver, kthread_create_on_node, msleep,
# wake_up_process; cold reset-таймер (cold_reset_gaurd_timer_callback) и
# perform_ese_cold_reset — из common_ese.c. CONFIG_NXP_COLD_RESET и
# CONFIG_NXP_NFC_VBAT_MONITOR не задаём; в копии i2c_drv.c экспортированы 4 функции
# nfc_i2c_dev_*, а module_init/driver-таблица убраны (как в стоковом .ko).

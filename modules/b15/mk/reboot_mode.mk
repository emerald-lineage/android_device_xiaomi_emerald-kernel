obj-m := reboot-mode.o
include $(B15)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: reboot-mode.ko в stock-vramdisk и stock-dlkm (sha256 идентичны,
# 18304 Б, 3e8153801d2df3f4ef75a437df0af6305f1ba03cf05cf94de4e57e3bf0dcf71d),
# разделы vendor_dlkm+vendor_ramdisk (один .ko в оба; проверяется по
# stock-vramdisk). depends —, импортов 15, экспортов 4 (reboot_mode_register,
# reboot_mode_unregister, devm_reboot_mode_register,
# devm_reboot_mode_unregister; EXPORT_SYMBOL_GPL), modinfo name=reboot_mode,
# author Andy Yan <andy.yan@rock-chips.com>, description "System reboot mode
# core library", license GPL v2.
# Источник: Xiaomi_Kernel_OpenSource/drivers/power/reset/reboot-mode.c
# (в стоке строка пути drivers/power/reset/reboot-mode.c). Заголовок
# <linux/reboot-mode.h> берётся из common/include/linux/reboot-mode.h (байт-в-
# байт равен Xiaomi_Kernel_OpenSource/include/linux/reboot-mode.h; снимок
# лежит в src/Xiaomi_Kernel_OpenSource/include/linux/reboot-mode.h).
# 1 объект reboot-mode.o. CONFIG-веток нет. Экспорты patch_exports_to_stock.py
# приведёт к CRC стока (devm_reboot_mode_register 0x17956f05 и др. из
# stock.symvers.all) — нужно потребителям (syscon-reboot-mode).

obj-m := rtc-mt6397.o
include $(B15)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/rtc-mt6397.ko (vendor_ramdisk, 54448 Б, f365e494e38a3c
# 783f829bd9c88b7b4990a9ab759ce2af07e71cc01d2c6e902b), depends —, импортов 60,
# экспортов 0 (глобальные alarm_set_power_on, mtk_rtc_lp_exception,
# mtk_rtc_save_pwron_time, mtk_rtc_is_pwron_alarm без EXPORT_SYMBOL), modinfo
# name=rtc_mt6397, author Tianping Fang <tianping.fang@mediatek.com>,
# description "RTC Driver for MediaTek MT6397 PMIC", license GPL v2, parms
# rtc_show_time / rtc_show_alarm / rtc_eosc_cali_td, aliases
# mediatek,{mt6323,mt6357,mt6358,mt6359p,mt6397}-rtc.
# Источник — MTK-вариант MTK_kernel_device_modules/drivers/rtc/rtc-mt6397.c
# (1512 строк): mt6357/mt6358/mt6359p_rtc_data, SUPPORT_PWR_OFF_ALARM и
# SUPPORT_EOSC_CALI определены в $(DMP)/include/linux/mfd/mt6397/rtc.h; в стоке
# строка ../kernel_device_modules-6.12/drivers/rtc/rtc-mt6397.c, строки mt6357/
# mt6358/mt6359p, alarm_set_power_on, rtc_eosc_cali_td. Xiaomi-вариант
# Xiaomi_Kernel_OpenSource/drivers/rtc/rtc-mt6397.c (363 строки) содержит только
# mt6323/mt6358 и не имеет parms — status.tsv source_path указывает Xiaomi
# (расхождение, как reset_ti_syscon, не правился).
# BUILD.bazel define_mgk_ddk_ko rtc-mt6397: srcs [rtc-mt6397.c], copts нет.
# 1 объект rtc-mt6397.o. Заголовки <linux/mfd/mt6397/{core,rtc}.h>,
# <linux/mfd/mt6357/registers.h>, <linux/mfd/mt6358/registers.h>,
# <linux/mfd/mt6359p/registers.h> — из $(DMP)/include (идёт первым -I; в
# common/include лежит урезанный rtc.h без SUPPORT_*, он не выбирается).
# CONFIG_PM_SLEEP=y, CONFIG_PM=y (out/.config);
# CONFIG_DEVICE_MODULES_RTC_DRV_MT6397=1 (mgk_defs) — при сборке модуля
# IS_BUILTIN() в module.h всё равно сводит subsys_initcall к module_init.

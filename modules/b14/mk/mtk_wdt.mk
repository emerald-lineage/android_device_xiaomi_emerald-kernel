obj-m := mtk_wdt.o
include $(B14)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -DMTK_WDT_TEST_ENABLED=0
# Сток: stock-vramdisk/mtk_wdt.ko (vendor_ramdisk, 26016 Б,
# sha256 6485c1a9…), depends —, импорты 24, экспортов 0, author Matthias Brugger,
# description "Mediatek WatchDog Timer Driver", version 1.0, license GPL,
# parms timeout (uint) / nowayout (bool), aliases of:N*T*Cmediatek,{mt2712,
# mt6589,mt8183,mt8192,mt8195}-wdt.
# Источник: MTK_kernel_device_modules/drivers/watchdog/mtk_wdt.c (11238 Б);
# BUILD.bazel define_mgk_ddk_ko mtk_wdt: srcs условно mtk_wdt.c при
# CONFIG_DEVICE_MODULES_MEDIATEK_WATCHDOG, includes ["include"] (каталога
# include/ и *.h в watchdog/ нет), local_defines ["MTK_WDT_TEST_ENABLED=0"]
# (в исходнике макрос не используется — оставлен для паритета с BUILD.bazel).
# Выбор варианта: в Xiaomi_Kernel_OpenSource/drivers/watchdog/mtk_wdt.c
# (13667 Б) другие device_id (mt6735/mt6795/mt7986/mt7988/mt8186/mt8188), в
# стоке их нет — взят MTK-вариант (status.tsv source_path указывает Xiaomi,
# расхождение как у mtk_cqdma, не правился).
# 1 объект mtk_wdt.o. CONFIG-ветки: CONFIG_MEDIATEK_WATCHDOG_STOP_ON_REBOOT и
# CONFIG_PM_SLEEP && CONFIG_MEDIATEK_WATCHDOG_PM — макросов нет ни в mgk_defs,
# ни в out/.config (в стоке нет watchdog_stop_on_reboot/dev_pm_ops).
# <dt-bindings/reset/{mt2712,mt8183,mt8192,mt8195}-resets.h> — из
# common/include (стандартный include ядра).


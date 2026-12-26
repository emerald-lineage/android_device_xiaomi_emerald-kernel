obj-m := timer-mediatek.o
include $(B16)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DTIMER_MEDIATEK_TEST_ENABLED=0
ccflags-y += -I$(src) -I$(srctree)/drivers/clocksource \
  -I$(DMP)/drivers/clocksource
# Сток: stock-vramdisk/timer-mediatek.ko (vendor_ramdisk, 23408 Б, sha256
# 6a9fc7deab9485b3528b763c4ad19be5953f77e2df2f47b00714e2b7f83a6d87),
# depends —, импортов 23 (__versions), экспортов 0, modinfo
# name=timer_mediatek, description "MEDIATEK Module Timer driver", license
# GPL v2, alias в modinfo нет (MODULE_DEVICE_TABLE(of) в исходнике нет;
# compatible "mediatek,mt6765-timer" в of_match_table, ветка `#ifdef MODULE`
# с platform_driver, а не TIMER_OF_DECLARE).
# Источник — MTK-вариант MTK_kernel_device_modules/drivers/clocksource/
# timer-mediatek.c (392 строки, +timer-mediatek-trace.h): описание
# "MEDIATEK Module Timer driver", trace event timer_set_next_event
# (TRACE_SYSTEM mtk_timer), module_platform_driver. В Xiaomi-варианте
# (341 строка) нет trace/DESCRIPTION/платформенного драйвера для модуля.
# status.tsv source_path указывает Xiaomi_Kernel_OpenSource/drivers/
# clocksource/timer-mediatek.c — расхождение, не правился.
# BUILD.bazel define_mgk_ddk_ko timer-mediatek: conditional_srcs
# CONFIG_DEVICE_MODULES_MTK_TIMER -> timer-mediatek.c, hdrs glob *.h,
# includes ["."], copts [-I$(srctree)/drivers/clocksource,
# -I$(DEVICE_MODULES_PATH)/drivers/clocksource, -Wall, -Werror],
# local_defines [TIMER_MEDIATEK_TEST_ENABLED=0]. 1 объект timer-mediatek.o.
# CONFIG_DEVICE_MODULES_MTK_TIMER=1 (mgk_defs); -Wall/-Werror из copts не
# дублируются (common.mk WARN содержит -Wno-error), макрос
# TIMER_MEDIATEK_TEST_ENABLED в исходнике не проверяется.
# timer-of.h берётся из common/drivers/clocksource через
# -I$(srctree)/drivers/clocksource; timer-mediatek-trace.h — из -I$(src).

obj-m := mtk-kpd.o
include $(B13)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/mtk-kpd.ko (vendor_ramdisk, 26088 Б,
# sha256 92c754f8…), depends —, импорты 34, экспортов 1
# (ktf_mtk_kpd_test — EXPORT_SYMBOL в конце файла), MODULE_LICENSE "GPL",
# description "MTK Keypad (KPD) Driver".
# Источник: drivers/input/keyboard/mtk-kpd.c; BUILD.bazel define_mgk_ddk_ko
# mtk-kpd: srcs ["mtk-kpd.c"] → 1 объект mtk-kpd.o (имя .ko с дефисом,
# modinfo name=mtk_kpd). CONFIG-веток в .c нет (CONFIG_KEYBOARD_MTK_KPD=1 в
# mgk_defs лишь выбор в Makefile). includes["."].

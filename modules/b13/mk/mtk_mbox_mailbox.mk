obj-m := mtk-mbox-mailbox.o
include $(B13)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/mtk-mbox-mailbox.ko (vendor_ramdisk, 21792 Б,
# sha256 b9c79b49…), depends —, импорты 24, экспортов 0, MODULE_LICENSE
# "GPL v2". Не путать с stock-vramdisk/mtk-mbox.ko (другой модуль).
# Источник: drivers/mailbox/mtk-mbox-mailbox.c; BUILD.bazel
# define_mgk_ddk_ko mtk-mbox-mailbox: srcs ["mtk-mbox-mailbox.c"],
# includes ["."] → 1 объект mtk-mbox-mailbox.o, module_init(...).
# В файле #define MBOX_TIMESTAMP (включён; импорты
# __of_parse_phandle_with_args/of_address_to_resource — из этого блока).
# CONFIG_OF_RESERVED_MEM=y (out/.config) → include of_reserved_mem.h;
# CONFIG_MTK_SCMI_TIMEOUT_HOOK не задан (нет ни в mgk_defs, ни в out/.config)
# → ветка trace/hooks/scmi.h выключена (в стоке нет
# register_trace_android_vh_scmi_timeout_sync).
# <linux/soc/mediatek/mtk_sip_svc.h> — из $(DMP)/include,
# <asm/arch_timer.h> — из arch/arm64 дерева ядра.

obj-m := mtk_rpmsg_mbox.o
include $(B13)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(srctree)/drivers/rpmsg
# Сток: stock-dlkm/lib/modules/mtk_rpmsg_mbox.ko (vendor_dlkm+vendor_ramdisk,
# 20328 Б, sha256 620ac197…; копии в stock-dlkm и stock-vramdisk идентичны),
# depends mtk-mbox, импорты 15, экспорты 3 (mtk_mbox_send,
# mtk_rpmsg_create_channel, mtk_rpmsg_create_device — EXPORT_SYMBOL_GPL),
# description "MediaTek rpmsg driver", MODULE_LICENSE "GPL v2".
# Источник: MTK_kernel_device_modules/drivers/rpmsg/mtk_rpmsg_mbox.c
# (251 строка; строка пути в стоке — ../kernel_device_modules-6.12/drivers/
# rpmsg/mtk_rpmsg_mbox.c); BUILD.bazel define_mgk_ddk_ko mtk_rpmsg_mbox:
# srcs ["mtk_rpmsg_mbox.c"], copts -I$(srctree)/drivers/rpmsg,
# ko_deps //drivers/soc/mediatek:mtk-mbox → 1 объект mtk_rpmsg_mbox.o.
# "rpmsg_internal.h" — из $(srctree)/drivers/rpmsg;
# <linux/soc/mediatek/mtk-mbox.h> и <linux/rpmsg/mtk_rpmsg.h> — из
# $(DMP)/include (в INCS). CONFIG-веток в файле нет. Провайдер mtk-mbox:
# stock-vramdisk/mtk-mbox.ko (экспорты mtk_mbox_{write,check_send_irq,
# trigger_irq} есть в stock.symvers.all), rpmsg_register_device — vmlinux.
# Один .ko кладётся в оба раздела (vendor_ramdisk и vendor_dlkm).

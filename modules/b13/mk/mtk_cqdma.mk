obj-m := mtk-cqdma.o
include $(B13)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(srctree)/drivers/dma/mediatek
# Сток: stock-dlkm/lib/modules/mtk-cqdma.ko (vendor_dlkm, 38776 Б,
# sha256 e38def93…), depends —, импорты 62, экспортов 0, import_ns нет,
# description "MediaTek CQDMA Controller Driver", author Shun-Chih Yu,
# aliases of:N*T*Cmediatek,cqdma / of:N*T*Cmediatek,mt6853-cqdma.
# Источник: MTK_kernel_device_modules/drivers/dma/mediatek/mtk-cqdma.c
# (965 строк; BUILD.bazel define_mgk_ddk_ko mtk-cqdma: srcs mtk-cqdma.c,
# copts -I$(srctree)/drivers/dma/mediatek). ВАЖНО: в дереве есть второй
# вариант Xiaomi_Kernel_OpenSource/drivers/dma/mediatek/mtk-cqdma.c
# (935 строк: alias только mt6765-cqdma, devm_platform_ioremap_resource,
# без dma_set_mask) — в стоке строка пути
# "../kernel_device_modules-6.12/drivers/dma/mediatek/mtk-cqdma.c",
# aliases mediatek,cqdma и mediatek,mt6853-cqdma, импорты dma_set_mask,
# devm_ioremap_resource, platform_get_resource → собран MTK-вариант
# (status.tsv source_path указывает Xiaomi — расхождение, см. prep-sub2).
# 1 объект mtk-cqdma.o. #include "../virt-dma.h" берётся из
# $(srctree)/drivers/dma (через -I$(srctree)/drivers/dma/mediatek), он же
# тянет "dmaengine.h" из того же каталога; в src не копируются.
# Ветки: CONFIG_ARCH_DMA_ADDR_T_64BIT=y из out/.config.

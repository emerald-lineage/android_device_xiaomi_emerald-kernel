obj-m := spi-mt65xx.o
include $(B15)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
ccflags-y += -DFTS_TS_ADD
# Сток: stock-vramdisk/spi-mt65xx.ko (vendor_ramdisk, 71016 Б, sha256
# 5a640cff8d8fc454da09ba63a000f35a0eb0f36d3a042f49d3c3512dc88342ac),
# depends irq-dbg, импортов 75 (mt_irq_dump_status из irq-dbg; log_*_mmio,
# __arm_smccc_smc, clk_*, dma_*, gpiod_* из vmlinux), экспортов 3
# (mtk_spi_set_autosuspend_delay, mt_spi_disable_master_clk,
# mt_spi_enable_master_clk), modinfo name=spi_mt65xx, author
# Leilk Liu <leilk.liu@mediatek.com>, description "MTK SPI Controller driver",
# license GPL v2, alias platform:mtk-spi, 17 compatible (mt2701..mt6899,
# mt6858, mt6893, mt6991). Строка пути в стоке:
# ../kernel_device_modules-6.12/drivers/spi/spi-mt65xx.c → сборка из
# MTK-варианта (в Xiaomi-варианте нет mt6899/mt6858/mt6991; status.tsv
# указывает Xiaomi_Kernel_OpenSource/... — расхождение, не правился).
# BUILD.bazel define_mgk_ddk_ko spi-mt65xx: srcs [spi-mt65xx.c],
# ko_deps [irq-dbg]. Makefile: obj-$(CONFIG_DEVICE_MODULES_SPI_MT65XX);
# CONFIG_DEVICE_MODULES_SPI_MT65XX=1 есть в mgk_defs. 1 объект spi-mt65xx.o.
# Заголовки <linux/platform_data/spi-mt65xx.h>,
# <linux/soc/mediatek/mtk_sip_svc.h> — из $(DMP)/include (common.mk INCS).
# CONFIG_ARCH_DMA_ADDR_T_64BIT, CONFIG_HIGHMEM — из out/.config.
# -DFTS_TS_ADD обязателен: в spi-mt65xx.c ctrl->num_chipselect =
# mdata->pad_num только под #ifdef FTS_TS_ADD (1869-1871), иначе probe
# падает на проверке pad_num != num_chipselect (-EINVAL); в DT emerald
# /soc/spi1@11010000 pad-select = <0 1>, cs-gpios нет. Проверка
# !cs_gpiods && num_chipselect > 1 — под #ifndef FTS_TS_ADD (1980-1985).

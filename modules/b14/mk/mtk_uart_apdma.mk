obj-m := mtk-uart-apdma.o
include $(B14)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(srctree)/drivers/dma/mediatek
# Сток: stock-vramdisk/mtk-uart-apdma.ko (vendor_ramdisk, 77768 Б,
# sha256 cbe6e396…), depends irq-dbg, импорты 68, экспорты 22
# (mtk_save_uart_apdma_reg, mtk_uart_apdma_{data_dump,debug_dump,enable_vff,
# end_record,start_record,polling_rx_finish,polling_tx_finish,record_dbg},
# mtk_uart_get/set_apdma_*, mtk_uart_{get,set}_{t,r}x_res_status,
# mtk_uart_rx_setting, mtk_uart_get_apdma_rpt), description "MediaTek UART
# APDMA Controller Driver", author Long Cheng, license GPL v2, aliases
# of:N*T*Cmediatek,{mt6577,mt2712,mt6779,mt6985}-uart-dma.
# Источник: MTK_kernel_device_modules/drivers/dma/mediatek/mtk-uart-apdma.c
# (59354 Б); строка пути в стоке —
# ../kernel_device_modules-6.12/drivers/dma/mediatek/mtk-uart-apdma.c.
# Выбор варианта: Xiaomi_Kernel_OpenSource/.../mtk-uart-apdma.c (16937 Б) —
# старый драйвер только с mt6577-uart-dma, в стоке есть mt6779/mt6985 и
# 22 экспорта → взят MTK-вариант (status.tsv source_path указывает Xiaomi,
# расхождение как у mtk_cqdma, не правился).
# BUILD.bazel define_mgk_ddk_ko mtk-uart-apdma: srcs ["mtk-uart-apdma.c"],
# ko_deps irq-dbg, copts -I$(srctree)/drivers/dma/mediatek.
# 1 объект mtk-uart-apdma.o. Относительные include: "../virt-dma.h"
# разрешается через -I$(srctree)/drivers/dma/mediatek →
# $(srctree)/drivers/dma/virt-dma.h; "../../tty/serial/8250/8250.h" →
# $(srctree)/drivers/tty/serial/8250/8250.h (оба из common 6.12.30, в src не
# копируются, как mtk_cqdma в b13). <linux/serial_8250.h> — common/include.
# Ветки: CONFIG_MTK_UARTHUB=1 (mgk_defs) — блоки uarthub (в стоке импорты
# ioremap_prot/iounmap/arm64_use_ng_mappings/of_property_read_u32_index и
# of_find_property); CONFIG_MTK_IRQ_DBG=1 и CONFIG_MTK_SDA=1 (mgk_defs) —
# mt_irq_dump_status (провайдер irq-dbg.ko в stock-vramdisk, символ в
# stock.symvers.all); CONFIG_FPGA_EARLY_PORTING не задан; CONFIG_PM_SLEEP=y
# (out/.config); CONFIG_UART_DMA_DATA_RECORD захардкожен в файле (#define).
# depends irq-dbg — из ko_deps стока; patch_depends_to_stock.py сверит строку.


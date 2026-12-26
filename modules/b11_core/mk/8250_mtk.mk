obj-m := 8250_mtk.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(srctree)/drivers/tty/serial/8250 \
  -I$(DMP)/drivers/tty/serial/8250
# Сток: stock-vramdisk/8250_mtk.ko (vendor_ramdisk), путь
# ../kernel_device_modules-6.12/drivers/tty/serial/8250/8250_mtk.c,
# depends mtk-uart-apdma,irq-dbg. 1 объект 8250_mtk.c.
# CONFIG_DEVICE_MODULES_SERIAL_8250_MT6577=1, CONFIG_MTK_UARTHUB=1,
# CONFIG_MTK_IRQ_DBG=1 — в mgk_defs; CONFIG_SERIAL_8250_DMA=1 — из out/.config
# (в стоке apdma-ветки и mtk_uart_* импорты); CONFIG_FPGA_EARLY_PORTING не задан.
# Относительные include "../../../dma/mediatek/mtk-uart-apdma.h" и
# "../../../misc/mediatek/uarthub/common/uarthub_drv_export.h" разрешаются через
# -I$(DMP)/drivers/tty/serial/8250 (тот же относительный путь от каталога DMP);
# "8250.h" и "../serial_base.h" — из $(srctree)/drivers/tty/serial/8250.

obj-m := i2c-mt65xx.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(srctree)/drivers/i2c/busses -I$(DMP)/drivers/i2c/busses
# Сток: stock-vramdisk/i2c-mt65xx.ko (vendor_ramdisk), путь
# ../kernel_device_modules-6.12/drivers/i2c/busses/i2c-mt65xx.c,
# depends pinctrl-mtk-common-v2_debug (импорт gpio_dump_regs_range).
# 1 объект i2c-mt65xx.c (BUILD.bazel i2c-mt65xx: srcs i2c-mt65xx.c, ko_deps
# pinctrl-mtk-common-v2_debug, copts -I$(srctree)/$(src) -I$(srctree)/drivers/i2c/busses/).
# CONFIG_DEVICE_MODULES_I2C_MT65XX=1 — в mgk_defs; CONFIG_PM_SLEEP=y — из out/.config.
# CONFIG_FPGA_EARLY_PORTING и CONFIG_MTK_SENTRY_MODE не заданы (их нет в mgk_defs/out/.config).
# Экспорты стока: mtk_i2c_clock_enable_ex, mtk_i2c_clock_disable_ex, scp_wake_request,
# scp_wake_release (4); TRACE_MMIO_ACCESS=y из out/.config даёт импорты log_*_mmio.

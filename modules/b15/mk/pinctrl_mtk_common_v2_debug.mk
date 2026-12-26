obj-m := pinctrl-mtk-common-v2_debug.o
include $(B15)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_DEVICE_MODULES_EINT_MTK=1
ccflags-y += -I$(src) -I$(srctree)/drivers/pinctrl/mediatek
# Сток: stock-vramdisk/pinctrl-mtk-common-v2_debug.ko (vendor_ramdisk, 29304 Б,
# sha256 f3308801…), depends pinctrl-mtk-v2, импортов 28 (в т.ч. mtk_hw_set_value,
# mtk_hw_get_value, mt63xx_hw_set_value, mtk_pctrl_show_one_pin, mtk_is_virt_gpio
# из pinctrl-mtk-v2; proc_*, seq_*, *_user, sscanf, delay, gpiolib), экспортов 2
# (gpio_dump_regs, gpio_dump_regs_range), modinfo name=pinctrl_mtk_common_v2_debug,
# description "MediaTek Pinctrl DEBUG Driver", license GPL v2.
# Источник: MTK_kernel_device_modules/drivers/pinctrl/mediatek/
# pinctrl-mtk-common-v2_debug.c + pinctrl-paris.h, pinctrl-mtk-common-v2.h,
# mtk-eint.h (debug.h не включается и в BUILD.bazel не указан).
# BUILD.bazel define_mgk_ddk_ko pinctrl-mtk-common-v2_debug: srcs
# [pinctrl-mtk-common-v2_debug.c, pinctrl-mtk-common-v2.h, pinctrl-paris.h],
# copts -I$(srctree)/drivers/pinctrl/mediatek, ko_deps :pinctrl-mtk-v2.
# 1 объект pinctrl-mtk-common-v2_debug.o. Include <../../gpio/gpiolib.h> и
# "../core.h" (через pinctrl-paris.h) разрешаются -I$(srctree)/drivers/pinctrl/
# mediatek. CONFIG_PROC_FS=y (out/.config) — proc_*/seq_* как в стоке;
# CONFIG_DEBUG_FS=y; CONFIG_DEVICE_MODULES_EINT_MTK=1 — как в стоке.
# Зависимость pinctrl-mtk-v2: символы есть в stock.symvers.all.

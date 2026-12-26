obj-m := pinctrl-mt6789.o
include $(B15)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_DEVICE_MODULES_EINT_MTK=1
ccflags-y += -I$(src) -I$(srctree)/drivers/pinctrl/mediatek
# Сток: stock-vramdisk/pinctrl-mt6789.ko (vendor_ramdisk, 108536 Б,
# sha256 21261365…), depends pinctrl-mtk-v2, импортов 7 (mtk_paris_pinctrl_probe,
# mtk_paris_pinctrl_pm_ops, mtk_pinconf_adv_drive_{get,set},
# mtk_pinconf_bias_{get,set}_combo, __platform_driver_register), экспортов 0,
# modinfo name=pinctrl_mt6789, description "MediaTek MT6789 Pinctrl Driver",
# license GPL v2, alias of:N*T*Cmediatek,mt6789-pinctrl.
# Источник: MTK_kernel_device_modules/drivers/pinctrl/mediatek/
# {pinctrl-mt6789.c,pinctrl-mtk-mt6789.h} + pinctrl-paris.h,
# pinctrl-mtk-common-v2.h, mtk-eint.h (pinctrl-mtk-mt6789.h включает
# pinctrl-paris.h). BUILD.bazel define_mgk_ddk_ko pinctrl-mt6789: srcs
# [pinctrl-mt6789.c, pinctrl-mtk-common-v2.h, pinctrl-paris.h,
# pinctrl-mtk-mt6789.h], copts -I$(srctree)/drivers/pinctrl/mediatek,
# ko_deps :pinctrl-mtk-v2. 1 объект pinctrl-mt6789.o.
# CONFIG_PINCTRL_MT6789=1 в mgk_defs; CONFIG_DEVICE_MODULES_EINT_MTK=1 — как в
# стоке (select от PARIS); CONFIG_DEBUG_FS=y (out/.config). Импорты
# mtk_paris_pinctrl_* / mtk_pinconf_* экспортирует сток pinctrl-mtk-v2,
# в stock.symvers.all есть → depends pinctrl-mtk-v2 (порядок поправит
# patch_depends_to_stock, если нужно).

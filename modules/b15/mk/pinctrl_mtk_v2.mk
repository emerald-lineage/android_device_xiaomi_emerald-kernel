obj-m := pinctrl-mtk-v2.o
pinctrl-mtk-v2-y := mtk-eint.o pinctrl-mtk-common-v2.o pinctrl-paris.o
include $(B15)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
# CONFIG_DEVICE_MODULES_EINT_MTK в mgk_defs нет: в стоке EINT=m (mtk-eint.c
# в модуле, mtk_build_eint зовёт of_property_read_bool("interrupt-controller")
# и mtk_eint_do_init); без макроса mtk-eint.h даёт static inline и mtk-eint.c
# не собирается. V2/PARIS в исходниках не проверяются.
ccflags-y += -DCONFIG_DEVICE_MODULES_EINT_MTK=1
ccflags-y += -I$(src) -I$(srctree)/drivers/pinctrl/mediatek
# Сток: stock-vramdisk/pinctrl-mtk-v2.ko (vendor_ramdisk, 112216 Б,
# sha256 b90f8ebd…), depends —, импортов 63, экспортов 38 (6 eint + 27 common-v2
# + 5 paris: mtk_eint_do_*, dump_eint_pin_status, mtk_hw_*, mtk_pinconf_*,
# mtk_paris_pinctrl_{probe,pm_ops}, mt63xx_*, mtk_build_eint, mtk_pctrl_show_one_pin,
# mtk_is_virt_gpio, mtk_eh_ctrl), modinfo name=pinctrl_mtk_v2, строки путей
# ../kernel_device_modules-6.12/drivers/pinctrl/mediatek/{mtk-eint.c,
# pinctrl-mtk-common-v2.c,pinctrl-paris.c}, description — 3 (EINT, Common V2,
# Paris), author Sean Wang, license GPL v2 ×3.
# Источник: MTK_kernel_device_modules/drivers/pinctrl/mediatek/
# {mtk-eint.c,pinctrl-mtk-common-v2.c,pinctrl-paris.c,mtk-eint.h,
# pinctrl-mtk-common-v2.h,pinctrl-paris.h}. BUILD.bazel define_mgk_ddk_ko
# pinctrl-mtk-v2: conditional_srcs EINT_MTK → mtk-eint.c, PINCTRL_MTK_V2 →
# pinctrl-mtk-common-v2.c, PINCTRL_MTK_PARIS → pinctrl-paris.c, includes
# mtk-eint.h/pinctrl-mtk-common-v2.h/pinctrl-paris.h, copts
# -I$(srctree)/drivers/pinctrl/mediatek. 3 объекта.
# Головные include: "../core.h" и др. из pinctrl-paris.h, "../../gpio/gpiolib.h"
# — разрешаются через -I$(srctree)/drivers/pinctrl/mediatek (common 6.12,
# drivers/pinctrl/core.h, drivers/gpio/gpiolib.h на месте); <dt-bindings/pinctrl/
# mt65xx.h> — common/include. CONFIG_DEBUG_FS=y (out/.config) → mtk_conf_items
# (в стоке есть строки tdsel/drive-strength-adv). CONFIG_FPGA_EARLY_PORTING не
# задан. depends —; свой symvers не нужен.

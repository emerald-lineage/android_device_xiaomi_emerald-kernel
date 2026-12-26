obj-m := mtk_dramc.o
mtk_dramc-y := dramc.o dramc_bin.o
include $(B13)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -UCONFIG_MTK_DRAMC
# Сток: stock-vramdisk/mtk_dramc.ko (vendor_ramdisk, 40544 Б,
# sha256 14f32283…), depends —, импорты 19, экспорты 4
# (mtk_dramc_get_steps_freq, mtk_dramc_get_data_rate, mtk_dramc_get_mr4,
# mtk_dramc_get_ddr_type — все EXPORT_SYMBOL в dramc.c), две пары
# MODULE_AUTHOR/DESCRIPTION (dramc.c "MediaTek DRAMC Driver" и dramc_bin.c
# "DRAMC BINNING Test"), в стоке init_module (module_init).
# Источник: drivers/memory/mediatek/{dramc.c,dramc_bin.c}; BUILD.bazel
# define_mgk_ddk_ko mtk_dramc: srcs ["dramc.c","dramc_bin.c"] → 2 объекта
# mtk_dramc-y := dramc.o dramc_bin.o. В стоке строка пути
# "../kernel_device_modules-6.12/drivers/memory/mediatek/dramc_bin.c".
# mgk_defs.mk задаёт CONFIG_MTK_DRAMC=1; в dramc.c:1136
# "#if IS_BUILTIN(CONFIG_MTK_DRAMC)" дал бы subsys_initcall_sync вместо
# module_init(dramc_drv_init) (в стоке init_module) — снимаем макрос
# локально (-UCONFIG_MTK_DRAMC), как CONFIG_DEVICE_MODULES_MFD_MT6397.
# dramc_bin.c даёт сильный mtk_dramc_binning_test вместо __weak из dramc.c.
# <soc/mediatek/dramc.h> — из $(DMP)/include (в INCS).

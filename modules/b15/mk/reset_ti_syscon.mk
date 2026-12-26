obj-m := reset-ti-syscon.o
include $(B15)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/reset-ti-syscon.ko (vendor_ramdisk, 17408 Б,
# sha256 d714f88b…), depends —, импортов 12 (devm_kmalloc, devm_reset_controller_
# register, of_get_property, of_property_read_variable_u32_array, regmap_read,
# regmap_update_bits_base, syscon_node_to_regmap, usleep_range_state,
# __platform_driver_register/unregister, _dev_err, __stack_chk_fail),
# экспортов 0, modinfo name=reset_ti_syscon, author Andrew F. Davis / Suman Anna,
# description "TI SYSCON Regmap Reset Driver", license GPL v2, aliases
# of:N*T*Cti,syscon-reset, of:N*T*Cti,syscon-resetC*. Символы ti_syscon_reset и
# импорт usleep_range_state (ветка reset-duration-us) есть только в
# MTK-варианте источника → взят MTK_kernel_device_modules/drivers/reset/
# reset-ti-syscon.c (status.tsv указывает Xiaomi_Kernel_OpenSource/... —
# расхождение, не правился).
# BUILD.bazel define_mgk_ddk_ko reset-ti-syscon: srcs [reset-ti-syscon.c],
# copts нет. Makefile: obj-$(CONFIG_DEVICE_MODULES_RESET_TI_SYSCON) (+=);
# CONFIG_DEVICE_MODULES_RESET_TI_SYSCON=1 есть в mgk_defs. 1 объект
# reset-ti-syscon.o. Заголовки <linux/mfd/syscon.h>, <linux/reset-controller.h>
# и <dt-bindings/reset/ti-syscon.h> — из common/include (стандартные).

obj-m := syscon-reboot-mode.o
include $(B15)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: syscon-reboot-mode.ko в stock-vramdisk и stock-dlkm (sha256 идентичны,
# 15688 Б, 95f2e14acdd5636dc174c96df1a66774a7ffbf8cb51a37c7815dffce2bc80e33),
# разделы vendor_dlkm+vendor_ramdisk (один .ko в оба; проверяется по
# stock-vramdisk). depends reboot-mode, импортов 8 (devm_reboot_mode_register из
# reboot-mode, regmap_update_bits_base, syscon_node_to_regmap,
# of_property_read_variable_u32_array, devm_kmalloc, _dev_err,
# __platform_driver_register, platform_driver_unregister), экспортов 0,
# modinfo name=syscon_reboot_mode, description "SYSCON reboot mode driver",
# license GPL v2, author Andy Yan <andy.yan@rock-chips.com (в стоке без
# закрывающей '>' — как в исходнике), aliases of:N*T*Csyscon-reboot-mode,
# of:N*T*Csyscon-reboot-modeC*.
# Источник: Xiaomi_Kernel_OpenSource/drivers/power/reset/syscon-reboot-mode.c.
# 1 объект syscon-reboot-mode.o. CONFIG-веток нет (-DCONFIG_SYSCON_REBOOT_MODE=1
# из mgk_defs в исходнике не проверяется). devm_reboot_mode_register есть в
# stock.symvers.all с провайдером reboot-mode → depends совпадает со стоком
# (patch_depends_to_stock.py страховка на порядок).

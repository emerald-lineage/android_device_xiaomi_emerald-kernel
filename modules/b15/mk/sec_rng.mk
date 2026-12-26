obj-m := sec-rng.o
include $(B15)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/sec-rng.ko (vendor_ramdisk, 18744 Б, c1f5603838ed1a3f
# c8d9d9c364cf811bda865e76f8348f12bfeaba6c5895fa14), depends —, импортов 18
# (arm_smccc_{smc,hvc}, devm_hwrng_register, proc_create,
# simple_read_from_buffer, scnprintf, of_property_read_string,
# of_property_read_variable_u16_array, devm_kmalloc, ...), экспортов 0
# (глобальная sec_rng_dbg_read без EXPORT_SYMBOL), modinfo name=sec_rng,
# description "Security Random Number Generator Driver", author Jackson Chang
# <jackson-kt.chang@mediatek.com>, license GPL, alias of:N*T*Carm,sec-rng.
# Источник: MTK_kernel_device_modules/drivers/char/hw_random/sec-rng.c (174
# строки); BUILD.bazel define_mgk_ddk_ko sec-rng: srcs [sec-rng.c], includes
# ["."]. 1 объект sec-rng.o. CONFIG-ветка только IS_ENABLED(CONFIG_ARM64)
# (out/.config: CONFIG_ARM64=y); CONFIG_PROC_FS=y (out/.config);
# CONFIG_HW_RANDOM_SECURE=1 (mgk_defs) в исходнике не проверяется.

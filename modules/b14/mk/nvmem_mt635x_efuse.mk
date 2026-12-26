obj-m := nvmem-mt635x-efuse.o
nvmem-mt635x-efuse-y := mt635x-efuse.o
include $(B14)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/nvmem-mt635x-efuse.ko (vendor_ramdisk, 26552 Б,
# sha256 97f61c65…), depends —, импорты 31, экспортов 0, modinfo
# name=nvmem_mt635x_efuse (файл с дефисами, имя модуля через '_'), author
# Jeter Chen, description "MediaTek PMIC eFuse Driver for MT6359 PMIC",
# license GPL v2.
# Источник: MTK_kernel_device_modules/drivers/nvmem/mt635x-efuse.c (16051 Б);
# BUILD.bazel define_mgk_ddk_ko nvmem-mt635x-efuse: srcs ["mt635x-efuse.c"]
# → 1 объект mt635x-efuse.o, имя модуля/файла .ko — nvmem-mt635x-efuse
# (Kbuild заменит '-' на '_' в KBUILD_MODNAME); поэтому составной модуль
# nvmem-mt635x-efuse-y := mt635x-efuse.o (исходник не переименовывается).
# CONFIG-веток в .c нет; EFUSE_ECID_SYSFS=1 захардкожен (в стоке есть
# dev_attr_efuse_pmic_ecid и efuse_pmic_ecid_show → ветка sysfs активна).
# Заголовок <linux/mfd/mt6397/core.h> — из $(DMP)/include (в INCS). Ветки
# of_match mt6357/mt6358/mt6359p/mt6363/mt6368/mt6373/mt6377/mt6661-*
# соответствуют строке device_create_file/of_property_read_* в стоке.
# Kconfig: MT635X_EFUSE depends on DEVICE_MODULES_MFD_MT6397 (mgk_defs =1),
# но исходник этот макрос не проверяет.


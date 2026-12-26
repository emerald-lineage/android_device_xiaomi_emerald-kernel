obj-m := nvmem_mtk-devinfo.o
nvmem_mtk-devinfo-y := mtk-devinfo.o
include $(B14)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/nvmem_mtk-devinfo.ko (vendor_ramdisk, 16280 Б,
# sha256 5d94e7c2…), depends —, импорты 9, экспортов 0, modinfo
# name=nvmem_mtk_devinfo, author Mac Lu, description "Mediatek device
# information driver", license GPL v2, alias of:N*T*Cmediatek,devinfo.
# Источник: MTK_kernel_device_modules/drivers/nvmem/mtk-devinfo.c (3662 Б);
# BUILD.bazel define_mgk_ddk_ko nvmem_mtk-devinfo: srcs ["mtk-devinfo.c"]
# → 1 объект mtk-devinfo.o; имя файла .ko с '_' и '-' (nvmem_mtk-devinfo.ko),
# modinfo name nvmem_mtk_devinfo → составной модуль
# nvmem_mtk-devinfo-y := mtk-devinfo.o (исходник не переименовывается). Строка пути в стоке —
# ../kernel_device_modules-6.12/drivers/nvmem/mtk-devinfo.c (подтверждает
# MTK-вариант). CONFIG-веток нет, кроме #ifdef MODULE → module_init
# (в стоке init_module/cleanup_module). Локальных заголовков нет.


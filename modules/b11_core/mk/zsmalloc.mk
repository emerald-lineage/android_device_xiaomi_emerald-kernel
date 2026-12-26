obj-m := zsmalloc.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(srctree)/mm
# Сток: stock-vramdisk/zsmalloc.ko, путь ../kernel_device_modules-6.12/mm/zsmalloc.c
# (MTK_kernel_device_modules/mm/zsmalloc.c; байт-в-байт совпадает с
# Xiaomi_Kernel_OpenSource/mm/zsmalloc.c и common/mm/zsmalloc.c).
# CONFIG_ZSMALLOC=1 — в mgk_defs; CHAIN_SIZE=8, COMPACTION=1 — из out/.config;
# CONFIG_ZSMALLOC_STAT и CONFIG_ZPOOL не заданы (в стоке нет zpool/stat-веток).

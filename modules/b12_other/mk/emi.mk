obj-m := emi.o
emi-y := emi-cen.o emi-isu.o emi-dbg.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
ccflags-y += -DCONFIG_MTK_EMI_LEGACY=1
# Сток: stock-vramdisk/emi.ko (vendor_ramdisk, 52040 Б, sha256 e4daf149…),
# путь ../kernel_device_modules-6.12/drivers/memory/mediatek/emi_legacy/
# emi_legacy_v2/emi-isu.c, depends emi-mpu (импорт emimpu_ap_region_init).
# 3 объекта (BUILD.bazel emi, CONFIG_MTK_EMI_LEGACY=True):
# emi_legacy_v2/{emi-cen.c,emi-isu.c,emi-dbg.c}; includes = ["."].
# Прототипы/структуры emi.h под IS_ENABLED(CONFIG_MTK_EMI_LEGACY) — локально
# -DCONFIG_MTK_EMI_LEGACY=1. TRACE_MMIO_ACCESS=y из out/.config даёт импорты
# log_*_mmio. Экспорты стока: mtk_emicen_{get_ch_cnt,get_rk_cnt,get_rk_size,
# addr2dram}, mtk_emidbg_dump (5), совпадают с источником.
# Зависимость emi-mpu: emi-cen.c вызывает emimpu_ap_region_init() (EXPORT_SYMBOL
# в mtk-emi-mpu.c); emi-mpu.ko присутствует в stock-vramdisk/stock.symvers.all.

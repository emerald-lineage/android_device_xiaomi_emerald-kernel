obj-m := mediatek-cpufreq-hw.o
mediatek-cpufreq-hw-y := mediatek-cpufreq-hw_main.o mediatek-cpufreq-hw_fdvfs.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/mediatek-cpufreq-hw.ko (vendor_ramdisk), путь
# ../kernel_device_modules-6.12/drivers/cpufreq/mediatek-cpufreq-hw_main.c,
# modinfo name=mediatek_cpufreq_hw, depends —.
# 2 объекта (BUILD.bazel mediatek-cpufreq-hw: mediatek-cpufreq-hw_main.c,
# mediatek-cpufreq-hw_fdvfs.c, mediatek-cpufreq-hw_fdvfs.h); заголовок локальный -I$(src).
# CONFIG_TRACE_MMIO_ACCESS=y из out/.config (в стоке импорты log_*_mmio);
# CONFIG_MTK_IRQ_MONITOR_DEBUG не задан (в стоке нет duration-ветки).
# CONFIG_DEVICE_MODULES_ARM_MEDIATEK_CPUFREQ_HW в mgk_defs/out/.config не задан
# (в коде Kconfig-веток нет). CONFIG_MEDIATEK_CPUFREQ_DEBUG_LITE=1 — в mgk_defs.
# Экспорты стока: stop_dvfs_log, is_fdvfs_support, cpufreq_fdvfs_cci_switch (3).

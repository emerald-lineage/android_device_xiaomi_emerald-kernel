obj-m := arm_dsu_pmu.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: arm_dsu_pmu.ko в stock-vramdisk и stock-dlkm (sha256 идентичны),
# разделы vendor_dlkm+vendor_ramdisk. CONFIG_ARM_DSU_PMU=1 — в mgk_defs,
# CONFIG_PERF_EVENTS=1 — из out/.config; CONFIG_ACPI не задан (arm64, в стоке
# нет acpi-* импортов). Исходник совпадает с common/drivers/perf/arm_dsu_pmu.c.

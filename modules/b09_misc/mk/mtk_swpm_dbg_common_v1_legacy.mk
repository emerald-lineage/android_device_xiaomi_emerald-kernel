obj-m := mtk-swpm-dbg-common-v1-legacy.o
mtk-swpm-dbg-common-v1-legacy-y := modules/debug/v1/swpm_dbg_fs_common.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/modules/debug/v1 -I$(src)/inc -I$(src)/mtk_swpm_fs \
  -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat
# Сток зависит от mtk-swpm-perf-arm-pmu-legacy (импорты swpm_arm_pmu_*/swpm_arm_dsu_pmu_*):
# в swpm_dbg_fs_common.c они под IS_ENABLED(CONFIG_MTK_SWPM_PERF_ARMV8_PMU_LEGACY_V2).
# В mgk_defs.mk волны есть только CONFIG_MTK_SWPM_PERF_ARMV8_PMU=1 — включаем локально.
ccflags-y += -DCONFIG_MTK_SWPM_PERF_ARMV8_PMU_LEGACY_V2=1

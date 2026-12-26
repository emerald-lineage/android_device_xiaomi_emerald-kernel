obj-m := mtk-lpm-dbg-common-v1-legacy.o
mtk-lpm-dbg-common-v1-legacy-y := \
  modules/debug/cpc_v3/mtk_cpuidle_cpc.o modules/debug/cpc_v3/mtk_dbg_cpuidle_cpc.o \
  modules/debug/v1/lpm_dbg_cpuidle_control.o modules/debug/v1/lpm_dbg_cpuidle_fs.o \
  modules/debug/v1/lpm_dbg_cpuidle_profile.o modules/debug/v1/lpm_dbg_cpuidle_state.o \
  modules/debug/v1/lpm_dbg_cpuidle_status.o modules/debug/v1/lpm_dbg_fs_common.o \
  modules/debug/v1/lpm_dbg_logger.o modules/debug/v1/lpm_dbg_pm.o \
  modules/debug/v1/lpm_dbg_rc_fs.o modules/debug/v1/lpm_dbg_timer.o \
  modules/debug/v1/lpm_dbg_trace.o modules/debug/v1/lpm_pwr_gs.o \
  modules/debug/v1/mtk_cpupm_dbg.o \
  modules/debug/v1/gs/lpm_pwr_gs_common.o modules/debug/v1/gs/lpm_pwr_gs_dump_clk.o \
  modules/debug/v1/gs/lpm_pwr_gs_dump_pmic.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/inc -I$(src)/inc/lpm_trace_event -I$(src)/platform \
  -I$(src)/mtk_lpm_fs -I$(src)/modules/include \
  -I$(src)/modules/debug -I$(src)/modules/debug/v1 -I$(src)/modules/debug/cpc_v3 \
  -I$(DMP)/drivers/misc/mediatek/include
# Сток 305 собран с CONFIG_MTK_LPM_GS_DUMP_SUPPORT: в lpm_dbg_fs_common.c
# (spm_power_gs_dump) это ветка с lpm_callee_get(LPM_CALLEE_PWR_GS, ...) ->
# импорт lpm_callee_get_impl из mtk-lpm-legacy; в tanzanite defconfig флаг =n,
# в mgk_defs.mk волны его нет — задаём для этого модуля.
ccflags-y += -DCONFIG_MTK_LPM_GS_DUMP_SUPPORT=1

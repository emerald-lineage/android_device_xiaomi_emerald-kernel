obj-m := mtk-lpm-legacy.o
mtk-lpm-legacy-y := lpm_call.o lpm_module.o lpm_registry.o \
  lpm_trace_event/lpm_trace_event.o \
  platform/lpm_platform.o platform/lpm_irqremain.o platform/lpm_resource_ctrl.o \
  platform/lpm_rc.o platform/lpm_trace.o \
  mtk_lpm_fs/mtk_cpuidle_sysfs.o mtk_lpm_fs/mtk_lp_sysfs.o mtk_lpm_fs/mtk_suspend_sysfs.o \
  mtk_lpm_fs/mtk_spm_sysfs.o mtk_lpm_fs/mtk_lpm_sysfs.o mtk_lpm_fs/mtk_lp_sysfs_procfs.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/inc -I$(src)/platform -I$(src)/inc/lpm_trace_event \
  -I$(src)/lpm_trace_event -I$(src)/mtk_lpm_fs -I$(src)/modules -I$(src)/modules/include

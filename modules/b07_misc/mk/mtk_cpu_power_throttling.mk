obj-m := mtk_cpu_power_throttling.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/power_throttling -I$(DMP)/drivers/misc/mediatek/sched/core_ctl
# Stock 305 was built as a module (=m): mtk_cpu_power_throttling.c defines CREATE_TRACE_POINTS
# under `#if !IS_BUILTIN(CONFIG_MTK_CPU_POWER_THROTTLING)`. mgk_defs.mk of the wave defines it
# as 1, which IS_BUILTIN treats as =y and would drop the tracepoints (and the bpf/trace imports).
ccflags-y += -UCONFIG_MTK_CPU_POWER_THROTTLING

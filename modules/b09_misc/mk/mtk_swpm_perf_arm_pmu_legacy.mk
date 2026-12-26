obj-m := mtk-swpm-perf-arm-pmu-legacy.o
mtk-swpm-perf-arm-pmu-legacy-y := swpm_perf_arm_pmu.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/inc

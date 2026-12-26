obj-m := mtk-lpm-plat-v1-legacy.o
mtk-lpm-plat-v1-legacy-y := \
  modules/platform/v1/lpm_plat.o modules/platform/v1/lpm_plat_apmcu.o \
  modules/platform/v1/suspend_v1/lpm_plat_suspend.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/inc -I$(src)/inc/lpm_trace_event -I$(src)/platform \
  -I$(src)/mtk_lpm_fs -I$(src)/modules/include \
  -I$(src)/modules/platform/v1 -I$(src)/modules/platform/v1/suspend_v1 \
  -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/mcupm/include
# local_defines из BUILD.bazel platform/v1: без него lpm_early_initcall/lpm_late_initcall
# не вызываются из module_init (lpm_plat_init)
ccflags-y += -DMTK_LPM_MODE_MODULE

obj-m := vip_engine.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -UCONFIG_MTK_SCHED_FAST_LOAD_TRACKING
ccflags-y += -DCONFIG_MAX_NR_CPUS=8
ccflags-y += -I$(src) -I$(srctree) \
  -I$(DMP)/drivers/misc/mediatek/sched \
  -I$(DMP)/drivers/misc/mediatek/sched/eas \
  -I$(DMP)/drivers/misc/mediatek/sched/core_ctl
# Сток: stock-dlkm/vip_engine.ko (vendor_dlkm), путь
# ../kernel_device_modules-6.12/drivers/misc/mediatek/task_turbo/vip_engine.c,
# depends scheduler,cpufreq_sugov_ext,mtk_core_ctl,task_turbo,mtk_fpsgo_v8,mtk_sbe.
# 1 объект vip_engine.c (BUILD.bazel task_turbo: srcs vip_engine.c, vip_engine.h,
# trace_vip_engine.h; includes ["."], copts -I$(srctree)). Соседние task_turbo_common.c/
# task_turbo_ext.c — отдельный модуль task_turbo.ko, в снимок не входят.
# CONFIG_MTK_TASK_TURBO=1, CONFIG_MTK_VIP_ENGINE=1, CONFIG_MTK_SCHED_VIP_TASK=1,
# CONFIG_MTK_CORE_CTL=1, CONFIG_MTK_FPSGO_V8=1, CONFIG_MTK_SBE=1,
# CONFIG_MTK_SCHED_FAST_LOAD_TRACKING=1 — в mgk_defs.
# Локально -DCONFIG_MAX_NR_CPUS=8 (как в modules/b03/mk/cpuqos_v3.mk): MAX_NR_CPUS
# в sched/common.h и eas/eas_plus.h ссылается на CONFIG_MAX_NR_CPUS, которого нет
# в mgk_defs (первая сборка упала на undeclared identifier).
# Локально -UCONFIG_MTK_SCHED_FAST_LOAD_TRACKING (после $(DEFS)): в mgk_defs.mk он =1,
# но в стоке выключен (нет flt_get_mode/flt_set_mode среди импортов, 111/111; modpost
# не находил их).
# Заголовки common.h, eas/eas_plus.h, eas/vip.h, core_ctl/core_ctl.h берутся из
# $(DMP)/drivers/misc/mediatek/sched (пути уже в common.mk, продублированы явно);
# <drivers/android/binder_internal.h> — через -I$(srctree).

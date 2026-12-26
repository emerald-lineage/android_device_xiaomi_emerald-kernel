obj-m := mtk_perf_common.o
mtk_perf_common-y := perf_common.o perf_tracker.o perf_freq_tracker.o perf_xmu.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/qos \
  -I$(DMP)/drivers/misc/mediatek/sched \
  -I$(DMP)/drivers/thermal/mediatek \
  -I$(DMP)/drivers/misc/mediatek/cpufreq_v2/inc \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat \
  -I$(DMP)/drivers/ufs
# Сток 305 собран без CONFIG_MTK_GEARLESS_SUPPORT: в его импортах нет is_wl_support и
# get_dsu_freq_state (ветка perf_tracker.c:320 под SUGOV_EXT && GEARLESS; is_wl_support
# вообще не экспортируется ни одним стоковым модулем -> modpost undefined). В mgk_defs.mk
# волны макрос =1 (строка 578) — снимаем локально для этого модуля.
ccflags-y += -UCONFIG_MTK_GEARLESS_SUPPORT

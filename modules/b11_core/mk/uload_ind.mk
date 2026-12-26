obj-m := uload_ind.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-dlkm/uload_ind.ko (vendor_dlkm), путь
# ../kernel_device_modules-6.12/drivers/misc/mediatek/performance/uload_ind/uload_ind.c,
# depends load_track. 1 объект uload_ind.c.
# CONFIG_MTK_LOAD_TRACKER=1 — в mgk_defs; CONFIG_CPU_FREQ=y — из out/.config;
# CONFIG_MTK_LOAD_TRACKER_DEBUG не задан. Заголовки mtk_perfmgr_internal.h,
# load_track.h, uload_ind.h, trace_uload_ind.h — из
# $(DMP)/drivers/misc/mediatek/performance/include (уже в common.mk).

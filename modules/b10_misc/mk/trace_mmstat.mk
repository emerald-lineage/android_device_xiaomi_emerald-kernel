obj-m := trace_mmstat.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# BUILD донора: 1 объект trace_mmstat.c, include mmstat, ko_deps mtk_gpu_hal.
# CONFIG_MMSTAT_TRACER=1 (161), CONFIG_MTK_GPU_SUPPORT=1 (290), CONFIG_ZSMALLOC=1 (716)
# уже в mgk_defs; CONFIG_MTK_ION не задан (в стоке строка "dmabuf_pool", не "ion").
# depends mtk_gpu_hal (mtk_get_gpu_memory_pool/usage), экспортов нет.

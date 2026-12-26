obj-m := mtk_heap_debug.o
include $(B13)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/misc/mediatek/monitor_hang
# Сток: stock-dlkm/lib/modules/mtk_heap_debug.ko (vendor_dlkm, 120576 Б,
# sha256 0e6226e7…), depends system_heap,mtk_sec_heap,mrdump,monitor_hang,
# import_ns DMA_BUF/MINIDUMP, 0 экспортов.
# Источник: drivers/dma-buf/heaps/mtk_heap_debug.c (BUILD.bazel
# define_mgk_ddk_ko mtk_heap_debug: srcs mtk_heap_debug.c, hdrs
# mtk-deferred-free-helper.h/mtk_heap.h/mtk_heap_priv.h/mtk_page_pool.h,
# copts -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include/).
# Локальные заголовки (mtk_heap_debug.c включает их по "..."):
# mtk-deferred-free-helper.h, mtk_page_pool.h, mtk_heap_priv.h, mtk_heap.h —
# копируются в модульный dir, -I$(src). <hang_detect.h> — из
# drivers/misc/mediatek/monitor_hang, <mt-plat/mrdump.h> — из
# $(DMP)/drivers/misc/mediatek/include/mt-plat (в INCS).
# Ветки: CONFIG_PROC_FS=y (out/.config), CONFIG_ARM64=y (out/.config),
# CONFIG_MTK_HANG_DETECT=1, CONFIG_MTK_HANG_DETECT_DB=1, CONFIG_MTK_AEE_IPANIC=1,
# CONFIG_MTK_TRUSTED_MEMORY_SUBSYSTEM=1 — все в mgk_defs.mk (из-за них сток
# импортирует hang_dump_proc, register/unregister_hang_callback,
# mrdump_mini_add_extra_file, is_mtk_sec_heap_dmabuf).
# Импорты is_system_heap_dmabuf/is_mtk_mm_heap_dmabuf/dmabuf_rbtree_dump_by_domain/
# mtk_dmabuf_page_pool_size/heap_monitor_* — провайдер system_heap (stock.symvers).

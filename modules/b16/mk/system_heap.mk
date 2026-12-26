obj-m := system_heap.o
system_heap-y := mtk-deferred-free-helper.o mtk_cache_pool.o mtk_dmabuf_monitor.o mtk_page_pool.o mtk_system_heap.o
include $(B16)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/system_heap.ko (vendor_ramdisk, 158736 Б, sha256
# 65b23984b68fbd25f7c22a68ca019df01684f5c50f96650bb836131a3f1ca7fc),
# depends —, импортов 109 (__versions), экспортов 35 (EXPORT_SYMBOL/GPL:
# dma_heap_normal_total, dmabuf_rbtree_dump_by_domain, dma_buf_file_fops,
# mtk_dma_heap_config_parse, mtk_refill_heap_names, mtk_dma_buf_set_name,
# is_mtk_mm_heap_dmabuf, is_system_heap_dmabuf, is_uncached_dmabuf,
# is_coherent_heap_dmabuf, hang_dump_proc, mtk_dmaheap_{register,
# unregister}_slc_callback, dma_buf_{set,get}_gid, dma_buf_attach_ssid,
# dma_heap_pool_prefill, heap_monitor_{init,exit,proc_write,proc_open},
# dmabuf_log_{refill,recycle}, mtk_register_refill_order_callback,
# dmabuf_trace_{level,mark_write}, mtk_dmabuf_page_pool_{add,fetch,alloc,
# free,total,size,create,destroy,get_size}), modinfo name=system_heap,
# license GPL, import_ns DMA_BUF, строки путей
# ../kernel_device_modules-6.12/drivers/dma-buf/heaps/{mtk_dmabuf_monitor.c,
# mtk_page_pool.c,mtk_system_heap.c} (в стоке нет Xiaomi-варианта system_heap.c
# и mtk_cache_pool/helper: выбран MTK-вариант, status.tsv указывает
# Xiaomi_Kernel_OpenSource/drivers/dma-buf/heaps/system_heap.c — расхождение,
# не правился).
# Источник (MTK_kernel_device_modules/drivers/dma-buf/heaps):
# BUILD.bazel define_mgk_ddk_ko system_heap: srcs
# [mtk-deferred-free-helper.c, mtk_cache_pool.c, mtk_dmabuf_monitor.c,
# mtk_page_pool.c, mtk_system_heap.c], hdrs [mtk-deferred-free-helper.h,
# mtk_dmabuf_events.h, mtk_heap.h, mtk_heap_priv.h, mtk_page_pool.h],
# includes ["."], header_deps smmu_public_headers (mtk-smmu-v3.h).
# 5 объектов: mtk-deferred-free-helper.o mtk_cache_pool.o mtk_dmabuf_monitor.o
# mtk_page_pool.o mtk_system_heap.o. Экспорт dma_heap_pool_prefill из
# mtk_cache_pool.c и модуль-локальные mtk_deferred_freelist_init/
# mtk_cache_pool_init/mtk_dmabuf_page_pool_init_shrinker требуют все 5
# объектов (сток содержит все 35 экспортов и все 3 строки путей).
# Заголовки <linux/dma-map-ops.h>, <linux/dma-resv.h>, <linux/io-pgtable.h> —
# common/include; <dt-bindings/memory/mtk-memory-port.h>,
# <soc/mediatek/smi.h> — $(DMP)/include (common.mk INCS); mtk-smmu-v3.h и
# arm-smmu-v3.h — $(DMP)/drivers/iommu/arm/arm-smmu-v3 (common.mk B10).
# Конфиги: CONFIG_DEVICE_MODULES_DMABUF_HEAPS_{SYSTEM,DEFERRED_FREE,PAGE_POOL}=1,
# CONFIG_DEVICE_MODULES_ARM_SMMU_V3=1, CONFIG_MTK_TRUSTED_MEMORY_SUBSYSTEM=1 —
# mgk_defs; CONFIG_ARM64_16K_PAGES, CONFIG_MTK_IOMMU_DEBUG, CONFIG_NEED_SG_DMA_FLAGS
# из out/.config (16K не задан, ветка orders[0]=9; MTK_IOMMU_DEBUG не задан).

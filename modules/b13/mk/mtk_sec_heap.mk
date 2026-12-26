obj-m := mtk_sec_heap.o
mtk_sec_heap-y := mtk_sec_heap_main.o mtk_tmem_interop.o
include $(B13)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/misc/mediatek/trusted_mem
ccflags-y += -DCONFIG_MTK_PROT_MEM_SSHEAP_V2=1
# Сток: stock-dlkm/lib/modules/mtk_sec_heap.ko (vendor_dlkm, 85136 Б,
# sha256 331a2336…), depends tmem_ffa,iommu_gz,system_heap, softdep
# "pre: apusys", import_ns DMA_BUF, импорты 69, экспорты 5
# (dmabuf_to_sec_id, dmabuf_to_secure_handle, dmabuf_to_tmem_type,
# is_mtk_sec_heap_dmabuf, is_support_secure_handle — EXPORT_SYMBOL_GPL),
# две записи MODULE_LICENSE "GPL v2" (main + tmem_interop).
# Источник: MTK_kernel_device_modules/drivers/dma-buf/heaps/
# {mtk_sec_heap_main.c,mtk_tmem_interop.c,mtk_sec_heap.h,
#  mtk_sec_heap_priv.h,mtk_tmem_interop.h,mtk_heap.h,mtk_heap_priv.h,
#  mtk_page_pool.h}; строки путей в стоке — mtk_sec_heap_main.c,
# mtk_tmem_interop.c, mtk_heap_priv.h. BUILD.bazel define_mgk_ddk_ko
# mtk_sec_heap: srcs + includes["."], copts -I$(DMP)/drivers/misc/mediatek/
# include/, ko_deps iommu_gz, trusted_mem(tmem_ffa), system_heap →
# mtk_sec_heap-y := mtk_sec_heap_main.o mtk_tmem_interop.o.
# -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3: в стоке есть импорт
# is_disable_map_sec (ветка !SMMU_V3, mtk_sec_heap_main.c:527) и экспорты
# dmabuf_to_sec_id/dmabuf_to_tmem_type (ветка !SMMU_V3, :999); при
# SMMU_V3=1 из mgk_defs они бы выпали, а inline smmu_v3_enabled() дал бы
# лишний импорт of_find_compatible_node.
# -I$(DMP)/drivers/misc/mediatek/trusted_mem: для <public/trusted_mem_api.h>
# (из mtk_sec_heap_priv.h/mtk_tmem_interop.h/iommu_pseudo.h);
# mtk_iommu.h — $(DMP)/drivers/iommu, mtk-smmu-v3.h — arm-smmu-v3,
# iommu_pseudo.h — misc/mediatek/iommu, pkvm_mgmt.h — $(DMP)/include,
# asm/kvm_pkvm_module.h — common/arch/arm64/include (всё в INCS common.mk).
# CONFIG_MTK_PKVM_SMMU=1 и CONFIG_MTK_PKVM_TMEM=1 из mgk_defs — нужны для
# pkvm_mgmt_get_hcall/pkvm_el2_mod_call (ENABLE_PKVM_PMM=1 hardcoded в
# mtk_tmem_interop.h); CONFIG_MTK_TRUSTED_MEMORY_SUBSYSTEM=1 (mgk_defs).
# CONFIG_MTK_PROT_MEM_SSHEAP_V2=1 — default y в Kconfig trusted_mem, но не
# в mgk_defs: без него в struct ssheap_buf_info нет pmm_msg_list/pmm_page,
# которые mtk_tmem_interop.c использует безусловно (pmm_common_buffer_v2,
# pmm_alloc_msg_v2 и т.д.).

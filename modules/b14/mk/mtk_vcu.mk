obj-m := mtk-vcu.o
mtk-vcu-y := mtk_vcu.o mtk_vcodec_mem.o
include $(B14)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
# В mgk_defs CONFIG_DEVICE_MODULES_ARM_SMMU_V3=1, но в стоке он выключен:
# в стоке есть импорты cmdq_sec_pkt_write_reg и is_disable_map_sec — они только
# в ветке !ARM_SMMU_V3 (mtk_vcu.c:1071-1073, под CMDQ_SEC_SUPPORT). Снимаем
# локально (как mtk_jpeg/mtk_sec_heap в b13).
ccflags-y += -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/misc/mediatek/vcp/rv_v2 \
  -I$(DMP)/drivers/misc/mediatek/trusted_mem \
  -I$(DMP)/include/linux/soc/mediatek \
  -I$(DMP)/drivers/misc/mediatek/cmdq/mailbox \
  -I$(DMP)/drivers/misc/mediatek/iommu \
  -I$(DMP)/drivers/dma-buf/heaps \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat \
  -I$(DMP)/include \
  -I$(DMP)/include/soc/mediatek
# Сток: stock-dlkm/lib/modules/mtk-vcu.ko (vendor_dlkm, 166808 Б,
# sha256 12d8dbb5…), import_ns DMA_BUF, depends aee_aed,mtk-vcodec-common,
# mtk-cmdq-drv-ext,cmdq-sec-drv,iommu_gz,mtk_sec_heap; импорты 125
# (aee_aed 2: aee_kernel_warning_api_func+aee_is_printk_too_much,
# cmdq-sec-drv 7: cmdq_sec_*, iommu_gz 1: is_disable_map_sec,
# mtk-cmdq-drv-ext 19, mtk-vcodec-common 2: mtk_vcodec_vcp+vcu_func,
# mtk_sec_heap 1: dmabuf_to_secure_handle, vmlinux 93); экспорты 14 (vcu_*,
# совпадают с EXPORT_SYMBOL в mtk_vcu.c); aliases of:mediatek,*; description
# "Mediatek Video Communication And Controller Unit driver", license GPL v2.
# Источник: MTK_kernel_device_modules/drivers/media/platform/mtk-vcu/
# {mtk_vcu.c,mtk_vcodec_mem.c,mtk_vcu.h,mtk_vcodec_mem.h}; BUILD.bazel
# define_mgk_ddk_ko mtk-vcu: conditional_srcs CONFIG_VIDEO_MEDIATEK_VCU →
# эти 2 .c + .h → 2 объекта mtk-vcu-y; имя mtk-vcu.ko, modinfo name=mtk_vcu.
# CMDQ_SEC_SUPPORT определяется в mtk_vcu.h:17 при
# CONFIG_MTK_IOMMU_MISC_SECURE=1 (есть в mgk_defs) → cmdq-sec.h и 7 импортов
# cmdq-sec-drv (как в стоке). CONFIG_MTK_AEE_FEATURE=1 (mgk_defs) → vcu_aee_print
# зовёт aee_kernel_warning_api (+aee_is_printk_too_much) — как в стоке.
# CONFIG_DEVICE_MODULES_MTK_IOMMU=1 (mgk_defs) → iommu_get_domain_for_dev/
# iommu_iova_to_phys. CONFIG_MTK_TINYSYS_VCP_SUPPORT не задан (в стоке нет
# vcp-импортов; VCP_V2_SUPPORT=1 из mgk_defs на заголовки не влияет);
# CONFIG_MTK_ENG_BUILD не задан (таймаут 5000 как в стоке).
# Include: "vcp_status.h" (rv_v2; rv-копия идентична, common.mk даёт rv),
# "iommu_pseudo.h" (iommu) → <public/trusted_mem_api.h> (trusted_mem
# добавлен: в common.mk только trusted_mem/public), "mtk_heap.h"
# (dma-buf/heaps), "mtk-cmdq-ext.h" (include/linux/soc/mediatek),
# "cmdq-sec.h" (cmdq/mailbox), <linux/mtk_vcu_controls.h> ($(DMP)/include),
# <linux/soc/mediatek/mtk-cmdq-ext.h> ($(DMP)/include). Все импорты есть в
# stock.symvers.all; порядок depends поправит patch_depends_to_stock.

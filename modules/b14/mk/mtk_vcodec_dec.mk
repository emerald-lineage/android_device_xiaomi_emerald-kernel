obj-m := mtk-vcodec-dec.o
mtk-vcodec-dec-y := mtk_vcodec_dec_drv.o mtk_vcodec_dec.o \
  mtk_vcodec_dec_pm.o mtk_vcodec_dec_slc.o vdec_drv_if.o \
  vdec/vdec_common_if.o vdec/vdec_vcu_if.o \
  vdvfs_vqos/mtk_vcodec_dec_pm_plat.o vdvfs_vqos/vcodec_dvfs.o
include $(B14)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
# В mgk_defs CONFIG_DEVICE_MODULES_ARM_SMMU_V3=1, но в стоке он выключен:
# с ним smmu_v3_enabled()/mtk_smmu_get_shared_device() зовут
# of_find_compatible_node/of_parse_phandle, которых в импортах стока нет,
# а is_disable_map_sec (ветка !ARM_SMMU_V3 в mtk_vcodec_dec.c, под
# CONFIG_MTK_IOMMU_MISC_SECURE) наоборот есть. Снимаем локально (как mtk_vcu).
ccflags-y += -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/media/platform/mtk-vcu \
  -I$(DMP)/drivers/dma-buf/heaps \
  -I$(DMP)/drivers/misc/mediatek/slbc \
  -I$(DMP)/drivers/misc/mediatek/smi \
  -I$(DMP)/drivers/misc/mediatek/iommu \
  -I$(DMP)/drivers/misc/mediatek/trusted_mem \
  -I$(DMP)/drivers/misc/mediatek/geniezone/public \
  -I$(DMP)/drivers/iommu/arm/arm-smmu-v3 \
  -I$(DMP)/drivers/misc/mediatek/mtk-interconnect \
  -I$(DMP)/drivers/thermal/mediatek \
  -I$(DMP)/drivers/misc/mediatek/vcp/rv_v2 \
  -I$(DMP)/drivers/misc/mediatek/vcp/include \
  -I$(DMP)/drivers/misc/mediatek/sched \
  -I$(DMP)/include/linux/soc/mediatek \
  -I$(DMP)/include/soc/mediatek \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat
# Сток: stock-dlkm/lib/modules/mtk-vcodec-dec.ko (vendor_dlkm, 500816 Б,
# sha256 d13e30c6…), modinfo name=mtk_vcodec_dec, import_ns DMA_BUF,
# depends mtk-vcodec-common,iommu_gz,system_heap,mtk_sec_heap,mtk-smi-dbg,
# iommu_debug,mtk_slbc,thermal_interface,mtk-icc-core; импортов 241, экспортов
# 0; parm mtk_vdec_* / mtk_vcodec_* / mtk_v4l2_dbg_level; aliases
# mediatek,vcodec-dec|<soc>-vcodec-dec,mediatek,vdec_gcon; строки путей стока
# ../kernel_device_modules-6.12/drivers/media/platform/mtk-vcodec/{mtk_vcodec_dec.c,
# mtk_vcodec_dec_drv.c,mtk_vcodec_dec_pm.c,vdec_drv_if.c,vdvfs_vqos/
# mtk_vcodec_dec_pm_plat.c,vdvfs_vqos/vcodec_dvfs.c,vdec/vdec_common_if.c}.
# Источник (status.tsv указывает Xiaomi_Kernel_OpenSource/.../decoder — это
# upstream-вариант, сток собран из MTK_kernel_device_modules):
# MTK_kernel_device_modules/drivers/media/platform/mtk-vcodec/ +
# BUILD.bazel define_mgk_ddk_ko mtk-vcodec-dec, conditional_srcs:
# CONFIG_DEVICE_MODULES_VIDEO_MEDIATEK_VCODEC -> mtk_vcodec_dec_drv.c,
# mtk_vcodec_dec.c, mtk_vcodec_dec_pm.c, mtk_vcodec_dec_slc.c, vdec_drv_if.c,
# vdvfs_vqos/mtk_vcodec_dec_pm_plat.c, vdvfs_vqos/vcodec_dvfs.c, *.h;
# CONFIG_VIDEO_MEDIATEK_VCU -> vdec/vdec_common_if.c, vdec/vdec_vcu_if.c;
# CONFIG_MTK_TINYSYS_VCP_SUPPORT -> vdec/vdec_vcp_if.c (НЕ задан в mgk_defs/
# out/.config => не берём; в стоке нет vcp-импортов). 9 объектов.
# Ветки: CONFIG_VIDEO_MEDIATEK_VCU=1 (mgk_defs) -> vcu_func/VCU-путь;
# CONFIG_MTK_SLBC=1 -> MTK_SLBC_SUPPORT (slbc_*), CONFIG_MTK_VIDEOGO=1 ->
# mtk_vcodec_send_info_to_vgo, CONFIG_MTK_THERMAL_INTERFACE=1 ->
# mtk_thermal_hint_notify_register; CONFIG_MTK_IOMMU_MISC_DBG=1 ->
# mtk_iommu_register_fault_callback (iommu_debug); CONFIG_MTK_IOMMU_MISC_SECURE=1
# + -UARM_SMMU_V3 -> is_disable_map_sec (iommu_gz); CONFIG_MTK_AEE_FEATURE=1 не
# даёт aee-импортов (v4l2_aee_print в этих .c только в комментариях);
# CONFIG_MTK_VCODEC_DEBUG не задан (как в стоке); CONFIG_MTK_MMDVFS=1 без
# TINYSYS_VCP_SUPPORT -> mmdvfs_v3.h inline-заглушки (импортов mmdvfs нет).
# Заголовки: "mtk_vcu.h" (mtk-vcu), "mtk_heap.h" (heaps), "slbc_ops.h" (slbc),
# <soc/mediatek/smi.h>/<soc/mediatek/mmdvfs_v3.h> ($(DMP)/include), "mtk-smi-dbg.h"
# (smi), "iommu_pseudo.h"/"iommu_debug.h" (iommu; iommu_pseudo.h включает
# <public/trusted_mem_api.h> -> -I.../trusted_mem, geniezone/public как в
# b09 iommu_gz.mk), "mtk-smmu-v3.h" (arm-smmu-v3,
# при -UARM_SMMU_V3 без of_find_compatible_node), "mtk-interconnect.h",
# "thermal_interface.h", "vcp_status.h" (rv_v2). CONFIG_MTK_PSEUDO_M4U не задан
# (mach/mt_iommu.h и smi_port.h не включаются). Свой symvers не нужен: все
# импорты (включая mtk-vcodec-common/vcu) есть в stock.symvers.all.

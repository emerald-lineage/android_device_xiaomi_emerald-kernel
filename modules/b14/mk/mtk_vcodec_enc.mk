obj-m := mtk-vcodec-enc.o
mtk-vcodec-enc-y := mtk_vcodec_enc_drv.o mtk_vcodec_enc.o \
  mtk_vcodec_enc_pm.o venc_drv_if.o \
  venc/venc_common_if.o venc/venc_vcu_if.o \
  vdvfs_vqos/mtk_vcodec_enc_pm_plat.o vdvfs_vqos/vcodec_dvfs.o
include $(B14)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
# В mgk_defs CONFIG_DEVICE_MODULES_ARM_SMMU_V3=1, но в стоке он выключен:
# с ним smmu_v3_enabled()/mtk_smmu_get_shared_device() зовут
# of_find_compatible_node/of_parse_phandle, которых в импортах стока нет,
# а is_disable_map_sec (ветка !ARM_SMMU_V3 в mtk_vcodec_enc.c, под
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
# Сток: stock-dlkm/lib/modules/mtk-vcodec-enc.ko (vendor_dlkm, 477240 Б,
# sha256 60aa324f…), modinfo name=mtk_vcodec_enc, import_ns DMA_BUF,
# depends mtk-vcodec-common,iommu_gz,system_heap,mtk_sec_heap,mtk_slbc,
# mtk-smi,mtk-smi-dbg,iommu_debug,thermal_interface,mtk-icc-core; импортов 211,
# экспортов 0; parm venc_max_mon_frm/venc_smi_monitor_mode/mtk_venc_* /
# mtk_vcodec_* / mtk_v4l2_dbg_level; aliases mediatek,vcodec-enc|...
# Строки путей стока: ../kernel_device_modules-6.12/drivers/media/platform/
# mtk-vcodec/{mtk_vcodec_enc.c,mtk_vcodec_enc_drv.c,mtk_vcodec_enc_pm.c,
# venc_drv_if.c,vdvfs_vqos/mtk_vcodec_enc_pm_plat.c,vdvfs_vqos/vcodec_dvfs.c,
# venc/venc_common_if.c}.
# Источник (status.tsv указывает Xiaomi_Kernel_OpenSource/.../encoder — сток
# собран из MTK_kernel_device_modules): drivers/media/platform/mtk-vcodec/ +
# BUILD.bazel define_mgk_ddk_ko mtk-vcodec-enc, conditional_srcs:
# CONFIG_DEVICE_MODULES_VIDEO_MEDIATEK_VCODEC -> mtk_vcodec_enc_drv.c,
# mtk_vcodec_enc.c, mtk_vcodec_enc_pm.c, venc_drv_if.c,
# vdvfs_vqos/mtk_vcodec_enc_pm_plat.c, vdvfs_vqos/vcodec_dvfs.c, *.h;
# CONFIG_VIDEO_MEDIATEK_VCU -> venc/venc_common_if.c, venc/venc_vcu_if.c;
# CONFIG_MTK_TINYSYS_VCP_SUPPORT -> venc/venc_vcp_if.c (НЕ задан => не берём).
# 8 объектов. vdvfs_vqos/vcodec_dvfs.c — общий с dec, но каждый модуль
# собирается в своём каталоге mods/<m>/... независимо.
# Ветки: CONFIG_VIDEO_MEDIATEK_VCU=1, CONFIG_MTK_SLBC=1 (slbc_request/power_on/
# register_activate_ops), CONFIG_MTK_VIDEOGO=1 (mtk_vcodec_send_info_to_vgo),
# CONFIG_MTK_THERMAL_INTERFACE=1 (mtk_thermal_hint_notify_register),
# CONFIG_VIDEO_MEDIATEK_VCU=1 -> mtk_vcodec_set_task_priority (common),
# CONFIG_DEVICE_MODULES_MTK_SMI=1 -> smi_monitor_start/stop, smi_sysram_enable,
# mtk_smi_sysram_set, mtk-smi-dbg; CONFIG_MTK_IOMMU_MISC_DBG=1 ->
# mtk_iommu_register_fault_callback; CONFIG_MTK_IOMMU_MISC_SECURE=1 +
# -UARM_SMMU_V3 -> is_disable_map_sec; CONFIG_MTK_AEE_FEATURE=1 не даёт
# aee-импортов; CONFIG_MTK_PSEUDO_M4U не задан.
# Заголовки как у dec: "mtk_vcu.h", "mtk_heap.h", "slbc_ops.h",
# <soc/mediatek/smi.h>, <soc/mediatek/mmdvfs_v3.h>, "mtk-smi-dbg.h",
# "iommu_pseudo.h" (<public/trusted_mem_api.h> -> -I.../trusted_mem,
# geniezone/public как в b09 iommu_gz.mk), "iommu_debug.h", "mtk-smmu-v3.h", "mtk-interconnect.h",
# "thermal_interface.h", "vcp_status.h" (rv_v2). Свой symvers не нужен: все
# импорты есть в stock.symvers.all (включая mtk-vcodec-common/vcu).

obj-m := mtk_jpeg.o
mtk_jpeg-y := mtk_jpeg_core.o mtk_jpeg_dec_hw.o mtk_jpeg_dec_parse.o mtk_jpeg_enc_hw.o
include $(B13)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/dma-buf/heaps \
  -I$(DMP)/drivers/iommu/arm/arm-smmu-v3 \
  -I$(DMP)/drivers/misc/mediatek/mtk-interconnect \
  -I$(DMP)/include/soc/mediatek
ccflags-y += -DCONFIG_JPEG_V4L2_DECODE=0
# Сток: stock-dlkm/lib/modules/mtk_jpeg.ko (vendor_dlkm, 109752 Б,
# sha256 57fceaa7…), depends mtk-icc-core,mtk-smi, import_ns DMA_BUF,
# description "MediaTek JPEG codec driver", parm debug:int, 0 экспортов.
# 4 объекта (Makefile: mtk_jpeg-objs := mtk_jpeg_core.o mtk_jpeg_dec_hw.o
# mtk_jpeg_dec_parse.o mtk_jpeg_enc_hw.o; BUILD.bazel mtk_jpeg srcs те же).
# Локальные заголовки mtk_jpeg_*.h копируются в модульный dir (-I$(src)).
# "mtk-interconnect.h"/"mtk-interconnect-provider.h" — из mtk-interconnect,
# "mtk-smmu-v3.h" — из arm-smmu-v3 (он же тянет "arm-smmu-v3.h" и smi.h),
# <soc/mediatek/mmdvfs_v3.h>, <soc/mediatek/smi.h> — из $(DMP)/include.
# DEC_SUPPORT=0 (как в стоке): в стоке нет импортов of_clk_get_by_name,
# of_find_compatible_node, strncmp, clk_{enable,disable,prepare,unprepare}
# и нет строк "MT_CG_VENC_JPGDEC"/"jpgdec0"/"jpgdec1" — значит
# CONFIG_JPEG_V4L2_DECODE выключен (в tanzanite включается только в
# auto_yct.config/nebula_hypervisor.config, не в нашем конфиге). Раньше
# локально задавали =1 — сборка получила +7 лишних импортов и лишнюю
# kCFI-функцию mtk_jpeg_dec_clk_init. Оставляем явный 0 (защита от внешнего -D).
# MTK_JPEG_DVFS_BW_SUPPORT=1 (hardcoded в mtk_jpeg_core.h:42) — как в стоке:
# сток содержит символ mtk_jpeg_prepare_dvfs, строки "prepare dvfs +"/
# "mtk_jpeg_dvfs_begin"/"mtk_jpeg_update_bw_request"/"mtk_jpeg_set_level_qos" и
# импорты mtk_icc_set_bw/of_mtk_icc_get/dev_pm_opp_*/regulator_set_voltage —
# именно из блока DVFS_BW (core.c:696-957). Отключать нельзя (уйдут
# mtk-icc-core, dev_pm_opp и т.д.). 4 функции dvfs/qos в стоке инлайнятся
# (kCFI only_built, на вердикт verify_mod не влияют — real_diff 0).
# CONFIG_ARCH_DMA_ADDR_T_64BIT=y из out/.config (DMA-ветки dec/enc).
# CONFIG_MTK_MMDVFS=1 есть в mgk_defs, но CONFIG_MTK_TINYSYS_VCP_SUPPORT не
# задан → mmdvfs_public.h даёт inline-заглушки, как в стоке (импортов mmdvfs
# нет). CONFIG_DEVICE_MODULES_MTK_SMI=1 из mgk_defs → импорты
# mtk_smi_larb_{enable,disable}; mtk-icc-core → mtk_icc_set_bw/of_mtk_icc_get.
# CONFIG_TRACE_MMIO_ACCESS=y из out/.config → импорты log_*_mmio.
# CONFIG_DEVICE_MODULES_ARM_SMMU_V3=1 в mgk_defs, но в стоке он выключен:
# inline smmu_v3_enabled() в mtk-smmu-v3.h:770 при этом макросе зовёт
# of_find_compatible_node — у стока такого импорта нет. Снимаем локально
# (-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3, как в mtk_mml/mtk_smi_dbg).

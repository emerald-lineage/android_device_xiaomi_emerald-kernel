obj-m := mtk-smi.o
include $(B14)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/memory \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat \
  -I$(DMP)/drivers/misc/mediatek/mme \
  -I$(DMP)/drivers/misc/mediatek/mminfra \
  -I$(DMP)/drivers/clk/mediatek
# Сток: stock-vramdisk/mtk-smi.ko (vendor_ramdisk, 392512 Б,
# sha256 2c9dcc6c…), depends aee_aed,clk-common, импорты 64 (aee_aed 1:
# aee_kernel_exception_api_func, clk-common 1: clkchk_external_dump, vmlinux 62),
# экспорты 31 (smi_lock, mtk_smi_common_bw_set, mtk_smi_common_ostdl_set,
# mtk_smi_larb_*, mtk_smi_pd_*, mtk_smi_set_*, mtk_smi_dump_*, smi_sysram_enable,
# ... — ровно EXPORT_SYMBOL в mtk-smi.c), parms log_level/enable_perm_aee/
# smi_ut_result:uint, description "MediaTek SMI driver", license GPL v2,
# modinfo name=mtk_smi, строка пути в стоке —
# ../kernel_device_modules-6.12/drivers/memory/mtk-smi.c.
# Источник: MTK_kernel_device_modules/drivers/memory/mtk-smi.c (6758 строк),
# 1 объект mtk-smi.o. Выбор варианта: status.tsv source_path указывает
# Xiaomi_Kernel_OpenSource/drivers/memory/mtk-smi.c (867 строк), но в стоке
# строка пути MTK-варианта и все 31 экспорт MTK-варианта — взят MTK-вариант
# (расхождение как у mtk_cqdma/mtk_wdt в прошлых подпачках, status не правился).
# BUILD.bazel mtk-smi: srcs ["mtk-smi.c"], includes ["."], copts
# -I$(DMP)/drivers/memory + mt-plat + mme, ko_deps aee_aed, mme, clk-common,
# mtk-mminfra-util.
# CONFIG-ветки: CONFIG_MTK_MME_SUPPORT, CONFIG_MTK_SMI_DEBUG, CONFIG_MTK_MMINFRA
# не заданы (mgk_defs/out/.config) → mmevent/MINFRAME-код выключен, как в стоке
# (в импортах нет MME_*, mtk_mminfra_on_off — inline-заглушка в
# mtk-mminfra-util.h); CONFIG_MTK_AEE_FEATURE=1 (mgk_defs) → aee_kernel_exception
# даёт импорт aee_kernel_exception_api_func (как в стоке); CONFIG_ARM64=y
# (out/.config) → ARM64-ветки. Include: "mtk-mminfra-util.h"
# (misc/mediatek/mminfra), "clkchk.h" (drivers/clk/mediatek),
# <soc/mediatek/smi.h> ($(DMP)/include), <dt-bindings/memory/mt2701-larb-port.h>
# (common/include; в $(DMP)/include есть только mtk-memory-port.h),
# <../misc/mediatek/include/mt-plat/aee.h> разрешается через
# -I$(DMP)/drivers/memory. depends aee_aed,clk-common — из stock.symvers.all
# (свой symvers не нужен; порядок токенов поправит patch_depends_to_stock).

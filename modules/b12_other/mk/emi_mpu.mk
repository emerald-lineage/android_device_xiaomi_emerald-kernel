obj-m := emi-mpu.o
emi-mpu-y := mtk-emi-mpu.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
ccflags-y += -DCONFIG_MTK_EMI_LEGACY=1
# Сток: stock-vramdisk/emi-mpu.ko (vendor_ramdisk, 45784 Б, sha256 c0006031…),
# modinfo name=emi_mpu, путь ../kernel_device_modules-6.12/drivers/memory/
# mediatek/emi_legacy/emi_legacy_v2/mtk-emi-mpu.c, depends aee_aed,
# alias of:N*T*Cmediatek,common-emimpu(C*).
# 1 объект mtk-emi-mpu.c (BUILD.bazel emi-mpu, CONFIG_MTK_EMI_LEGACY=True);
# hdrs emi_mpu.h (оригинал drivers/memory/mediatek/emi_mpu.h) копируется рядом
# с .c, локальный include — через -I$(src); includes = ["."].
# copts_BUILD: -I$(DMP)/drivers/misc/mediatek/include (есть в common.mk INCS),
# -I$(DMP)/include/soc/mediatek (есть в B12-дополнении common.mk).
# -DCONFIG_MTK_EMI_LEGACY=1: прототипы и типы emi.h под этим guard; вариант
# emi_legacy_v2 соответствует CONFIG_MTK_EMI_LEGACY=y из стока.
# CONFIG_MTK_ENABLE_GENIEZONE=1 (mgk_defs) включает ветку в emimpu_parse_vio.
# CONFIG_MTK_DEVMPU_EMI не задан (ветка для mt6893/mt6885 выключена).
# Экспорты стока: 17 (global_emi_mpu, emimpu_ap_region_init, mtk_emimpu_*,
# mtk_clear_{smpu_log,md_violation}, mtk_get_axiid) — совпадают с источником.

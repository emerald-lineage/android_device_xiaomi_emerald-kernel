obj-m := mi_memory.o
mi_memory-y := mi_memory_sysfs.o dram_info.o ufs_info.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/ufs/mi_ufs/core \
  -I$(DMP)/drivers/ufs/mi_ufs/include
ccflags-y += -DCONFIG_MI_MEMORY_SYSFS=1
# Сток: stock-vramdisk/mi_memory.ko (vendor_ramdisk, 74344 Б,
# sha256 be107d96…), description "Xiaomi Memory Debug Interface", depends
# ufs-mediatek-mod, 3 экспорта (get_ufs_hba_data, get_ufs_id, init_ufs_info).
# Источник: MiCode/MTK_kernel_device_modules, drivers/misc/xiaomi/mi_memory
# (ветка malachite-u-oss, по ТЗ commit 36e0d92), снимок в
# src/mi_memory/MiCode_malachite/...; в tanzanite/emerald510 исходников mi_memory нет.
# Донор Makefile при CONFIG_MI_MEMORY_SYSFS=m: mi_memory-y +=
# mi_memory_sysfs.o dram_info.o ufs_info.o (иначе только mi_memory_dummy.o).
# Сток импортирует get_ufs_xiaomi, ufshcd_query_descriptor_retry_xm,
# ufshcd_read_desc_param_sel и экспортирует ufs_info -> собран sysfs-вариант.
# Адаптации 5.10 -> 6.12 (в снимке, см. prep-sub3.md):
#  - "ufsctx.h" -> "mi_ufsctx.h" (tanzanite drivers/ufs/mi_ufs/core;
#    struct ufs_xiaomi_ctx, get_ufs_xiaomi, ufshcd_read_desc_param_sel,
#    ufshcd_query_descriptor_retry_xm; донор -I drivers/ufs/xiaomi/core);
#  - class_create(THIS_MODULE, name) -> class_create(name) (6.12 API).
# "ufshcd-priv.h" остаётся из ядра (-I$(srctree)/drivers/ufs/core в common.mk;
# в tanzanite этот файл называется mi_ufshcd-priv.h, но ufshcd_rpm_get_sync/
# put_sync есть и в kernel-заголовке 6.12).
# Головы "ufs/ufshcd.h" — из ядра 6.12 (struct ufs_hba; поля до .cld совпадают
# с mi_ufshcd.h, .cld под CONFIG_SCSI_UFS_XIAOMI_CLD не используется).
# Зависимость от ufs-mediatek-mod: экспорты есть в stock.symvers.all.

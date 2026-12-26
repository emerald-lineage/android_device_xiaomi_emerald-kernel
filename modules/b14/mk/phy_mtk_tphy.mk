obj-m := phy-mtk-tphy.o
include $(B14)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/phy-mtk-tphy.ko (vendor_ramdisk, 61656 Б,
# sha256 8dfefb2e…), depends —, импорты 55, экспортов 0, author Chunfeng Yun,
# description "MediaTek T-PHY driver", license GPL v2, aliases
# mediatek,{mt2701-u3phy,mt2712-u3phy,mt8173-u3phy,mt8195-tphy,generic-tphy-v1,
# generic-tphy-v2,generic-tphy-v3}.
# Источник: MTK_kernel_device_modules/drivers/phy/mediatek/phy-mtk-tphy.c
# (75342 Б) + локальный phy-mtk-io.h (копируется рядом с .c, -I$(src)).
# BUILD.bazel define_mgk_ddk_ko phy-mtk-tphy: srcs ["phy-mtk-tphy.c",
# "phy-mtk-io.h"], includes ["."].
# Выбор варианта: в Xiaomi_Kernel_OpenSource/.../phy-mtk-tphy.c (46525 Б)
# нет procfs (debugfs), нет mt6781/mt6833/mt6853 и set-efuse-v1; в стоке есть
# proc_create_data/proc_mkdir/proc_remove/seq_* и строки "mediatek,mt6781-tphy",
# "mediatek,mt6833-tphy", "mediatek,mt6853-tphy", "mediatek,set-efuse-v1",
# "proc_discth_fops" — взят MTK-вариант (status.tsv source_path указывает
# Xiaomi, расхождение как у mtk_cqdma, не правился).
# 1 объект phy-mtk-tphy.o. Ветки: CONFIG_USB_MTK_HDRC=1 (mgk_defs) —
# usb_special_phy_settings/discth (в стоке строки
# "mediatek,usb-special-phy-settings", "mediatek,discth", "mediatek,eye-*" и
# device_property_read_u32_array); procfs-код безусловный, CONFIG_PROC_FS=y
# (out/.config) даёт proc_* / seq_* импорты как в стоке. Device_id и
# data-структуры v1/v2/v3 совпадают со стоком. Экспортов 0.


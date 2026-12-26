obj-m := pmsr.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/tinysys_scmi
# Сток: stock-dlkm/pmsr.ko (vendor_dlkm), путь
# ../kernel_device_modules-6.12/drivers/misc/mediatek/pmsr/pmsr.c (верхний
# pmsr.c, не v2/v3/v4 и не net/wireless/pmsr.c), depends tinysys-scmi.
# 1 объект pmsr.c. CONFIG_MTK_PMSR=1, CONFIG_MTK_TINYSYS_SCMI=1 — в mgk_defs;
# CONFIG_MTK_TINYSYS_SSPM_V2 не задан (в mgk_defs только SSPM_V3), поэтому
# собирается SCMI-ветка (<tinysys-scmi.h>, scmi_tinysys_common_set).

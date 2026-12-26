obj-m := mtk-swpm-legacy.o
mtk-swpm-legacy-y := swpm_module.o swpm_module_ext.o \
  mtk_swpm_fs/mtk_swpm_common_sysfs.o mtk_swpm_fs/mtk_swpm_sysfs_procfs.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/inc -I$(src)/mtk_swpm_fs \
  -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat \
  -I$(DMP)/drivers/misc/mediatek/tinysys_scmi \
  -I$(DMP)/drivers/misc/mediatek/sspm/v3 \
  -I$(DMP)/drivers/misc/mediatek/qos

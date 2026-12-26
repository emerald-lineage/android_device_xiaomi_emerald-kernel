obj-m := mtk-dvfsrc-helper.o
mtk-dvfsrc-helper-y := dvfsrc-helper.o dvfsrc-debug-v3.o dvfsrc-debug-v2.o dvfsrc-sysfs.o \
  dvfsrc-met.o dvfsrc-met-v6873.o dvfsrc-met-v6983.o dvfsrc-mb.o dvfsrc-debugfs.o dvfsrc-vsmr.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/dvfsrc \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat -I$(DMP)/drivers/misc/mediatek/mmdvfs
# Stock 305 had CONFIG_MTK_DVFSRC_MET on (helper.c calls mtk_dvfsrc_met_init and the module
# carries dvfsrc-met.o with mt6873_met_config/mt6983_met_config); the wave's mgk_defs.mk has
# only CONFIG_MTK_DVFSRC_MET_MT6873, so enable MET here.
ccflags-y += -DCONFIG_MTK_DVFSRC_MET=1

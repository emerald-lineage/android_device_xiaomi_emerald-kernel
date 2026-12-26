obj-m := mtk_cm_ipi_legacy_v1.o
mtk_cm_ipi_legacy_v1-y := mtk_cm_ipi.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/cm_mgr_legacy_v1 -I$(DMP)/drivers/misc/mediatek/tinysys_scmi

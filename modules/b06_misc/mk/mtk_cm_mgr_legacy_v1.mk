obj-m := mtk_cm_mgr_legacy_v1.o
mtk_cm_mgr_legacy_v1-y := mtk_cm_mgr_common.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/cm_mgr_legacy_v1 \
  -I$(DMP)/drivers/gpu/drm/mediatek/mediatek_v2 \
  -I$(DMP)/drivers/misc/mediatek/tinysys_scmi \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat

obj-m := mtk-vcodec-sys-api.o
mtk-vcodec-sys-api-y := mtk_vcodec_sys_api.o
include $(B14)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
# В стоке нет импортов set_top_grp_aware / set_grp_awr_* (scheduler) и
# mtk_slb_violation_register_callback (emi-slb): в mgk_defs
# CONFIG_MTK_SCHED_GROUP_AWARE=1 и CONFIG_MTK_EMI=1 (без LEGACY), в стоке эти
# ветки выключены — снимаем локально. CONFIG_MTK_VIP_ENGINE=1 оставляем
# (импорт set_task_priority, depends vip_engine — как в стоке).
ccflags-y += -UCONFIG_MTK_SCHED_GROUP_AWARE -UCONFIG_MTK_EMI
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/misc/mediatek/sched \
  -I$(DMP)/include/soc/mediatek
# Сток: stock-dlkm/lib/modules/mtk-vcodec-sys-api.ko (vendor_dlkm, 12688 Б,
# sha256 4b792fab…), depends mtk-vcodec-common,vip_engine, import_ns DMA_BUF,
# импорты 3: mtk_vcodec_set_sys_api_funcs (mtk-vcodec-common), set_task_priority
# (vip_engine), _printk; экспортов 0; license GPL, description "Mediatek video
# codec dependency utility", modinfo name=mtk_vcodec_sys_api.
# Источник: MTK_kernel_device_modules/drivers/media/platform/mtk-vcodec/
# {mtk_vcodec_sys_api.c,mtk_vcodec_sys_api.h,mtk_vcodec_util_api.h} (51 строка);
# BUILD.bazel define_mgk_ddk_ko mtk-vcodec-sys-api: conditional_srcs
# CONFIG_DEVICE_MODULES_VIDEO_MEDIATEK_VCODEC → mtk_vcodec_sys_api.c,
# includes "." → 1 объект mtk-vcodec-sys-api.o.
# mtk_vcodec_util_api.h безусловно включает "eas/group.h" (include path sched)
# и "emi.h" (include path $(DMP)/include/soc/mediatek); typedef
# mtk_slb_violation_callback_t в emi.h безусловный, поэтому -UCONFIG_MTK_EMI
# не ломает сборку. С "mtk-vcodec-common,vip_engine" всё есть в
# stock.symvers.all (порядок depends при необходимости поправит
# patch_depends_to_stock).

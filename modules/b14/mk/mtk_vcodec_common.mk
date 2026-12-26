obj-m := mtk-vcodec-common.o
mtk-vcodec-common-y := mtk_vcodec_util.o mtk_vcodec_util_api.o \
  mtk_vcodec_intr.o mtk_vcodec_fence.o
include $(B14)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
# В стоке нет импортов aee_*: v4l2_aee_print (mtk_vcodec_util.c:834) при
# CONFIG_MTK_AEE_FEATURE=1 (есть в mgk_defs) тянет aee_is_printk_too_much +
# aee_kernel_warning_api_func — снимаем локально, как в стоке.
ccflags-y += -UCONFIG_MTK_AEE_FEATURE
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/media/platform/mtk-vcu \
  -I$(DMP)/drivers/misc/mediatek/videogo \
  -I$(DMP)/drivers/dma-buf/heaps \
  -I$(DMP)/drivers/misc/mediatek/slbc \
  -I$(DMP)/drivers/misc/mediatek/sched \
  -I$(DMP)/include/soc/mediatek \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat
# Сток: stock-dlkm/lib/modules/mtk-vcodec-common.ko (vendor_dlkm, 157072 Б,
# sha256 615a8fe7…), depends —, import_ns DMA_BUF, импорты 78 (все vmlinux),
# экспорты 77 (mtk_vcodec_* из util/util_api/intr/fence, mtk_venc_slb_cb,
# mtk_dma_sync_sg_range, vcodec_trace, vcu_func и т.д.; БЕЗ mtk_vcodec_alloc_mem/
# free_mem/vp_mode_buf_* — они под CONFIG_MTK_TINYSYS_VCP_SUPPORT),
# modinfo name=mtk_vcodec_common, parm fence_debug:int, строки путей в стоке —
# ../kernel_device_modules-6.12/drivers/media/platform/mtk-vcodec/
# {mtk_vcodec_util.c,mtk_vcodec_fence.c}.
# Источник: MTK_kernel_device_modules/drivers/media/platform/mtk-vcodec/
# {mtk_vcodec_util.c,mtk_vcodec_util_api.c,mtk_vcodec_intr.c,mtk_vcodec_fence.c}
# + локальные *.h (копируются в модульный dir, -I$(src)); BUILD.bazel
# define_mgk_ddk_ko mtk-vcodec-common: conditional_srcs при
# CONFIG_DEVICE_MODULES_VIDEO_MEDIATEK_VCODEC = эти 4 .c + *.h →
# 4 объекта mtk-vcodec-common-y; имя файла mtk-vcodec-common.ko, modinfo
# name=mtk_vcodec_common.
# Ветки/флаги: CONFIG_MTK_VIDEOGO=1 (mgk_defs) → MTK_VIDEO_GO_SUPPORT активен
# (в стоке local vcodec_to_vgo и строки VGO); CONFIG_MTK_TINYSYS_VCP_SUPPORT не
# задан → экспорты alloc_mem/free_mem/vp_mode_* и vcp-импорты выключены (как в
# стоке); CONFIG_MTK_VCODEC_DEBUG не задан → нет trace_puts (в стоке есть
# vcodec_trace_puts_ptr); CONFIG_VIDEO_MEDIATEK_VCU=1 (mgk_defs) → util.h
# включает "mtk_vcu.h" (include path mtk-vcu); CONFIG_MTK_SCHED_GROUP_AWARE=1,
# CONFIG_MTK_SLBC=1, CONFIG_MTK_THERMAL_INTERFACE=1 — только ветки логирования/
# макросы, импортов не добавляют (в стоке их импортов нет). "videogo_public.h"
# (videogo), "mtk_heap.h" (dma-buf/heaps), "slbc_ops.h" (slbc), "eas/group.h"
# (sched), "emi.h" ($(DMP)/include/soc/mediatek — через util_api.h), <aee.h>
# (mt-plat). Свой symvers не нужен: все 78 импортов есть в stock.symvers.all.

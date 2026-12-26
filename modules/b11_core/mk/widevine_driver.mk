obj-m := widevine_driver.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/dma-buf/heaps
# Сток: stock-dlkm/widevine_driver.ko (vendor_dlkm), путь
# ../kernel_device_modules-6.12/drivers/misc/mediatek/widevine_drm/widevine_driver.c,
# depends mtk_sec_heap, import_ns DMA_BUF.
# 1 объект widevine_driver.c (Makefile/BUILD.bazel widevine_drm). Src — widevine_driver.c
# + widevine_driver.h в снимке. copts донора:
# -I$(DEVICE_MODULES_PATH)/drivers/dma-buf/heaps (mtk_heap.h, is_mtk_sec_heap_dmabuf/
# dmabuf_to_secure_handle из mtk_sec_heap). CONFIG_MTK_WIDEVINE_DRM=1 — в mgk_defs.

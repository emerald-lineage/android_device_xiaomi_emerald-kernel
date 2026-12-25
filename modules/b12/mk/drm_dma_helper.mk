obj-m := drm_dma_helper.o
drm_dma_helper-y := drm_gem_dma_helper.o drm_fb_dma_helper.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -DCONFIG_DRM_KMS_HELPER=1

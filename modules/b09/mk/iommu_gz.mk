obj-m := iommu_gz.o
iommu_gz-y := iommu_gz_dummy.o iommu_gz_sec.o iommu_pseudo.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3 -I$(DMP)/drivers/misc/mediatek/iommu \
  -I$(DMP)/drivers/misc/mediatek/geniezone/public -I$(DMP)/drivers/misc/mediatek/trusted_mem

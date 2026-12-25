obj-m := iommu_debug.o
iommu_debug-y := iommu-debug.o mtk-smmu-ela.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -UCONFIG_MTK_IOMMU_MISC_DBG -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3 -I$(DMP)/drivers/iommu -I$(DMP)/drivers/iommu/arm/arm-smmu-v3 -I$(DMP)/drivers/misc/mediatek/iommu

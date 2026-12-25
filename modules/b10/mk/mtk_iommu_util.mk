obj-m := mtk_iommu_util.o
mtk_iommu_util-y := mtk-iommu-util.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3

obj-m := mtk-smi-dbg.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/include/soc/mediatek \
  -I$(DMP)/drivers/misc/mediatek/hw_sem \
  -I$(DMP)/drivers/clk/mediatek -I$(DMP)/drivers/iommu \
  -I$(DMP)/drivers/iommu/arm/arm-smmu-v3 \
  -I$(DMP)/drivers/misc/mediatek/include
# Сток 305 собран без ветки SMMUv3: в его импортах нет mtk_smmu_set_pm_ops и строк
# "arm,smmu-v3" (только of_find_compatible_node из for_each_compatible_node);
# в mgk_defs.mk волны CONFIG_DEVICE_MODULES_ARM_SMMU_V3=1 — снимаем локально.
ccflags-y += -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3

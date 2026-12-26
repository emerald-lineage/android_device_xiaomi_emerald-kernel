obj-m := mtk-mm-monitor-controller.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/iommu -I$(DMP)/drivers/iommu \
  -I$(DMP)/drivers/iommu/arm/arm-smmu-v3 -I$(DMP)/include/dt-bindings/memory \
  -I$(DMP)/drivers/misc/mediatek/smi
# Сток 305 этого модуля собран без ветки SMMUv3: в его .ko нет импорта
# of_find_compatible_node и строк "arm,smmu-v3"/"mtk,smmu-shared" (mtk_smmu_get_shared_device
# возвращает dev). Эти строки/импорт даёт inline smmu_v3_enabled() из mtk-smmu-v3.h под
# IS_ENABLED(CONFIG_DEVICE_MODULES_ARM_SMMU_V3); в mgk_defs.mk волны макрос =1.
ccflags-y += -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3

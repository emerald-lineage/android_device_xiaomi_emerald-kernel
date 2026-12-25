obj-m := mtk-cmdq-drv-ext.o
mtk-cmdq-drv-ext-y := mtk-cmdq-mailbox-ext.o mtk-cmdq-helper-ext.o cmdq-util.o
include $(B01)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/iommu -I$(DMP)/drivers/misc/mediatek/iommu \
  -I$(DMP)/drivers/misc/mediatek/vcp/include -I$(DMP)/drivers/misc/mediatek/vcp/rv \
  -I$(DMP)/drivers/misc/mediatek/mminfra \
  -I$(DMP)/drivers/misc/mediatek/geniezone/public \
  -I$(DMP)/drivers/misc/mediatek/aee/mrdump \
  -DCMDQ_SECURE_MTEE_SUPPORT -DCMDQ_SECURE_SUPPORT -DCMDQ_SECURE_CPR_SUPPORT \
  -DCMDQ_DCACHE_INVAL -DCONFIG_CMDQ_MMPROFILE_SUPPORT \
  -DCONFIG_DEVICE_MODULES_MTK_DEVAPC=1 -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3

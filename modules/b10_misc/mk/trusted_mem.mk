obj-m := trusted_mem.o
trusted_mem-y := alloc_api.o dev_mgr.o entry.o peer_mgr.o proc.o region_mgr.o \
  ssheap_proc.o ssheap/ssheap_lib.o ssmr_mgr.o ssmr/memory_ssmr.o \
  mtee_devices.o mtee_impl/mtee_ops.o mtee_impl/mtee_invoke.o \
  mtee_impl/tmem_carveout_heap.o tee_devices.o tee_impl/tee_invoke.o \
  tee_impl/tee_ops.o tmemperf/tmemperf.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/public -I$(src)/ssmr -I$(src)/ssheap \
  -I$(src)/private -I$(src)/tmemperf \
  -I$(DMP)/drivers/tee/gud/700/MobiCoreDriver/public \
  -I$(DMP)/drivers/tee/gud/700/MobiCoreDriver/public/GP \
  -I$(DMP)/drivers/tee/teei/520/common/include
# Стоковый trusted_mem.ko (158864 Б, depends iommu_gz,mcDrvModule-ffa,gz_tz_system):
#  - не-FFA вариант: строки "trusted_mem.ko Not Support FF-A" (mtee_impl/tmem_carveout_heap.c),
#    поэтому снимаем глобальные CONFIG_ARM_FFA_TRANSPORT=1 и
#    CONFIG_DEVICE_MODULES_ARM_SMMU_V3=1 из mgk_defs (в стоке импорт mtk_iommu_sec_init —
#    ветка !(SMMU_V3) && IOMMU_MISC_SECURE, IOMMU_MISC_SECURE=1 в mgk_defs);
#  - в стоке есть TEE_SVP/TEE_WFD/tee_smem_devs_init (CONFIG_MTK_SECURE_MEM_SUPPORT),
#    TEE_WFD/MTEE_WFD/wfd_smem_dump_info (CONFIG_MTK_WFD_SMEM_SUPPORT), MTEE_PROT
#    (CONFIG_MTK_PROT_MEM_SUPPORT), tmemperf/tmem_high_freq (CONFIG_ALLOC_TMEM_WITH_HIGH_FREQ);
#  - MTEE_DEVICES_SUPPORT/TEE_DEVICES_SUPPORT — local_defines из BUILD config.bzl;
#  - CONFIG_MTK_TRUSTED_MEMORY_SUBSYSTEM=1, TRUSTONIC_TEE_SUPPORT=1, MICROTRUST_TEE_SUPPORT=1,
#    MTK_GZ_KREE=1, MTK_PKVM_TMEM=1, MTK_PKVM_SMMU=1, MTK_IOMMU_MISC_SECURE=1 уже в mgk_defs;
#  - не заданы (в стоке нет символов/строк): TEST_MTK_TRUSTED_MEMORY, MTEE_MULTI_CHUNK,
#    HAPP_MEM, SDSP_MEM/SDSP_SHARED.
ccflags-y += -DCONFIG_ALLOC_TMEM_WITH_HIGH_FREQ=1 -DCONFIG_MTK_SECURE_MEM_SUPPORT=1 \
  -DCONFIG_MTK_WFD_SMEM_SUPPORT=1 -DCONFIG_MTK_PROT_MEM_SUPPORT=1 \
  -DMTEE_DEVICES_SUPPORT -DTEE_DEVICES_SUPPORT
ccflags-y += -UCONFIG_ARM_FFA_TRANSPORT -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3

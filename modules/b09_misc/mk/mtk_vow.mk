obj-m := mtk-vow.o
mtk-vow-y := ver02/vow.o ver02/vow_scp.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/ver02 \
  -I$(DMP)/drivers/misc/mediatek/vow \
  -I$(DMP)/drivers/misc/mediatek/scp/include \
  -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat
# ver01 — старый код (5.10-: set_fs/KERNEL_DS, struct timespec, лишний аргумент) и не
# собирается на 6.12. В tanzanite 6.12 для vow есть ver02 (ver02/BUILD.bazel); стоковый
# mtk-vow.ko собран именно из ver02: строки payloaddump/pmic_6366_version/DumpData_Wait_Queue,
# экспорт vow_ipi_send, импорты nvmem_device_read/devm_nvmem_device_get/scp_* (как в ver02).
# Стоковый mtk-vow.ko НЕ зависит от aee_aed (depends=scp,mtk_tinysys_ipi): в vow_assert.h
# VOW_ASSERT под #ifdef CONFIG_MTK_AEE_FEATURE вызывает aee_kernel_exception_api, а mgk_defs.mk
# волны задаёт CONFIG_MTK_AEE_FEATURE=1 (нужен mtk_ssc). Снимаем макрос локально (-U, т.к.
# проверка через #ifdef); mtk_ssc по-прежнему собирается с CONFIG_MTK_AEE_FEATURE=1.
ccflags-y += -UCONFIG_MTK_AEE_FEATURE

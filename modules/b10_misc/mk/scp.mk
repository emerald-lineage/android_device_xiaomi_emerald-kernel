obj-m := scp.o
scp-y := rv/scp_helper.o rv/scp_excep.o rv/scp_wrapper_ipi.o rv/scp_irq.o \
  rv/scp_logger.o rv/scp_l1c.o rv/scp_scpctl.o rv/scp_chre_manager.o \
  rv/scp_feature_table.o rv/scp_awake.o rv/scp_dvfs.o rv/scp_hwvoter_dbg.o \
  rv/scp_low_pwr_dbg.o rv/scp_mbrain_dbg.o rv/scp_tmon_dbg.o rv/sap.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/rv -I$(src)/include \
  -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat \
  -I$(DMP)/drivers/misc/mediatek/include/spm \
  -I$(DMP)/drivers/misc/mediatek/aee/aed \
  -I$(DMP)/drivers/clk/mediatek \
  -I$(DMP)/sound/soc/mediatek/common \
  -I$(DMP)/drivers/devfreq \
  -I$(DMP)/drivers/soc/mediatek \
  -I$(DMP)/drivers/memory/mediatek \
  -I$(DMP)/drivers/pinctrl/mediatek
# Стоковый scp.ko (rv-версия: строки scp/rv/*.c) содержит scp_A_reg_status_show/
# scp_dump_last_regs/scp_show_last_regs (CONFIG_MTK_TINYSYS_SCP_DEBUG_SUPPORT) и
# mtk_emimpu_* (CONFIG_MTK_EMI_LEGACY); в mgk_defs.mk этих двух макросов нет.
ccflags-y += -DCONFIG_MTK_TINYSYS_SCP_DEBUG_SUPPORT=1 -DCONFIG_MTK_EMI_LEGACY=1

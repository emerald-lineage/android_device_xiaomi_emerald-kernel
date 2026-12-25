obj-m := wmt_drv.o
wmt_drv-y := common_detect/mtk_wcn_stub_alps.o common_detect/sdio_detect.o \
  common_detect/wmt_detect.o common_detect/wmt_detect_pwr.o common_detect/wmt_gpio.o \
  common_detect/drv_init/bluetooth_drv_init.o common_detect/drv_init/common_drv_init.o \
  common_detect/drv_init/conn_drv_init.o common_detect/drv_init/fm_drv_init.o \
  common_detect/drv_init/gps_drv_init.o common_detect/drv_init/wlan_drv_init.o \
  common_main/core/btm_core.o common_main/core/psm_core.o common_main/core/stp_core.o \
  common_main/core/stp_exp.o common_main/core/wmt_conf.o common_main/core/wmt_core.o \
  common_main/core/wmt_ctrl.o common_main/core/wmt_exp.o common_main/core/wmt_func.o \
  common_main/core/wmt_ic_6620.o common_main/core/wmt_ic_6628.o common_main/core/wmt_ic_6630.o \
  common_main/core/wmt_ic_6632.o common_main/core/wmt_ic_soc.o common_main/core/wmt_lib.o \
  common_main/linux/bgw_desense.o common_main/linux/fw_log_wmt.o common_main/linux/hif_sdio.o \
  common_main/linux/osal.o common_main/linux/stp_btif.o common_main/linux/stp_dbg.o \
  common_main/linux/stp_dbg_combo.o common_main/linux/stp_dbg_soc.o common_main/linux/stp_sdio.o \
  common_main/linux/stp_uart.o common_main/linux/wmt_alarm.o common_main/linux/wmt_dbg.o \
  common_main/linux/wmt_dev.o common_main/linux/wmt_idc.o common_main/linux/wmt_proc_dbg.o \
  common_main/linux/wmt_user_proc.o common_main/platform/mtk_wcn_cmb_hw.o \
  common_main/platform/mtk_wcn_consys_hw.o common_main/platform/mtk_wcn_dump_util.o \
  common_main/platform/wmt_plat_alps.o common_main/platform/wmt_plat_stub.o \
  common_main/platform/mt6789.o common_main/platform/mt6789_dbg.o \
  common_main/platform/mt6789_pos_gen.o \
  common_main/platform/mt6855.o common_main/platform/mt6855_dbg.o \
  common_main/platform/mt6855_pos_gen.o \
  debug_utility/connsys_debug_utility.o debug_utility/ring.o debug_utility/ring_emi.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)/common_detect -I$(src)/common_detect/drv_init/inc \
  -I$(src)/common_main/core/include -I$(src)/common_main/include \
  -I$(src)/common_main/linux/include -I$(src)/common_main/platform/include \
  -I$(src)/debug_utility -I$(src)/test/include
ccflags-y += -DCONSYS_PMIC_CTRL_6635=0 -DMTK_WCN_WMT_STP_EXP_SYMBOL_ABSTRACT \
  -DWMT_CREATE_NODE_DYNAMIC=1 -DWMT_PLAT_ALPS=1 -DWMT_SDIO_MODE=1 -DWMT_UART_RX_MODE_WORK=0
ccflags-y += -include $(src)/wmt_def.h

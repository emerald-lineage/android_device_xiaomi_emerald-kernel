obj-m := bt_drv_connac1x.o
bt_drv_connac1x-y := stp_chrdev_bt.o btmtk_dbg.o btmtk_dbg_tp_evt_if.o fw_log_bt.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DFW_LOG_DEFAULT_ON=0 -DBUILD_QA_DBG=0 -DWMT_IDC_SUPPORT=1 \
  -DMTK_WCN_WMT_STP_EXP_SYMBOL_ABSTRACT -DCREATE_NODE_DYNAMIC=1 -DENABLE_LOW_POWER_DEBUG=0

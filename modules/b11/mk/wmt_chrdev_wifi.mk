obj-m := wmt_chrdev_wifi.o
wmt_chrdev_wifi-y := wmt_cdev_wifi.o wifi_pwr_on.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) \
  -DCFG_ANDORID_CONNINFRA_SUPPORT=0 -DCFG_ANDORID_CONNINFRA_COREDUMP_SUPPORT=0 \
  -DCFG_SUPPORT_CONNAC1X=1 -DCFG_MTK_CONNSYS_DEDICATED_LOG_PATH -DWMT_IDC_SUPPORT=0 \
  -DMTK_WCN_WMT_STP_EXP_SYMBOL_ABSTRACT -DCREATE_NODE_DYNAMIC=1

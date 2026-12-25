obj-m := gps_drv_stp.o
gps_drv_stp-y := stp_chrdev_gps.o stp_chrdev_gps2.o lna_ctrl/src/gps_lna_drv.o gps_emi.o fw_log_gps.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/lna_ctrl/inc
ccflags-y += -DMTK_WCN_WMT_STP_EXP_SYMBOL_ABSTRACT -DWMT_IDC_SUPPORT=1 -DMTK_GENERIC_HAL \
  -DCONFIG_GPSL5_SUPPORT -DCONFIG_MTK_GPS_EMI -DSOC_CO_CLOCK_FLAG=1 \
  -DWMT_CREATE_NODE_DYNAMIC=1 -DREMOVE_MK_NODE=0

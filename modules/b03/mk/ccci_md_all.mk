obj-m := ccci_md_all.o
ccci_md_all-y := ccci_bm.o ccci_core.o ccci_modem.o \
  port/ccci_mbrain.o port/ccci_swtp.o port/port_cfg.o port/port_char.o \
  port/port_ctlmsg.o port/port_ipc.o port/port_kernel_interface.o port/port_poller.o \
  port/port_proxy.o port/port_rpc.o port/port_smem.o port/port_sysmsg.o port/port_udc.o \
  udc/udc.o \
  fsm/ap_md_mem.o fsm/ap_md_reg_dump.o fsm/ap_md_reg_dump_gen93.o fsm/ap_md_reg_dump_gen95.o \
  fsm/ap_md_reg_dump_gen97.o fsm/ccci_fsm.o fsm/ccci_fsm_ee.o fsm/ccci_fsm_ioctl.o \
  fsm/ccci_fsm_monitor.o fsm/ccci_fsm_poller.o fsm/ccci_fsm_sys.o fsm/mdee_dumper_v1.o \
  fsm/mdee_dumper_v2.o fsm/mdee_dumper_v3.o fsm/mdee_dumper_v5.o fsm/mdee_dumper_v6.o \
  fsm/md_sys1_platform.o fsm/modem_sys1.o \
  hif/ccci_hif.o
include $(B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCCCI_KMODULE_ENABLE
ccflags-y += -DCONFIG_MTK_EMI_LEGACY=1 -UCONFIG_DEVICE_MODULES_SPMI_MTK_PMIF
ccflags-y += -DCONFIG_DEVICE_MODULES_MTK_DEVAPC=1
ccflags-y += -I$(src) -I$(src)/inc -I$(src)/hif -I$(src)/fsm -I$(src)/port -I$(src)/udc -I$(src)/udc/udc_lib_inc

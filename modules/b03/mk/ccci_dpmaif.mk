obj-m := ccci_dpmaif.o
ccci_dpmaif-y := hif/ccci_dpmaif_bat.o hif/ccci_dpmaif_com.o hif/ccci_dpmaif_debug.o \
  hif/ccci_dpmaif_drv_com.o hif/ccci_dpmaif_drv_v1.o hif/ccci_dpmaif_drv_v2.o \
  hif/ccci_dpmaif_drv_v3.o hif/ccci_dpmaif_page_pool.o hif/ccci_dpmaif_resv_mem.o \
  hif/ccci_dpmaif_v1_6789.o hif/md_spd_dvfs_fn.o hif/md_spd_dvfs_method.o \
  hif/net_pool.o hif/net_speed.o
include $(B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCCCI_KMODULE_ENABLE -DRX_PAGE_POOL
ccflags-y += -I$(src) -I$(src)/inc -I$(src)/hif -I$(src)/fsm -I$(src)/port -I$(src)/udc -I$(src)/udc/udc_lib_inc

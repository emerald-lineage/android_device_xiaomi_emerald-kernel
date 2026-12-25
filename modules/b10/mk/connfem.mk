obj-m := connfem.o
connfem-y := connfem_module.o connfem_api.o connfem_container.o connfem_dt_parser.o \
  connfem_epaelna.o connfem_subsys_bt.o connfem_subsys_wifi.o connfem_subsys_common.o \
  connfem_cfg.o connfem_sku.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONNFEM_TEST_ENABLED=0 -DCONNFEM_DBG=1 -I$(src)/include

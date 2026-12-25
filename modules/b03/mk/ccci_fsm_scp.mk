obj-m := ccci_fsm_scp.o
ccci_fsm_scp-y := fsm/ccci_fsm_scp_c.o
include $(B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCCCI_KMODULE_ENABLE
ccflags-y += -I$(src) -I$(src)/inc -I$(src)/hif -I$(src)/fsm -I$(src)/port -I$(src)/udc -I$(src)/udc/udc_lib_inc

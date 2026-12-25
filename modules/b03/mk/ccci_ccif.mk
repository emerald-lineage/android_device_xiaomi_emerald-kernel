obj-m := ccci_ccif.o
ccci_ccif-y := hif/ccci_hif_ccif.o hif/ccci_ringbuf.o
include $(B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCCCI_KMODULE_ENABLE
ccflags-y += -I$(src) -I$(src)/inc -I$(src)/hif -I$(src)/fsm -I$(src)/port -I$(src)/udc -I$(src)/udc/udc_lib_inc

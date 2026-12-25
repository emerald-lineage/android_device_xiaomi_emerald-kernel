obj-m := cmdq-sec-drv.o
cmdq-sec-drv-y := cmdq_sec_mtee.o cmdq_sec_pkvm.o cmdq-sec-mailbox.o cmdq-sec-helper.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -DCMDQ_SECURE_MTEE_SUPPORT -DCMDQ_SECURE_SUPPORT \
  -DCMDQ_SECURE_CPR_SUPPORT -DCMDQ_DCACHE_INVAL

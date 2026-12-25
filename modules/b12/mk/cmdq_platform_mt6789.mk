obj-m := cmdq-platform-mt6789.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -DCMDQ_SKIP_BY_CMDQ_BUILT

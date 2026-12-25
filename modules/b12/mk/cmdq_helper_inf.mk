obj-m := cmdq_helper_inf.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) \
  -DMET_USER_EVENT_SUPPORT -DCMDQ_AEE_READY -DCMDQ_MDP_COLOR -DMML_STASH_SUPPORT

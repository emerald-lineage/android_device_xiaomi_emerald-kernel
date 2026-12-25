obj-m := mddp.o
mddp-y := ctrl/mddp_if.o ctrl/mddp_sm.o ctrl/mddpwh_sm.o ctrl/mddp_dev.o ctrl/mddp_ipc.o \
  filter/mddp_filter.o filter/mddp_f_dev.o usage/mddp_usage.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/include -I$(src)/ctrl -I$(src)/filter -I$(src)/usage

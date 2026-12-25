obj-m := cpuqos_v3.o
cpuqos_v3-y := cpuqos_v3/cpuqos_sys_common.o cpuqos_v3/cpuqos_v3_proto.o
include $(B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_MAX_NR_CPUS=8
ccflags-y += -I$(src) -I$(src)/cpuqos_v3

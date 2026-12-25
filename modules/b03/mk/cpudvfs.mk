obj-m := cpudvfs.o
cpudvfs-y := cpufreq-dbg-lite.o mtk_freq_qos.o pf_ctrl.o
include $(B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)

obj-m := perf_helper.o
perf_helper-y := perfhelper.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Стоковый perf_helper.ko (55984 Б, depends —, 65 импортов, 30 kCFI) собран из
# drivers/misc/perfhelper/perfhelper.c (kswapd_pid, perflock_exception/records, mimd,
# global_reclaim, memcg_reclaim_once, android_vh_tune_scan_type), а не из
# kswapd_aff/perf_helper.c (там только kswapd_affinity). BUILD: name perfhelper,
# srcs perfhelper.c; модуль называется perf_helper (Makefile: obj-m += perf_helper.o).

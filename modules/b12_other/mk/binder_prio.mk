obj-m := binder_prio.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(srctree)
ccflags-y += -DCONFIG_BINDER_PRIO_MIDDLE=1
# Сток: stock-dlkm/lib/modules/binder_prio.ko (vendor_dlkm), depends —.
# 1 объект binder_prio.c (drivers/staging/binder_prio/BUILD.bazel, copts -I$(srctree)/kernel).
# CONFIG_BINDER_PRIO=m и CONFIG_BINDER_PRIO_MIDDLE=y в tanzanite.config; в коде только
# #ifdef CONFIG_BINDER_PRIO_MIDDLE (доп. 2 записи lunch_name_tid).
# <sched/sched.h> — через -I$(srctree)/kernel (в common.mk);
# <drivers/android/binder_internal.h> — через -I$(srctree).
# Импорты: 3 tracepoint android_vh_binder_*, tracepoint_probe_(un)register,
# sched_setscheduler_nocheck, string funcs; экспортов нет.

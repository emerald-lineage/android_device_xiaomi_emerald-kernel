obj-m := mi_wmark.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-dlkm/lib/modules/mi_wmark.ko (vendor_dlkm), depends —.
# 1 объект mi_wmark.c (drivers/staging/mi_wmark/BUILD.bazel, copts -I$(srctree)/kernel);
# локальный заголовок mi_wmark.h — через -I$(src).
# CONFIG_MI_WMARK=m в tanzanite.config, в самом коде CONFIG-веток нет.
# Стоковые символы extra_free_kbytes*, min_free_kbytes_, watermark_scale_factor_,
# pages_low, vm_total_pages_, mi_wmark_{init,exit} совпадают с источником.

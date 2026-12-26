obj-m := touch_boost.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# В mgk_defs CONFIG_MTK_PERF_COMMON=1, но стоковый touch_boost.ko — обычный модуль с
# init_module (module_init, без late_initcall): при IS_BUILTIN(CONFIG_MTK_PERF_COMMON)
# в модуле late_initcall не определён (init.h #ifndef MODULE) → снимаем макрос локально.
# depends mtk_ioctl_touch_boost (в дереве B07), экспортов нет.
ccflags-y += -UCONFIG_MTK_PERF_COMMON

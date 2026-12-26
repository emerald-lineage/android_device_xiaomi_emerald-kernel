obj-m := mt6397.o
mt6397-y := mt6397-core.o mt6397-irq.o mt6358-irq.o
include $(B13)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -UCONFIG_DEVICE_MODULES_MFD_MT6397
# Сток: stock-vramdisk/mt6397.ko (vendor_ramdisk, 75120 Б,
# sha256 17e58c6b…), depends —, description "Driver for MediaTek MT6397 PMIC".
# 3 объекта (BUILD.bazel define_mgk_ddk_ko mt6397: srcs mt6397-core.c,
# mt6397-irq.c, mt6358-irq.c, includes include). Заголовки linux/mfd/mt63xx/*
# берутся из $(DMP)/include, linux/wakeup_reason.h — из common/include ядра.
# mgk_defs.mk задаёт CONFIG_DEVICE_MODULES_MFD_MT6397=1, что IS_BUILTIN()
# трактует как =y и включило бы arch_initcall вместо module_platform_driver
# (в стоке модуль: init_module/cleanup_module) — снимаем макрос локально.
# CONFIG_PM_SLEEP=y из out/.config (ветка pm_notifier у стока есть).
# Экспортов у стока нет.

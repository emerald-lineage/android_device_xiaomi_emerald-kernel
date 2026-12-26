obj-m := haptic.o
haptic-y := aw_haptic.o aw8622x.o aw8624.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/haptic.ko (vendor_ramdisk, 300312 Б, sha256 cdc49f69…),
# modinfo name=haptic, description "awinic Haptic Driver", alias
# i2c:awinic_haptic, depends miev.
# 3 объекта (BUILD.bazel haptic: aw_haptic.c, aw8622x.c, aw8624.c; Makefile
# haptic-objs = aw_haptic.o aw8622x.o aw8624.o), локальные заголовки — -I$(src)
# (haptic.h, aw8622x.h, aw8622x_reg.h, aw8624.h, aw8624_reg.h, aw8624_params.h,
# aw8624_config.h). CONFIG-веток в коде нет (Kconfig HAPTIC_NV).
# Версия aw_haptic.c v0.1.0.1 совпадает со стоком, alias i2c:awinic_haptic тоже.
# ОЖИДАЕМОЕ РАСХОЖДЕНИЕ (tanzanite как есть, без заглушек): сток импортирует
# cdev_tevent_{alloc,add_str,add_int,write,destroy} (провайдер miev, есть в
# stock.symvers.all) и из-за этого зависит от miev; в tanzanite-источнике
# вызовов cdev_tevent_* нет → built не будет иметь 5 импортов и depends будет
# пустым (verify_mod: missing 5 imports, depends diff). Также в стоке есть
# zero-size маркеры секций .hyp.{text,bss,rodata,event_ids,patchable_function_
# entries,data} (как у всех DK-модулей), в локальной сборке их не будет.
# Вопрос для сборки/ревьюера: нужен ли emerald-вариант haptic с miev/hyp.

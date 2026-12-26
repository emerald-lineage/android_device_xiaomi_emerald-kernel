obj-m := fshaptic_o.o
fshaptic_o-y := fshaptic.o fshaptic3001.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/fshaptic_o.ko (vendor_ramdisk, 292032 Б, sha256 4414de55…),
# modinfo name=fshaptic_o, description "Foursemi Haptic Driver", alias
# i2c:fshaptic, depends miev.
# 2 объекта (BUILD.bazel fshaptic_o: fshaptic.c, fshaptic3001.c; Makefile_android
# fshaptic_o-objs := fshaptic.o fshaptic3001.o), локальные заголовки — -I$(src)
# (fshaptic.h, fshaptic3001.h, fshaptic3001_reg.h). CONFIG-веток в коде нет
# (Kconfig INPUT_FS3XXX_HAPTIC). I2C API: i2c_smbus_* + i2c_transfer_buffer_flags
# (как в стоке).
# ОЖИДАЕМОЕ РАСХОЖДЕНИЕ (tanzanite как есть, без заглушек):
# 1) версия FOURSEMI_DRIVER_VERSION в tanzanite v1.0.67, в стоке v1.0.64;
# 2) сток импортирует cdev_tevent_{alloc,add_str,add_int,write,destroy} (miev) и
#    depends=miev; в tanzanite-источнике вызовов cdev_tevent_* нет → built без
#    этих 5 импортов и с пустым depends (verify_mod: missing 5 imports, depends);
# 3) .hyp.event_ids и прочие .hyp.* секции стока (zero-size маркеры DK) в
#    локальной сборке отсутствуют.
# Вопрос для сборки/ревьюера: брать emerald-вариант v1.0.64 с miev/hyp или
# принять tanzanite v1.0.67 без miev-событий.

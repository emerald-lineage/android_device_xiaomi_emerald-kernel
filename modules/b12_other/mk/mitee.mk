obj-m := mitee.o
mitee-y := \
	src/bench.o \
	src/call.o \
	src/core.o \
	src/device.o \
	src/mitee_memlog.o \
	src/rpc.o \
	src/shm_pool.o \
	src/supp.o \
	src/tee/tee_core.o \
	src/tee/tee_shm_pool.o \
	src/tee/tee_shm.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)/include -I$(src)/include/tee
ccflags-y += -DCONFIG_OPTEE_SHM_NUM_PRIV_PAGES=1
# Сток: stock-vramdisk/mitee.ko (vendor_ramdisk, 146320 Б,
# sha256 67bdda87…), depends —, author Linaro, description "OP-TEE driver",
# version 1.0, import_ns VFS_internal_I_am_really_a_filesystem_and_am_NOT_a_driver,
# 28 экспортов (tee_client_*, tee_device_*, teedev_*, tee_shm*).
# Путь стока: ../kernel_device_modules-6.12/drivers/tee/mitee.
# Донор Makefile (CONFIG_MITEE_SUPPORT) перечисляет 12 объектов, но bench.o
# указан дважды -> уникальных 11 объектов (как в BUILD.bazel glob src/*.c +
# src/tee/*.c). Объект obj-m задан явно, без Kconfig-зависимости MITEE_SUPPORT.
# include = ["include", "include/tee"] из BUILD.bazel -> -I$(src)/include
# -I$(src)/include/tee; src/tee/*.c ищут "tee_private.h" в include/tee.
# CONFIG_OPTEE_SHM_NUM_PRIV_PAGES=1 — Kconfig default 1 (core.c использует
# CONFIG_OPTEE_SHM_NUM_PRIV_PAGES без #ifdef; в mgk_defs/out/.config не задан).
# CONFIG_OPTEE_BENCHMARK не задан (bench.c собирается, тело под #ifdef пусто).
# CONFIG_TEE=1 есть в mgk_defs.

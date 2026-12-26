obj-m := sec.o
sec-y := sec/sec_ao.o sec/sec_boot_core.o sec/sec_lib.o sec/sec_mod.o \
  sec/sec_mod_core.o sec/sec_osal.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/inc
# Сток: sec.ko в stock-vramdisk и stock-dlkm/lib/modules байт-в-байт идентичны
# (sha256 e806d7c4db9b2046c85fefa5d6f1675f4eeadfd9434f6b28ce2f1231ec1501af),
# разделы vendor_dlkm+vendor_ramdisk, depends —. Источник —
# ../kernel_device_modules-6.12/drivers/misc/mediatek/masp/asfv3/sec/*.c
# (6 объектов по Makefile.sec/BUILD.bazel), заголовки asfv3/inc.
# CONFIG_MTK_SECURITY_SW_SUPPORT=1 — в mgk_defs; CONFIG_SET_FS не задан
# (out/.config), поэтому osal_set_kernel_fs/osal_restore_fs идут без set_fs
# (в стоке нет set_fs-импортов). .ko собирается/проверяется один раз против
# stock-vramdisk/sec.ko (sha совпадает с dlkm-копией).

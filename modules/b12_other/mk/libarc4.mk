obj-m := libarc4.o
libarc4-y := arc4.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-dlkm/lib/modules/libarc4.ko (vendor_dlkm), depends —.
# 1 объект arc4.o (lib/crypto/Makefile: obj-$(CONFIG_CRYPTO_LIB_ARC4) += libarc4.o;
# libarc4-y := arc4.o). Источник — Xiaomi_Kernel_OpenSource/lib/crypto/arc4.c.
# CONFIG_CRYPTO_LIB_ARC4=m в out/.config; в самом arc4.c CONFIG-веток нет.
# Экспорты стока: arc4_setkey, arc4_crypt (2); импортов нет.

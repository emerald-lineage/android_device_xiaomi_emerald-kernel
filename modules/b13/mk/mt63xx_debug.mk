obj-m := mt63xx-debug.o
include $(B13)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/mt63xx-debug.ko (vendor_ramdisk, 17784 Б,
# sha256 872cdf13…), modinfo name=mt63xx_debug, depends —, description
# "Debug driver for MediaTek MT63xx PMIC".
# 1 объект mt63xx-debug.c (BUILD.bazel define_mgk_ddk_ko mt63xx-debug: srcs
# mt63xx-debug.c, includes include). Имя .ko с дефисом (как в стоке);
# CONFIG-веток в mt63xx-debug.c нет. Экспортов у стока нет.

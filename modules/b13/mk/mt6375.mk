obj-m := mt6375.o
include $(B13)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/mt6375.ko (vendor_ramdisk, 27720 Б,
# sha256 72fdc6fc…), depends —, description "MT6375 Core I2C Drvier".
# 1 объект mt6375.c (BUILD.bazel define_mgk_ddk_ko mt6375: srcs mt6375.c,
# includes include). CONFIG-веток в mt6375.c нет; заголовок dt-bindings/mfd/mt6375.h
# берётся из $(DMP)/include. Экспортов у стока нет.

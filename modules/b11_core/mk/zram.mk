obj-m := zram.o
zram-y := zcomp.o zram_drv.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/zram.ko (../kernel_device_modules-6.12/drivers/misc/mediatek/zram/
# {zcomp,zram_drv}.c), depends zsmalloc. CONFIG_ZRAM_WRITEBACK=1 уже в mgk_defs
# (в стоке backing_dev/writeback/bd_stat), CONFIG_ZRAM_DEF_COMP="lzo-rle" — из out/.config.
# CONFIG_MIUI_ZRAM_MEMORY_TRACKING в mgk_defs/out/.config нет, но в стоке есть
# pages_life/bd_stat/origin_pages_max/wb_pages_max → задаём локально.
ccflags-y += -DCONFIG_MIUI_ZRAM_MEMORY_TRACKING=1

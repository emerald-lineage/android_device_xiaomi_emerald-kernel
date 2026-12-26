obj-m := mtk_printk_ctrl.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/include/mt-plat -I$(srctree)/kernel

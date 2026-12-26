obj-m := monitor_hang.o
monitor_hang-y := hang_detect.o hang_unwind.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/misc/mediatek/aee \
  -I$(DMP)/drivers/misc/mediatek/aee/mrdump \
  -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat \
  -I$(srctree)/arch/arm64/include \
  -I$(srctree)/kernel

obj-m := mrdump.o
mrdump-y := mboot_params.o mrdump_control.o mrdump_helper.o mrdump_mini.o mrdump_panic.o mrdump_arm64.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/misc/mediatek/aee \
  -I$(DMP)/drivers/misc/mediatek/aee/mrdump \
  -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat \
  -I$(DMP)/drivers/misc/mediatek/mmp \
  -I$(DMP)/drivers/misc/mediatek/log_store \
  -I$(DMP)/drivers/misc/mediatek/mtprof \
  -I$(DMP)/drivers/gpu/drm/mediatek/mediatek_v2 \
  -I$(srctree)/kernel \
  -I$(srctree)/drivers/android
KASAN_SANITIZE := n

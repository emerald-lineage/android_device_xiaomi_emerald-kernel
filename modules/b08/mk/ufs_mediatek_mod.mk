obj-m := ufs-mediatek-mod.o
ufs-mediatek-mod-y := ufs-mediatek.o ufs-mediatek-sysfs.o ufs-mediatek-mimic.o ufs-mediatek-mbrain.o \
  ufs-mediatek-btag.o ufs-mediatek-rpmb.o ufs-mediatek-ise-dummy.o \
  mi_ufs/core/mi_ufshcd.o mi_ufs/core/mi_ufs-sysfs.o mi_ufs/core/mi_ufs-mcq.o \
  mi_ufs/core/mi_ufs-debugfs.o mi_ufs/core/mi_ufs_bsg.o mi_ufs/core/mi_ufshcd-crypto.o \
  mi_ufs/host/mi_ufshcd-pltfrm.o \
  mi_ufs/feature/cld/hid.o mi_ufs/feature/cld/kioxia_cld.o mi_ufs/feature/cld/micron_cld.o \
  mi_ufs/feature/cld/samsung_cld.o mi_ufs/feature/cld/skhynixcld.o mi_ufs/feature/cld/ufscld.o \
  mi_ufs/feature/cld/ufscld_sysfs.o mi_ufs/feature/cld/ymtc_cld.o \
  mi_ufs/feature/ffu/ufsffu.o
ccflags-y := -I$(srctree)/drivers/scsi
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

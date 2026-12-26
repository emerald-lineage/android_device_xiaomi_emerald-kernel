obj-m := rpmb-mtk.o
include $(B15)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -D__CHECK_ENDIAN
ccflags-y += -I$(src) -I$(src)/drrpmb_gp/public
# BUILD.bazel copts: -I$(srctree)/drivers/ufs -I$(srctree)/drivers/mmc
# -I$(srctree)/drivers/mmc/host; Makefile добавляет пути DMP и
# tee/gud/<версия>/MobiCoreDriver/public (TRUSTONIC_TEE_VERSION=700 по
# drivers/tee/gud/BUILD.bazel; в mgk_defs CONFIG_TRUSTONIC_TEE_VERSION нет).
ccflags-y += -I$(DMP)/drivers/tee/gud/700/MobiCoreDriver/public \
  -I$(DMP)/drivers/tee/gud/700/MobiCoreDriver/public/GP \
  -I$(DMP)/drivers/ufs -I$(DMP)/drivers/ufs/vendor \
  -I$(srctree)/drivers/ufs \
  -I$(DMP)/drivers/mmc/host -I$(DMP)/drivers/mmc/core \
  -I$(srctree)/drivers/mmc -I$(srctree)/drivers/mmc/host -I$(srctree)/drivers/mmc/core
# Сток: stock-vramdisk/rpmb-mtk.ko (vendor_ramdisk, 92488 Б, sha256
# 1ccd7b67668ca6bf8a947752fc7eda26c6e03773ba0b904fc58829ac6c3728cf),
# depends mcDrvModule,ufs-mediatek-mod,rpmb, импортов 73, экспортов 1
# (mmc_rpmb_register, EXPORT_SYMBOL_GPL), modinfo name=rpmb_mtk,
# description "RPMB class", license GPL v2.
# Источник: MTK_kernel_device_modules/drivers/char/rpmb/rpmb-mtk.c +
# rpmb-mtk.h + drrpmb_gp/public/{dci.h,drrpmb_Api.h,drrpmb_gp_Api.h};
# BUILD.bazel define_mgk_ddk_ko rpmb-mtk: srcs [rpmb-mtk.c], hdrs [rpmb-mtk.h,
# drrpmb_gp/public/*.h], ko_deps [mcDrvModule, rpmb, ufs-mediatek-mod],
# local_defines [__CHECK_ENDIAN], copts ufs/mmc. 1 объект rpmb-mtk.o.
# Ветки активны по mgk_defs: CONFIG_TRUSTONIC_TEE_SUPPORT=1 (mc_* из
# mcDrvModule), CONFIG_DEVICE_MODULES_SCSI_UFS_MEDIATEK=1
# (ufs_mtk_rpmb_get_raw_dev из ufs-mediatek-mod),
# CONFIG_DEVICE_MODULES_MMC_MTK_PRO=1 (mmc_* из vmlinux/rpmb-mtk.h).
# rpmb_mtk_cmd_req — из rpmb (stock.symvers.all, провайдер rpmb).

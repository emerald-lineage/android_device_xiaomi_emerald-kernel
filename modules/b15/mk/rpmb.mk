obj-m := rpmb.o
rpmb-y := core.o
include $(B15)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -D__CHECK_ENDIAN
ccflags-y += -I$(src)
# Сток: stock-vramdisk/rpmb.ko (vendor_ramdisk, 28592 Б, sha256
# 538a4819b51a8efc71790181bf3d4f83facfd673369c533df7f8da69ea2b0299),
# depends —, импортов 24, экспортов 11 (rpmb_mtk_{dev_get,dev_put,cmd_seq,
# cmd_req,get_rw_size,dev_find_device,dev_get_by_type,dev_find_by_device,
# dev_register,dev_unregister}, rpmb_mtk_class), modinfo name=rpmb,
# author Intel Corporation, description "RPMB class", license GPL.
# Источник: MTK_kernel_device_modules/drivers/char/rpmb/core.c + rpmb-cdev.h
# (BUILD.bazel define_mgk_ddk_ko rpmb: srcs [core.c], hdrs [rpmb-cdev.h],
# includes [".", "drrpmb_gp/public"], local_defines [__CHECK_ENDIAN],
# conditional_srcs CONFIG_RPMB_INTF_DEV -> cdev.c). В стоке cdev.c не собран
# (символов rpmb_cdev_* нет, CONFIG_RPMB_INTF_DEV не задан) → 1 объект core.o.
# Заголовок <linux/rpmb.h> — common/include.

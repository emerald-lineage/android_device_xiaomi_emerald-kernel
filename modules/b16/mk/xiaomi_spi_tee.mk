obj-m := xiaomi_spi_tee.o
xiaomi_spi_tee-y := fp_driver.o fp_netlink.o fp_platform.o
include $(B16)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_FP_MTK_PLATFORM -DFP_POWER_REGULATOR
ccflags-y += -I$(src)
# Сток: stock-dlkm/lib/modules/xiaomi_spi_tee.ko (vendor_dlkm, 58984 Б, sha256
# acce385e975b45ab15158d7d8dad105d729396fbe4d80e023a70daa7959bba34),
# depends mtk_disp_notify,spi-mt65xx, импортов 67 (__versions), экспортов 0,
# modinfo name=xiaomi_spi_tee, author xiaomi, description "xiaomi Fingerprint
# driver", license GPL, alias xiaomi-fp, aliases of:N*T*Cxiaomi,xiaomi-fp,
# of:N*T*Cxiaomi,xiaomi-fpC*.
# Источник: MTK_kernel_device_modules/drivers/input/fingerprint/xiaomi_fp/
# {fp_driver.c,fp_netlink.c,fp_platform.c,fp_driver.h}; BUILD.bazel
# define_mgk_ddk_ko xiaomi_spi_tee: srcs [fp_driver.c, fp_netlink.c,
# fp_platform.c], hdrs glob **/*.h, local_defines [CONFIG_FP_MTK_PLATFORM],
# ko_deps [mtk_disp_notify, mtk_panel_ext, spi-mt65xx, tui-common,
# fp_power_ctrl], header_deps [mediatek_v2:ddk_public_headers,
# fp_power_ctrl:ddk_public_headers]. Makefile: xiaomi_spi_tee-objs :=
# fp_driver.o fp_netlink.o fp_platform.o, -DCONFIG_FP_MTK_PLATFORM.
# 3 объекта fp_driver.o fp_netlink.o fp_platform.o.
# -DCONFIG_FP_MTK_PLATFORM обязателен: spi_driver/probe(spi_device),
# spi_register_driver, mt_spi_{enable,disable}_master_clk (сток импортирует
# __spi_register_driver/driver_unregister и mt_spi_*).
# fp_driver.c сам определяет XIAOMI_DRM_INTERFACE_WA -> включает
# mtk_disp_notify.h (путь common.mk: -I$(DMP)/drivers/gpu/drm/mediatek/
# mediatek_v2) и зовёт mtk_disp_notifier_register/unregister
# (mtk_disp_notify.ko в stock.symvers.all); mt_spi_* экспортирует
# spi-mt65xx (stock.symvers.all) -> depends mtk_disp_notify,spi-mt65xx.
# fp_platform.c в снимке адаптирован под сток (direct-regulator ветка вместо
# внешнего fp_power_ctrl): include fp_power_ctrl.h убран, под
# -DFP_POWER_REGULATOR fp_parse_dts берёт vreg = regulator_get(dev, "vfp") с
# проверкой IS_ERR, fp_power_on делает regulator_set_voltage(vreg, 3000000,
# 3000000) + regulator_enable + regulator_get_voltage + pr_debug("power on
# regulator_value %d!!"), fp_power_off — regulator_disable +
# regulator_get_voltage + pr_debug("power off regulator_value %d!!").
# Это даёт 5 импортов стока: regulator_get, regulator_set_voltage,
# regulator_enable, regulator_get_voltage, regulator_disable (провайдер
# vmlinux, CRC в stock.symvers.all). Зависимость от fp_power_ctrl_on/off
# (нет в stock.symvers.all/stock-dlkm) удалена.
# CONFIG_COMPAT=y (out/.config) -> compat ioctl активен.
# CONFIG_BUILD_TARGET_TANZANITE в mgk_defs/out/.config не задан ->
# FP_POWER_GPIO выключен; FP_POWER_REGULATOR задаётся здесь флагом mk
# (напр. адаптация fs1815 в B15). Остаточные (сверх стока) импорты из
# module_param/kzalloc/kfree — __kmalloc_noprof, kfree,
# mem_alloc_profiling_key, param_ops_uint; все экспортируются vmlinux.

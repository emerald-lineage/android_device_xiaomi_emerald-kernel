obj-m := vdec-fmt.o
vdec-fmt-y := vdec_fmt_driver.o vdec_fmt_pm.o vdec_fmt_dmabuf.o vdec_fmt_sync.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-dlkm/vdec-fmt.ko (vendor_dlkm), путь
# ../kernel_device_modules-6.12/drivers/misc/mediatek/vdec_fmt/vdec_fmt_{driver,sync}.c,
# depends mtk-smi-dbg,mtk-cmdq-drv-ext,iommu_debug,mtk-icc-core.
# 4 объекта по Makefile/BUILD.bazel донора: vdec_fmt_driver.o, vdec_fmt_pm.o,
# vdec_fmt_dmabuf.o, vdec_fmt_sync.o. CONFIG_MTK_VDEC_FMT=1 — в mgk_defs;
# CONFIG_COMPAT=y — из out/.config; MTK_VDEC_FMT_DVT_VERIFICATION не задан.
# Include-пути (iommu_debug.h, mtk-interconnect.h, cmdq-util.h, smi.h,
# mmdvfs_v3.h, mtk-cmdq-ext.h) уже есть в common.mk.

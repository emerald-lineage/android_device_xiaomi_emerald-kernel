obj-m := mtk_qos.o
mtk_qos-y := mtk_qos_common.o mtk_qos_bound.o mtk_qos_sysfs.o mtk_qos_share.o \
  qos-v6893.o mtk_qos_scmi.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/sspm/v3 \
  -I$(DMP)/drivers/misc/mediatek/tinysys_scmi \
  -I$(DMP)/drivers/misc/mediatek/include -I$(DMP)/include/soc/mediatek
# local_defines из BUILD.bazel qos (mtk_qos_scmi.c -> get_scmi_tinysys_info и т.п.)
ccflags-y += -DMTK_SCMI

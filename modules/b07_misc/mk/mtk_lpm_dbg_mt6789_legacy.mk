obj-m := mtk-lpm-dbg-mt6789-legacy.o
mtk-lpm-dbg-mt6789-legacy-y := \
  modules/debug/k6789/dbg_fs.o modules/debug/k6789/dbg_init.o \
  modules/debug/k6789/dbg_power_gs.o modules/debug/k6789/dbg_spm_fs.o \
  modules/debug/k6789/lpm_logger.o modules/debug/k6789/lpm_trace_event.o \
  modules/debug/k6789/mtk_cg_array.o modules/debug/k6789/mtk_dcm_array.o \
  modules/debug/k6789/mtk_power_gs_6366_array.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/inc -I$(src)/inc/lpm_trace_event -I$(src)/platform \
  -I$(src)/mtk_lpm_fs -I$(src)/modules/include \
  -I$(src)/modules/debug -I$(src)/modules/debug/v1 \
  -I$(src)/modules/debug/k6789 -I$(src)/modules/debug/k6789/inc \
  -I$(DMP)/drivers/misc/mediatek/include
# local_defines из BUILD.bazel k6789: dbg_init.c без него не вызывает init-цепочку из module_init
ccflags-y += -DMTK_LPM_MODE_MODULE

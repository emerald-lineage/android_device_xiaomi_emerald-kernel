obj-m := fmradio_drv_mt6631_6635.o
fmradio_drv_mt6631_6635-y := core/fm_module.o core/fm_main.o core/fm_config.o core/fm_rds_parser.o \
  core/fm_patch.o core/fm_utils.o core/fm_link.o core/fm_eint.o core/fm_cmd.o core/fm_reg_utils.o \
  dummy.o chips/mt6631/pub/mt6631_fm_rds.o chips/mt6631/pub/mt6631_fm_lib.o \
  chips/mt6631/pub/mt6631_op_fm_lib.o chips/mt6635/pub/mt6635_fm_rds.o \
  chips/mt6635/pub/mt6635_fm_lib.o plat/legacy_wmt.o
ccflags-y += -I$(src)/inc -I$(src)/chips/mt6631/inc -I$(src)/chips/mt6635/inc -I$(src)/plat/inc
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DMTK_WCN_WMT_STP_EXP_SYMBOL_ABSTRACT -DWMT_IDC_SUPPORT=1 -DCFG_FM_CONNAC2=0

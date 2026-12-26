obj-m := mtk-ssc-dbg-v2.o
mtk-ssc-dbg-v2-y := debug/v2/ssc_dbg_v2.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)/inc -I$(src)/debug/v2 \
  -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat

obj-m := mtk_slbc.o
mtk_slbc-y := slbc.o
include $(B09)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat \
  -I$(DMP)/drivers/misc/mediatek/sspm \
  -I$(DMP)/drivers/misc/mediatek/sspm/v3 \
  -I$(DMP)/drivers/misc/mediatek/tinysys_scmi \
  -I$(DMP)/drivers/dma-buf/heaps -I$(srctree)/include

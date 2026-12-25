obj-m := btif_drv.o
btif_drv-y := common/mtk_btif.o common/mtk_btif_exp.o common/btif_dma_plat.o common/btif_plat.o
include $(B02)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)/common/inc -I$(src)/common/plat_inc
ccflags-y += -DBTIF_DBG_SUPPORT=0

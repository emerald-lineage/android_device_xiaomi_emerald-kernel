obj-m := mtk-mml.o
mtk-mml-y := DpTileScaler.o mtk-mml-aal.o mtk-mml-adaptor.o mtk-mml-buf.o mtk-mml-c3d.o \
  mtk-mml-chist.o mtk-mml-color.o mtk-mml-core.o mtk-mml-dbgtp.o mtk-mml-dle-adaptor.o \
  mtk-mml-dpc.o mtk-mml-driver.o mtk-mml-drm-adaptor.o mtk-mml-fg.o mtk-mml-fg-fw.o \
  mtk-mml-hdr.o mtk-mml-m2m-adaptor.o mtk-mml-merge.o mtk-mml-monitor.o mtk-mml-mutex.o \
  mtk-mml-pq-birsz.o mtk-mml-pq-birsz-fw.o mtk-mml-pq-core.o mtk-mml-pq-rdma.o \
  mtk-mml-rdma.o mtk-mml-rrot.o mtk-mml-rsz.o mtk-mml-rsz-fw.o mtk-mml-scmi.o \
  mtk-mml-sys.o mtk-mml-tcc.o mtk-mml-tdshp.o mtk-mml-tile.o mtk-mml-wdma.o \
  mtk-mml-wrot.o tile_core.o tile_mdp_func.o mtk-mml-mmp.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -DMML_STASH_SUPPORT=1 -DCONFIG_MTK_MML_LEGACY=1 -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3

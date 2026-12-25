obj-m := blocktag.o
blocktag-y := blocktag-core.o blocktag-mictx.o blocktag-earaio.o blocktag-ufs.o \
  blocktag-mmc.o blocktag-fuse-trace.o
include $(B02)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/ufs -I$(DMP)/drivers/mmc/host \
  -I$(srctree)/include/scsi -I$(srctree)/include/ufs -I$(srctree)/fs/fuse

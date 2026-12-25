obj-m := elliptic-ultrasound.o
elliptic-ultrasound-y := elliptic.o elliptic_mixer_controls.o elliptic_sysfs.o \
  io_modules/mtk/elliptic_data_mtk_io.o
include $(B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/io_modules/mtk

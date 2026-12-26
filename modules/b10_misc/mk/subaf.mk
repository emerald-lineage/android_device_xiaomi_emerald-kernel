obj-m := subaf.o
subaf-y := sub_lens.o \
  common/ad5820af/AD5820AF.o common/ad5823af/AD5823AF.o \
  common/ak7345af/AK7345AF.o common/ak7371af/AK7371AF.o \
  common/bu6424af/BU6424AF.o common/bu6429af/BU6429AF.o \
  common/dw9714af/DW9714AF.o common/dw9718af/DW9718AF.o \
  common/dw9814af/DW9814AF.o common/fm50af/FM50AF.o \
  common/lc898212af/LC898212AF.o common/lc898214af/LC898214AF.o \
  common/wv511aaf/WV511AAF.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/inc
# Стоковый subaf.ko содержит все 13 AF-драйверов tanzanite sub/common/* (AD5820AF,
# AD5823AF, AK7345AF, AK7371AF, BU6424AF, BU6429AF, DW9714AF, DW9718AF, DW9814AF,
# FM50AF, LC898212AF, LC898214AF, WV511AAF) + sub_lens.c; emerald510 своих sub-драйверов
# не имеет, патчи lens_info.h/lens_list.h не нужны (суффиксы _Sub совпадают со стоком).

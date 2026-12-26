obj-m := sub2af.o
sub2af-y := sub2_lens.o common/ak7371af/AK7371AF.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/inc
# Стоковый sub2af.ko: sub2_lens.c + AK7371AF (без суффикса _Sub, строки
# lens_actuator_sub2_af / mediatek,CAMERA_SUB_TWO_AF) — ровно tanzanite sub2/BUILD.bazel.
# В emerald510 каталога lens/vcm/proprietary/sub2 нет, emerald-драйверов в стоке нет;
# патчи lens_info.h/lens_list.h не нужны (донорские заголовки совпадают со стоком).

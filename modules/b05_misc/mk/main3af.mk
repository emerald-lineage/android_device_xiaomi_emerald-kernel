obj-m := main3af.o
main3af-y := main3_lens.o common/ak7371af/AK7371AF.o common/bu24253af/BU24253AF.o common/gt9772af/GT9772AF.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/inc

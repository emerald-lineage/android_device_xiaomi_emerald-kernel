obj-m := clkbuf.o
clkbuf-y := src/clkbuf-ctrl.o src/clkbuf-pmic.o src/srclken.o src/clkbuf-pmif.o \
  src/platform-hdlr.o src/clkbuf-debug.o src/dcxo-6357.o src/dcxo-6358.o \
  src/dcxo-6358-tb.o src/dcxo-6359p.o src/dcxo-6366.o src/dcxo-6366-tb.o \
  src/dcxo-6685.o src/dcxo-6685-tb.o src/dcxo-6687.o src/pmif-data-v1.o \
  src/src-data-v1.o src/src-data-v2.o src/src-data-v3.o
include $(B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/src

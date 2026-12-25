obj-m := aee_aed.o
aee_aed-y := aed-main.o aed-debug.o aee-common.o slog.o
include $(B02)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
ccflags-y += -I$(DMP)/drivers/misc/mediatek/aee/mrdump

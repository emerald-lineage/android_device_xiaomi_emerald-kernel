obj-m := mtk-scpsys-bringup.o
include $(B01)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)

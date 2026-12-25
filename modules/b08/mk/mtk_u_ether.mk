obj-m := mtk_u_ether.o
mtk_u_ether-y := u_ether.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)

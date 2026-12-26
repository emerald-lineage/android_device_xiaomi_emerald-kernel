obj-m := mtk_irtx_pwm.o
include $(B07)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/include -I$(DMP)/drivers/misc/mediatek/pwm/pwm_v2/include

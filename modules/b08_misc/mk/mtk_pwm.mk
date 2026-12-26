obj-m := mtk-pwm.o
mtk-pwm-y := mtk_pwm.o pwm_v2/mtk_pwm_hal.o
include $(B08)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/pwm/pwm_v2/include
# local_defines из BUILD.bazel pwm (MTK_PWM_TEST_ENABLED=0)
ccflags-y += -DMTK_PWM_TEST_ENABLED=0

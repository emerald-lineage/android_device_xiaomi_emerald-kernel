obj-m += fpsgo.o
fpsgo-y := fpsgo_main.o xgf_v8_ko_k612.o power_rl_k612.o
ccflags-y += -DCONFIG_MTK_FPSGO_V8=1 -DCONFIG_MTK_FPSGO_V3=1 -DCONFIG_MTK_POWER_RL_V2=1 \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/performance/fpsgo_v8

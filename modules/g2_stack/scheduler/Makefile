obj-m += scheduler.o
scheduler-y := eas/sched_main.o eas/sched_sys_common.o eas/eas_plus.o eas/rt.o \
  eas/shortcut/compress.o eas/shortcut/gather.o eas/balance.o eas/topology.o eas/eas_adpf.o \
  util/tsk_util.o common.o fair.o eas/core_pause.o eas/rotate.o eas/vip.o
ccflags-y += -Wall -Werror \
  -DCONFIG_MAX_NR_CPUS=8 -DCONFIG_MTK_CPUFREQ_SUGOV_EXT=1 -DCONFIG_MTK_SCHEDULER=1 \
  -DCONFIG_MTK_EAS=1 -DCONFIG_MTK_SCHED_UPDOWN_MIGRATE=1 -DCONFIG_MTK_NEWIDLE_BALANCE=1 -DCONFIG_MTK_THERMAL_AWARE_SCHEDULING=1 -DCONFIG_MTK_LEAKAGE_AWARE_TEMP=1 -DCONFIG_MTK_THERMAL_INTERFACE=1 -DCONFIG_MTK_OPP_CAP_INFO=1 -DCONFIG_NONLINEAR_FREQ_CTL=1 \
  -DCONFIG_MTK_OPP_MIN=1 -DCONFIG_METIS_MTK=1 -DCONFIG_MI_SCHED_MTK=1 -DCONFIG_MTK_CORE_PAUSE=1 \
  -DCONFIG_MTK_SCHED_BIG_TASK_ROTATE=1 -DCONFIG_MTK_SCHED_VIP_TASK=1 \
  -I/mnt/ssd/kernel-src/g2-stack/scheduler \
  -I$(srctree)/include \
  -I$(srctree)/kernel \
  -I$(DEVICE_MODULES_PATH)/include \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/sched \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/sched/eas \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/sched/sugov \
  -I$(DEVICE_MODULES_PATH)/drivers/thermal/mediatek \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include \
  -I$(DEVICE_MODULES_PATH)/drivers/cpufreq \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include/upower \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include/mt-plat \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/power_throttling

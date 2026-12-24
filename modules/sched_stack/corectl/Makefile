obj-m += mtk_core_ctl.o
mtk_core_ctl-y := core_ctl/core_ctl.o core_ctl/sched_avg.o
ccflags-y += -Wall -Werror \
  -DCONFIG_MAX_NR_CPUS=8 -DCONFIG_MTK_CPUFREQ_SUGOV_EXT=1 -DCONFIG_MTK_SCHEDULER=1 \
  -DCONFIG_MTK_EAS=1 -DCONFIG_MTK_SCHED_UPDOWN_MIGRATE=1 -DCONFIG_MTK_NEWIDLE_BALANCE=1 -DCONFIG_MTK_THERMAL_AWARE_SCHEDULING=1 -DCONFIG_MTK_LEAKAGE_AWARE_TEMP=1 -DCONFIG_MTK_THERMAL_INTERFACE=1 -DCONFIG_MTK_OPP_CAP_INFO=1 -DCONFIG_NONLINEAR_FREQ_CTL=1 \
  -DCONFIG_MTK_OPP_MIN=1 -DCONFIG_MTK_CORE_PAUSE=1 \
  -DCONFIG_MTK_SCHED_BIG_TASK_ROTATE=1 -DCONFIG_MTK_SCHED_VIP_TASK=1 \
  -I$(M) \
  -I$(M)/core_ctl \
  -I$(srctree)/include \
  -I$(srctree)/kernel \
  -I$(DEVICE_MODULES_PATH)/drivers/thermal/mediatek \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include \
  -I$(DEVICE_MODULES_PATH)/drivers/cpufreq \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include/upower \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/power_throttling \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include/mt-plat

obj-m += task_turbo.o
task_turbo-y := task_turbo_common.o task_turbo_ext.o
ccflags-y += -Wall -Werror \
  -DCONFIG_MAX_NR_CPUS=8 -DCONFIG_MTK_CPUFREQ_SUGOV_EXT=1 -DCONFIG_MTK_SCHEDULER=1 \
  -DCONFIG_MTK_EAS=1 -DCONFIG_MTK_SCHED_UPDOWN_MIGRATE=1 -DCONFIG_MTK_NEWIDLE_BALANCE=1 -DCONFIG_MTK_THERMAL_AWARE_SCHEDULING=1 -DCONFIG_MTK_LEAKAGE_AWARE_TEMP=1 -DCONFIG_MTK_THERMAL_INTERFACE=1 -DCONFIG_MTK_OPP_CAP_INFO=1 -DCONFIG_NONLINEAR_FREQ_CTL=1 \
  -DCONFIG_MTK_OPP_MIN=1 -DCONFIG_MTK_CORE_PAUSE=1 \
  -DCONFIG_MTK_SCHED_BIG_TASK_ROTATE=1 -DCONFIG_MTK_SCHED_VIP_TASK=1 \
  -include $(DEVICE_MODULES_PATH)/include/linux/soc/mediatek/mtk_sip_svc.h \
  -I$(M) \
  -I$(srctree) \
  -I$(srctree)/include \
  -I$(srctree)/kernel \
  -I$(DEVICE_MODULES_PATH)/include \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/sched \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/sched/eas \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/sched/sugov \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include/mt-plat \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/sda

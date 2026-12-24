obj-m += cpufreq_sugov_ext.o
cpufreq_sugov_ext-y := sugov/cpufreq_sugov_main.o sugov/nonlinear_opp_cap.o sugov/dsu_interface.o \
  sugov/sched_version_ctrl.o util/cpu_util.o common.o mtk_energy_model/v1/static_power.o
ccflags-y += -Wall -Werror \
  -DCONFIG_MAX_NR_CPUS=8 -DCONFIG_MTK_CPUFREQ_SUGOV_EXT=1 -DCONFIG_MTK_SCHEDULER=1 -DCONFIG_MTK_THERMAL_INTERFACE=1 \
  -DCONFIG_MTK_OPP_CAP_INFO=1 -DCONFIG_NONLINEAR_FREQ_CTL=1 \
  -DCONFIG_MTK_OPP_MIN=1 -DCONFIG_METIS_MTK=1 \
  -I$(srctree)/include \
  -I$(srctree)/kernel \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/sched \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/sched/sugov \
  -I$(DEVICE_MODULES_PATH)/drivers/thermal/mediatek \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include/upower \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include/mt-plat \
  -I$(DEVICE_MODULES_PATH)/drivers/cpufreq \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/power_throttling

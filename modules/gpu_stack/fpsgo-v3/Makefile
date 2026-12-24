obj-m += mtk_fpsgo_v3.o
mtk_fpsgo_v3-y := fpsgo_main.o base/src/fpsgo_base.o base/src/fpsgo_cpu_policy.o base/src/fpsgo_sysfs.o \
  composer/src/fps_composer.o composer/src/fpsgo_adpf.o \
  fbt/src/fbt_cpu.o fbt/src/fbt_cpu_ctrl.o fbt/src/fbt_cpu_ux.o fbt/src/mini_top.o fbt/src/xgf.o \
  fbt/platform/fbt_cpu_platform.o fstb/fstb.o
DEFS := -DCONFIG_MTK_FPSGO_V3=1 -DCONFIG_MTK_OPP_CAP_INFO=1 -DCONFIG_MAX_NR_CPUS=32 -DCONFIG_MTK_SCHEDULER=1 -DCONFIG_MTK_SCHED_VIP_TASK=1 \
  -DCONFIG_MTK_CPUFREQ_SUGOV_EXT=1 -DCONFIG_MTK_CM_MGR_LEGACY_V1=1 -DCONFIG_MTK_DVFSRC=1 \
  -DCONFIG_DEVICE_MODULES_DRM_MEDIATEK=1 -DCONFIG_MTK_GPU_SUPPORT=1 -DCONFIG_MTK_GPU_COMMON_DVFS_SUPPORT=1 \
   \
  -DCONFIG_MTK_THERMAL=1 -DCONFIG_MTK_TINYSYS_SSPM_SUPPORT=1 -DCONFIG_MTK_CM_MGR_LEGACY_V0=0
TOP := $(DEVICE_MODULES_PATH)/drivers/misc/mediatek
INC := -I$(DEVICE_MODULES_PATH)/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/drm/mediatek/mediatek_v2 \
  -I$(TOP)/performance/fpsgo_v3 \
  -I$(TOP)/performance/fpsgo_v3/mt-plat \
  -I$(TOP)/performance/fpsgo_v3/base/include \
  -I$(TOP)/performance/fpsgo_v3/composer/include \
  -I$(TOP)/performance/fpsgo_v3/fbt/include \
  -I$(TOP)/performance/fpsgo_v3/fbt/platform \
  -I$(TOP)/performance/fpsgo_v3/fstb \
  -I$(TOP)/performance/fpsgo_v3/fstb/include \
  -I$(TOP)/include \
  -I$(TOP)/include/mt-plat \
  -I$(TOP)/sched \
  -I$(TOP)/performance/include \
  -I$(TOP)/performance/perf_ioctl \
  -I$(TOP)/performance/powerhal_cpu_ctrl \
  -I$(TOP)/performance/game/kernel_core_ctrl \
  -I$(TOP)/base/power/include \
  -I$(TOP)/base/power/mt6789 \
  -I$(TOP)/cm_mgr \
  -I$(TOP)/video/include \
  -I$(TOP)/dfrc \
  -I$(TOP)/cache-auditor/cpuqos_v3 \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/ged/include \
  -I$(DEVICE_MODULES_PATH)/drivers/thermal/mediatek \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq/v2/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq/v2_legacy/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/mt-plat \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/performance \
  -I$(srctree)/kernel -I$(srctree)/kernel/trace \
  -Wno-unused-variable -Wno-unused-function -Wno-unused-but-set-variable -Wno-unused-label \
  -Wno-unused-const-variable -Wno-missing-field-initializers -Wno-implicit-int -Wno-implicit-function-declaration -Wno-error=return-type -Wno-error=implicit-int -Wno-error=implicit-function-declaration
ccflags-y += $(DEFS) $(INC)

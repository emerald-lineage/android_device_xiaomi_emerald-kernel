obj-m += ged.o
ged-y := src/ged.o src/ged_base.o src/ged_main.o src/ged_sysfs.o src/ged_hal.o src/ged_log.o \
  src/ged_bridge.o src/ged_monitor_3D_fence.o src/ged_notify_sw_vsync.o src/ged_hashtable.o \
  src/ged_thread.o src/ged_ge.o src/ged_dvfs.o src/ged_gpu_tuner.o src/ged_kpi.o src/ged_eb.o \
  src/ged_gpu_bm.o src/ged_gpu_slc.o src/ged_mali_event.o src/ged_gpu_memsys.o \
  src/ged_gpufreq_v2.o src/ged_dcs.o src/ged_debugFS.o src/ged_sync.o
DEFS := -DCONFIG_MTK_GPUFREQ_V2=1 -DMTK_GPUFREQ_V2 -DMTK_GED_KPI -DMET_USER_EVENT_SUPPORT \
  -DMTK_GPU_DVFS -DGED_DVFS_DEBUG_BUF -DMTK_GPU_BM_2 -DCONFIG_MTK_GPU_FW_IDLE=1 \
  -DCONFIG_MTK_GPU_APO_SUPPORT=1 -DCONFIG_MTK_GPU_POWER_ON_OFF_TEST=1 -DMTK_GPU_SLC_POLICY \
  -DMTK_GPU_MEMSYS_UTIL -DCONFIG_MTK_GPU_LEGACY=1 -DCONFIG_MTK_GPU_COMMON_DVFS_SUPPORT=1 -DENABLE_COMMON_DVFS -DENABLE_TIMER_BACKUP \
  -DCONFIG_MTK_TINYSYS_SSPM_SUPPORT=1 -DCONFIG_MTK_TINYSYS_GPUEB_SUPPORT=1 -DCONFIG_MTK_GPU_SUPPORT=1 \
  -DCONFIG_SYNC_FILE=1 -DCONFIG_DEBUG_FS=1 -DCONFIG_DEVICE_MODULES_DRM_MEDIATEK=1
INC := -I$(DEVICE_MODULES_PATH)/include \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/ged/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/ged/include/platform \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/hal \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/mt-plat \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/lcm/inc \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq/v1/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq/v2/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpufreq/v2_legacy/include \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/performance/fpsgo_v3 \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/drm/mediatek/mediatek_v2 \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpueb/include \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpueb \
  -I$(DEVICE_MODULES_PATH)/drivers/dma-buf/heaps \
  -I$(DEVICE_MODULES_PATH)/drivers/thermal/mediatek \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/cmdq/v3 \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/sspm \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/sspm/v2 \
  -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/qos \
  -I$(DEVICE_MODULES_PATH)/drivers/gpu/mediatek/gpu_bm \
  -Wno-unused-variable -Wno-unused-function -Wno-unused-but-set-variable -Wno-unused-label
ccflags-y += $(DEFS) $(INC)

include $(B15)/mgk_defs.mk
DMP := $(DEVICE_MODULES_PATH)
DEFS := $(MGK_DEFS)
INCS := -I$(DMP)/include \
  -I$(srctree)/drivers/regulator \
  -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat/mt6789/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat/mt6789/include/mach \
  -I$(DMP)/drivers/misc/mediatek/eccci \
  -I$(DMP)/drivers/misc/mediatek/eccci/inc \
  -I$(DMP)/drivers/misc/mediatek/audio_ipi/include \
  -I$(DMP)/drivers/misc/mediatek/adsp/include \
  -I$(DMP)/drivers/misc/mediatek/adsp \
  -I$(DMP)/drivers/misc/mediatek/scp/include \
  -I$(DMP)/drivers/misc/mediatek/scp/rv \
  -I$(DMP)/drivers/misc/mediatek/base/power/include \
  -I$(DMP)/drivers/misc/mediatek/elliptic \
  -I$(DMP)/drivers/misc/mediatek/slbc \
  -I$(DMP)/drivers/misc/mediatek/aee/aed \
  -I$(DMP)/drivers/misc/mediatek/vow/ver02 \
  -I$(DMP)/drivers/misc/mediatek/vow \
  -I$(DMP)/drivers/misc/xiaomi/miev \
  -I$(DMP)/drivers/misc/hq_typec/tcpc/inc \
  -I$(DMP)/drivers/gpu/drm/mediatek/mediatek_v2 \
  -I$(DMP)/drivers/gpu/mediatek/gpufreq/v2/include \
  -I$(DMP)/drivers/gpu/mediatek/gpufreq/v2_legacy/include \
  -I$(DMP)/drivers/power/supply/hq_chg/charger_policy \
  -I$(DMP)/drivers/power/supply/hq_chg/charger_class \
  -I$(DMP)/drivers/power/supply/hq_chg/common/include \
  -I$(DMP)/drivers/power/supply/hq_chg/include \
  -I$(DMP)/drivers/power/supply/hq_chg/tiny_battery_secrete \
  -I$(DMP)/drivers/power/supply/hq_chg/fuelgauge \
  -I$(DMP)/drivers/thermal/mediatek \
  -I$(DMP)/sound/soc/mediatek/common \
  -I$(DMP)/sound/soc/mediatek/audio_dsp \
  -I$(DMP)/sound/soc/mediatek/audio_scp \
  -I$(DMP)/sound/soc/mediatek/ultrasound/ultra_common \
  -I$(DMP)/sound/soc/mediatek/ultrasound/ultra_scp \
  -I$(DMP)/sound/soc/mediatek/vow \
  -I$(DMP)/sound/soc/codecs \
  -I$(DMP)/sound/soc/codecs/richtek \
  -I$(DMP)/sound/soc/codecs/switch \
  -I$(DMP)/sound/soc/codecs/tfa98xx/inc \
  -I$(DMP)/sound/soc/codecs/sipa \
  -I$(DMP)/sound/soc/codecs/fs18xx
WARN := -Wno-unused-but-set-parameter -Wno-dangling-else -Wno-unused-variable -Wno-unused-label \
  -Wno-uninitialized -Wno-shift-op-parentheses -Wno-format -Wno-format-insufficient-args \
  -Wno-unused-function -Wno-missing-braces -Wno-macro-redefined -Wno-frame-larger-than \
  -Wno-undefined-internal -Wno-implicit-function-declaration -Wno-switch \
  -Wno-misleading-indentation -Wno-int-conversion -Wno-visibility -Wno-c23-extensions \
  -Wno-implicit-fallthrough -Wno-compare-distinct-pointer-types -Wno-logical-op-parentheses \
  -Wno-error -Wno-address-of-packed-member -Wno-unused-result -Wno-enum-conversion \
  -Wno-pointer-sign -Wno-sizeof-pointer-memaccess -Wno-unused-const-variable
ccflags-y += -I$(DMP)/drivers/clk/mediatek -I$(DMP)/include/linux/soc/mediatek \
  -I$(DMP)/drivers/misc/mediatek/power_throttling -I$(DMP)/drivers/misc/mediatek/soc \
  -I$(srctree)/drivers/mmc/host -I$(srctree)/drivers/mmc/core \
  -I$(DMP)/drivers/char/rpmb \
  -I$(DMP)/drivers/misc/mediatek/mcupm/include \
  -I$(DMP)/drivers/misc/mediatek/blocktag \
  -I$(DMP)/drivers/ufs
ccflags-y += -I$(srctree)/drivers/usb/gadget -I$(srctree)/drivers/usb/gadget/function \
  -I$(srctree)/drivers/usb/gadget/udc -I$(srctree)/drivers/usb/core -I$(srctree)/drivers/usb/host \
  -I$(DMP)/drivers/misc/mediatek/rps \
  -I$(DMP)/drivers/misc/mediatek/include/spm \
  -I$(DMP)/drivers/misc/mediatek/usb/usb20 -I$(DMP)/drivers/misc/mediatek/usb/usb20/musb_main \
  -I$(DMP)/drivers/ufs/vendor \
  -I$(DMP)/drivers/ufs/mi_ufs/core -I$(DMP)/drivers/ufs/mi_ufs/host -I$(DMP)/drivers/ufs/mi_ufs/include \
  -I$(srctree)/drivers/devfreq -I$(srctree)/kernel -I$(srctree)/drivers/scsi -I$(srctree)/drivers/ufs/core
# B10 additions: IOMMU / interconnect / connectivity
ccflags-y += -I$(DMP)/drivers/iommu -I$(DMP)/drivers/iommu/arm/arm-smmu-v3 \
  -I$(DMP)/drivers/misc/mediatek/iommu \
  -I$(DMP)/drivers/misc/mediatek/smi \
  -I$(DMP)/drivers/interconnect \
  -I$(DMP)/drivers/misc/mediatek/mtk-interconnect \
  -I$(DMP)/drivers/misc/mediatek/qos \
  -I$(DMP)/drivers/misc/mediatek/vcp/include \
  -I$(DMP)/drivers/misc/mediatek/vcp/rv \
  -I$(DMP)/drivers/misc/mediatek/mm_monitor \
  -I$(DMP)/drivers/misc/mediatek/mmdvfs \
  -I$(DMP)/drivers/soc/mediatek \
  -I$(DMP)/drivers/misc/mediatek/connectivity/common \
  -I$(DMP)/drivers/misc/mediatek/connectivity/power_throttling \
  -I$(DMP)/drivers/misc/mediatek/clkbuf/src \
  -I$(DMP)/drivers/misc/mediatek/power_throttling \
  -I$(MKM)/connectivity/common/common_main/include \
  -I$(MKM)/connectivity/common/common_main/linux/include \
  -I$(MKM)/connectivity/common/common_main/core/include \
  -I$(MKM)/connectivity/common/common_main/platform/include \
  -I$(MKM)/connectivity/common/debug_utility \
  -I$(MKM)/connectivity/bt/mt66xx/include \
  -I$(MKM)/connectivity/bt/mt66xx/include/btif
# B11 additions: camera / mddp / connectivity / wlan
ccflags-y += -I$(DMP)/drivers/misc/mediatek/cameraisp/src/common \
  -I$(DMP)/drivers/misc/mediatek/cameraisp/src/isp_6s \
  -I$(DMP)/drivers/misc/mediatek/cameraisp/dip/isp_6s \
  -I$(DMP)/drivers/misc/mediatek/cameraisp/fdvt/5.1 \
  -I$(DMP)/drivers/misc/mediatek/mmp \
  -I$(DMP)/drivers/misc/mediatek/cam_timesync \
  -I$(DMP)/include/dt-bindings/memory \
  -I$(DMP)/drivers/misc/mediatek/mdp \
  -I$(DMP)/drivers/misc/mediatek/mdp/mt6789 \
  -I$(DMP)/drivers/misc/mediatek/cmdq/mailbox \
  -I$(DMP)/drivers/misc/mediatek/cmdq/v3 \
  -I$(DMP)/drivers/misc/mediatek/cmdq/v3/mt6789 \
  -I$(DMP)/drivers/misc/mediatek/m4u/mt6789 \
  -I$(DMP)/drivers/dma-buf/heaps \
  -I$(DMP)/drivers/staging/android/ion \
  -I$(DMP)/drivers/staging/android/ion/mtk \
  -I$(DMP)/drivers/misc/mediatek/performance/include \
  -I$(DMP)/drivers/misc/mediatek/pmic/include \
  -I$(DMP)/drivers/misc/mediatek/mddp/include \
  -I$(DMP)/drivers/misc/mediatek/btif/common/inc \
  -I$(DMP)/drivers/misc/mediatek/conn_md/include \
  -I$(DMP)/drivers/misc/mediatek/emi/submodule \
  -I$(DMP)/drivers/misc/mediatek/emi/mt6789 \
  -I$(DMP)/drivers/misc/mediatek/base/power/include/clkbuf_v1 \
  -I$(MKM)/connectivity/common
# B12 additions: cmdq / devapc / devmpu / imgsensor / mml / drm helper
ccflags-y += -I$(DMP)/drivers/devfreq \
  -I$(DMP)/drivers/gpu/drm/mediatek/mediatek_v2 \
  -I$(DMP)/drivers/gpu/drm/mediatek/dpc \
  -I$(DMP)/drivers/media/platform/mtk-vcodec \
  -I$(DMP)/drivers/misc/mediatek/mmdvfs \
  -I$(DMP)/drivers/misc/mediatek/mminfra \
  -I$(DMP)/drivers/misc/mediatek/tinysys_scmi \
  -I$(DMP)/drivers/misc/mediatek/iommu \
  -I$(DMP)/drivers/misc/mediatek/smi \
  -I$(DMP)/drivers/misc/mediatek/sda \
  -I$(DMP)/drivers/misc/mediatek/vcp/include \
  -I$(DMP)/drivers/misc/mediatek/vcp/rv \
  -I$(DMP)/drivers/misc/mediatek/geniezone/public \
  -I$(DMP)/drivers/misc/mediatek/geniezone/include \
  -I$(DMP)/drivers/iommu/arm/arm-smmu-v3 \
  -I$(DMP)/drivers/iommu \
  -I$(DMP)/drivers/misc/mediatek/imgsensor/inc \
  -I$(DMP)/drivers/misc/mediatek/ccu/inc \
  -I$(srctree)/drivers/i2c/busses \
  -I$(srctree)/drivers/thermal \
  -I$(DMP)/include/soc/mediatek \
  -I$(srctree)/drivers/gpu/drm
# B03 additions: eccci / ccmni / clkbuf / cpufreq_lite / cpuqos / elliptic / extcon
ccflags-y += -I$(DMP)/drivers/misc/mediatek/eccci \
  -I$(DMP)/drivers/misc/mediatek/eccci/inc \
  -I$(DMP)/drivers/misc/mediatek/eccci/hif \
  -I$(DMP)/drivers/misc/mediatek/eccci/fsm \
  -I$(DMP)/drivers/misc/mediatek/eccci/port \
  -I$(DMP)/drivers/misc/mediatek/eccci/udc \
  -I$(DMP)/drivers/misc/mediatek/eccci/udc/udc_lib_inc \
  -I$(DMP)/drivers/misc/mediatek/ccci_util \
  -I$(DMP)/drivers/misc/mediatek/cci_lite \
  -I$(DMP)/drivers/misc/mediatek/ccmni \
  -I$(DMP)/drivers/misc/mediatek/conn_md/include \
  -I$(DMP)/drivers/misc/mediatek/mdpm \
  -I$(DMP)/drivers/misc/mediatek/pbm \
  -I$(DMP)/drivers/misc/mediatek/slbc \
  -I$(DMP)/drivers/misc/mediatek/sda \
  -I$(DMP)/drivers/misc/mediatek/sched \
  -I$(DMP)/drivers/misc/mediatek/clkbuf/src \
  -I$(DMP)/drivers/misc/mediatek/cpufreq_lite \
  -I$(DMP)/drivers/misc/mediatek/cache-auditor \
  -I$(DMP)/drivers/misc/mediatek/cache-auditor/cpuqos_v3 \
  -I$(DMP)/drivers/misc/mediatek/elliptic \
  -I$(DMP)/drivers/misc/mediatek/elliptic/io_modules/mtk \
  -I$(DMP)/drivers/misc/mediatek/sensor/2.0/core \
  -I$(DMP)/drivers/misc/mediatek/sensor/2.0/sensorhub \
  -I$(DMP)/drivers/misc/mediatek/sensors-1.0/hwmon/include \
  -I$(DMP)/drivers/misc/mediatek/sensors-1.0/sensorHub/inc_v1 \
  -I$(DMP)/drivers/misc/mediatek/audio_ipi \
  -I$(DMP)/drivers/misc/mediatek/audio_ipi/include \
  -I$(DMP)/drivers/misc/hq_typec/tcpc/inc \
  -I$(DMP)/drivers/mfd \
  -I$(srctree)/kernel
# B04 additions: ffa / flashlight / geniezone / sensor core / hqsys misc
ccflags-y += -I$(DMP)/drivers/misc/mediatek/trusted_mem/ffa_v11 \
  -I$(DMP)/drivers/misc/mediatek/flashlight \
  -I$(DMP)/drivers/misc/mediatek/geniezone \
  -I$(DMP)/drivers/misc/mediatek/geniezone/gz-trusty \
  -I$(DMP)/drivers/misc/mediatek/geniezone/mtee_ut \
  -I$(DMP)/drivers/misc/mediatek/geniezone/mtee-kree \
  -I$(DMP)/drivers/misc/mediatek/trusted_mem/public \
  -I$(DMP)/drivers/misc/mediatek/trusted_mem/ssmr \
  -I$(DMP)/drivers/misc/mediatek/trusted_mem/ssheap \
  -I$(DMP)/drivers/misc/mediatek/memory-ssmr \
  -I$(DMP)/drivers/misc/hqsysfs
# B05 additions: hqsys pcba/hqsysfs, iorap2, sda irq_dbg, v4l2 lm3643
ccflags-y += -I$(DMP)/drivers/misc/mediatek/sda/include
# B08 additions: lpm_plat_v1, md_power_throttling, mdpm, mm_monitor, mmdebug
ccflags-y += -I$(DMP)/drivers/misc/mediatek/mmdebug \
  -I$(DMP)/drivers/misc/mediatek/mdpm \
  -I$(DMP)/drivers/misc/mediatek/pbm \
  -I$(DMP)/drivers/misc/mediatek/sched/core_ctl \
  -I$(DMP)/drivers/gpu/mediatek/gpufreq

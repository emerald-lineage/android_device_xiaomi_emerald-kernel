include /mnt/ssd/kernel-src/display-stack/mgk_defs.mk
DMP := $(DEVICE_MODULES_PATH)
DEFS := -DCONFIG_MI_DISP=1 -DCONFIG_MI_DISP_DEBUGFS=1 -DCONFIG_MI_DISP_SYSFS=1 \
  -DCONFIG_MI_DISP_PROCFS=1 -DCONFIG_MI_DISP_BRIGTHNESS_CLONE_COOLER=1 \
  -DCONFIG_MI_DISP_NOTIFIER=1 -DCONFIG_MI_DISP_LOG=1 -DCONFIG_MI_DISP_FOD_SYNC=1 \
  -DCONFIG_MI_DISP_LHBM=1 -DCONFIG_MI_DISP_VDO_AOD=1 \
  -DDCONFIG_MI_DISP=1 -DDCONFIG_MI_DISP_DEBUGFS=1 -DDCONFIG_MI_DISP_SYSFS=1 \
  -DDCONFIG_MI_DISP_PROCFS=1 -DDCONFIG_MI_DISP_BRIGTHNESS_CLONE_COOLER=1 \
  -DDCONFIG_MI_DISP_NOTIFIER=1 -DDCONFIG_MI_DISP_LOG=1 -DDCONFIG_MI_DISP_FOD_SYNC=1 \
  -DDCONFIG_MI_DISP_LHBM=1 -DDCONFIG_MI_DISP_VDO_AOD=1 \
  -DDRM_PARTIAL_UPDATE=1 -DDISP_STASH_ENABLE=1 -DDISP_MDP_COLOR_ON=1 \
  -DCONFIG_MTK_CMDQ_MBOX_EXT=1 -DCONFIG_INTERCONNECT_MTK_MMQOS_COMMON=1 -DCONFIG_DEVICE_MODULES_DRM_MEDIATEK=1 -DCONFIG_MTK_SMI=1 -DCONFIG_DEVICE_MODULES_MTK_SMI=1 -DCONFIG_MMPROFILE=1 -DCONFIG_MTK_AEE_FEATURE=1 -DCONFIG_MTK_AEE_IPANIC=1 -DCONFIG_MTK_ROUND_CORNER_SUPPORT=1 -DCONFIG_MI_ESD_SUPPORT=1
INCS := -I$(DMP)/include \
  -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat \
  -I$(DMP)/drivers/misc/mediatek/include/mt-plat/mt6789/include/mach \
  -I$(DMP)/drivers/gpu/drm/mediatek/mediatek_v2/v1 \
  -I$(DMP)/drivers/gpu/drm/mediatek/mediatek_v2/v1/mtk_corner_pattern \
  -I$(DMP)/drivers/gpu/drm/mediatek/mediatek_v2/v1/mi_disp \
  -I$(DMP)/drivers/gpu/drm/mediatek/mediatek_v2 \
  -I$(DMP)/drivers/gpu/drm/mediatek \
  -I$(DMP)/drivers/gpu/drm/panel/include \
  -I$(DMP)/drivers/misc/mediatek/dramc/mt6789 \
  -I$(DMP)/drivers/misc/mediatek/smi \
  -I$(DMP)/drivers/misc/mediatek/mminfra \
  -I$(DMP)/drivers/misc/mediatek/mmp \
  -I$(DMP)/drivers/misc/mediatek/spi_slave_drv \
  -I$(DMP)/drivers/misc/mediatek/cmdq/bridge \
  -I$(DMP)/drivers/misc/mediatek/cmdq/mailbox \
  -I$(DMP)/drivers/misc/mediatek/cmdq \
  -I$(DMP)/drivers/misc/mediatek/clkbuf/src \
  -I$(DMP)/drivers/misc/mediatek/base/power/include \
  -I$(DMP)/drivers/misc/mediatek/mmdvfs \
  -I$(DMP)/drivers/misc/mediatek/pmic \
  -I$(DMP)/drivers/misc/mediatek/leds \
  -I$(DMP)/drivers/misc/mediatek/leds/mt6789 \
  -I$(DMP)/drivers/misc/mediatek/iommu \
  -I$(DMP)/drivers/interconnect/mediatek \
  -I$(DMP)/drivers/interconnect \
  -I$(DMP)/drivers/misc/mediatek/mtk-interconnect \
  -I$(DMP)/drivers/misc/mediatek/slbc \
  -I$(DMP)/drivers/misc/mediatek/tinysys_scmi \
  -I$(DMP)/drivers/misc/mediatek/vcp/rv \
  -I$(DMP)/drivers/misc/mediatek/vcp/include \
  -I$(DMP)/drivers/misc/mediatek/scp/include \
  -I$(DMP)/drivers/misc/mediatek/sda \
  -I$(DMP)/drivers/misc/mediatek/sda/include \
  -I$(DMP)/drivers/misc/mediatek/mme \
  -I$(DMP)/drivers/iommu \
  -I$(DMP)/drivers/iommu/arm/arm-smmu-v3 \
  -I$(DMP)/drivers/devfreq \
  -I$(DMP)/drivers/dma-buf/heaps \
  -I$(DMP)/drivers/clk/mediatek \
  -I$(DMP)/drivers/gpu/drm/mediatek/mml \
  -I$(DMP)/drivers/gpu/drm/mediatek/dpc \
  -I$(DMP)/sound/soc/mediatek/common \
  -I$(srctree)/drivers/gpu/drm \
  -I$(srctree)/drivers/gpu/drm/display \
  -I$(srctree)/drivers/gpu/drm/mediatek \
  -I$(srctree)/drivers/thermal \
  -I$(srctree)/drivers/power/supply
WARN := -Wno-unused-but-set-parameter -Wno-dangling-else -Wno-unused-variable -Wno-unused-label \
  -Wno-uninitialized -Wno-shift-op-parentheses -Wno-format -Wno-format-insufficient-args \
  -Wno-unused-function -Wno-missing-braces -Wno-macro-redefined -Wno-frame-larger-than \
  -Wno-undefined-internal -Wno-implicit-function-declaration -Wno-switch \
  -Wno-misleading-indentation -Wno-int-conversion -Wno-visibility -Wno-c23-extensions \
  -Wno-implicit-fallthrough -Wno-compare-distinct-pointer-types -Wno-logical-op-parentheses \
  -Wno-error

DEFS += $(MGK_DEFS)

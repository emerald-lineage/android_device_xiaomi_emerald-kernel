obj-m := mdp_drv_mt6789.o
mdp_drv_mt6789-y := mdp_mt6789.o cmdq_device.o cmdq_helper_ext.o cmdq_mmp.o cmdq_prof.o cmdq_record.o cmdq_subsys_common.o cmdq_virtual.o mdp_common.o mdp_dpc.o mdp_driver.o mdp_event_common.o mdp_fence.o mdp_ioctl_ex.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/cmdq
ccflags-y += -DMET_USER_EVENT_SUPPORT -DCMDQ_AEE_READY -DCMDQ_MDP_COLOR -DMML_STASH_SUPPORT -DCMDQ_SECURE_PATH_SUPPORT -DCMDQ_LARGE_MAX_FIRSTERROR_BUFFER
# Stock 305 has ARM_SMMU_V3 off (mgk_defs.mk of the wave sets it on): this enables
# the dmabuf_to_sec_id/tmem_type branch in cmdq_mdp_init_secure_id and folds
# smmu_v3_enabled() to false (no of_find_compatible_node import).
ccflags-y += -UCONFIG_DEVICE_MODULES_ARM_SMMU_V3

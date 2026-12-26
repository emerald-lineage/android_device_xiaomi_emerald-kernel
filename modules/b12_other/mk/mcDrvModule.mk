obj-m := mcDrvModule.o
mcDrvModule-y := \
	admin.o \
	client.o \
	clientlib.o \
	clock.o \
	fastcall.o \
	ffa_dummy.o \
	iwp.o \
	logging.o \
	main.o \
	mcp.o \
	mmu.o \
	nq.o \
	protocol.o \
	protocol_be.o \
	protocol_fe.o \
	session.o \
	teeclientapi.o \
	user.o \
	vlx_be.o \
	vlx_common.o \
	vlx_fe.o \
	xen_be.o \
	xen_common.o \
	xen_fe.o \
	raite_be.o \
	raite_common.o \
	raite_fe.o
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DNDEBUG -Wno-declaration-after-statement -DMTK_ADAPTED
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/misc/mediatek/trusted_mem
# Сток: stock-vramdisk/mcDrvModule.ko (vendor_ramdisk, 330392 Б,
# sha256 e2e7610c…), depends —, alias mcd/mobicore, import_ns DMA_BUF,
# 24 экспорта (mc_* 12, teec_* 10, tt_ffa_memory_{lend,reclaim}).
# Путь стока: ../kernel_device_modules-6.12/drivers/tee/gud/700/MobiCoreDriver.
# Донор Makefile: obj-$(CONFIG_TRUSTONIC_TEE_SUPPORT) += mcDrvModule.o,
# 27 объектов; второй модуль mcDrvModule-ffa.o (с ffa.o вместо ffa_dummy.o)
# не собираем — сток без arm_ffa-импортов, т.е. собран вариант ffa_dummy.o.
# ffa.c в снимок скопирован, но в сборку не входит (нужен ffa_v11/arm_ffa.h).
# Флаги донора: -DNDEBUG -Wno-declaration-after-statement -DMTK_ADAPTED,
# -I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/trusted_mem, -I$(src)
# (GUD_ROOT_FOLDER/MobiCoreDriver; локальные mci/*, public/*, public/GP/*).
# $(KBUILD_CFLAGS_TRUSTONIC) в дереве не определён; -DCONFIG_TRUSTONIC_TEE_DEBUG
# не задан; VLM_VDRIVERS/Xen/VLX/RAITE-ветки (CONFIG_VLX_HYP, CONFIG_RAITE_HYP,
# CONFIG_XEN, MC_XEN_FEBE) выключены. CONFIG_ARM_FFA_TRANSPORT=1 из mgk_defs
# включает MC_FFA_FASTCALL (platform.h), но собирается ffa_dummy.o (без FFA).
# CONFIG_ION не задан (только CONFIG_DMA_SHARED_BUFFER=y из out/.config).

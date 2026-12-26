obj-m := tinysys-scmi.o
tinysys-scmi-y := tinysys-scmi-drv.o tinysys.o
# ВАЖНО: -I$(srctree)/drivers/firmware/arm_scmi ДО common.mk — иначе <common.h>
# из tinysys.c находит drivers/misc/mediatek/sched/common.h (и
# trusted_mem/ffa_v11/common.h из common.mk) вместо arm_scmi/common.h, где
# определены struct scmi_xfer / struct scmi_protocol_handle (через protocols.h).
ccflags-y += -I$(srctree)/drivers/firmware/arm_scmi
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# BUILD/Makefile донора: local_defines TINYSYS_SCMI_DEBUG (в стоке есть
# tinysys_scmi_debug_show, "tinysys scmi debug ret fail", "scmi %s: %d, %x ...");
# CONFIG_MTK_TINYSYS_SCMI=1 уже в mgk_defs. Сток: vendor_ramdisk/tinysys-scmi.ko,
# depends —, 6 экспортов scmi_tinysys_*.
ccflags-y += -DTINYSYS_SCMI_DEBUG

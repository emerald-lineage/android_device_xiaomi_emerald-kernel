obj-m := sspm_v3.o
sspm_v3-y := sspm_helper.o sspm_logger_impl.o sspm_plt.o sspm_reservedmem.o \
  sspm_sysfs.o sspm_timesync.o
include $(B10)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(DMP)/drivers/misc/mediatek/tinysys_scmi \
  -I$(DMP)/drivers/misc/mediatek/include
# Стоковый sspm_v3.ko содержит логгер (sspm_logger_init/sspm_log_read и строки
# "SSPM: Can't get logger ..."): CONFIG_MTK_TINYSYS_SSPM_LOGGER_SUPPORT в стоке включён,
# в mgk_defs.mk его нет → задаём локально. CONFIG_OF_RESERVED_MEM=y из out/.config
# (sspm_reservedmem.c, экспорт sspm_reserve_mem_*/sspm_sbuf_get), SSPM_V3=1 в mgk_defs.
ccflags-y += -DCONFIG_MTK_TINYSYS_SSPM_LOGGER_SUPPORT=1

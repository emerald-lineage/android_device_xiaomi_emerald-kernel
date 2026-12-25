obj-m := atf_logger.o
atf_logger-y := atf_log.o tfa_debug.o
include $(B02)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)

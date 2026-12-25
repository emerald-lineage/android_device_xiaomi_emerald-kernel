obj-m := kfifo_buf.o
include $(B04)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCONFIG_IIO_KFIFO_BUF=1

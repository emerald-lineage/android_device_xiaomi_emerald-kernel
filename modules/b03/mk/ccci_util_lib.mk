obj-m := ccci_util_lib.o
ccci_util_lib-y := ccci_util_lib_fo.o ccci_util_lib_load_img.o ccci_util_lib_sys.o \
  ccci_private_log.o ccci_util_lib_main.o ccci_util_ld_md_errno.o ccci_util_broadcast.o \
  ccci_util_pin_broadcast.o ccci_util_sib.o ccci_util_lib_reserved_mem.o \
  ccci_util_md_rat.o ccci_util_boot_args.o ccci_util_img_parsing.o ccci_util_md_mem.o
include $(B03)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -DCCCI_KMODULE_ENABLE
ccflags-y += -I$(src)

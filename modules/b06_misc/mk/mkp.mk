obj-m := mkp.o
mkp-y := mkp_main.o policy.o mkp_hvc.o mkp_api.o ksym.o mkp_demo.o mkp_rbtree.o helper.o mkp_module.o ext/mkp_pcpu.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(srctree)/drivers/android -I$(srctree)/arch/arm/include \
  -I$(srctree)/security/selinux/include \
  -I$(DMP)/drivers/misc/mediatek/geniezone/public \
  -I$(DMP)/drivers/misc/mediatek/mkp \
  -I$(DMP)/drivers/misc/mediatek/aee/mrdump
ccflags-y += -DDEMO_MKP -DDEBUG_MKP_ENABLED -Wno-unused-but-set-variable

obj-m := mmprofile.o
mmprofile-y := src/mmprofile.o
include $(B06)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)

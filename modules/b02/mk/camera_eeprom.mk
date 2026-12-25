obj-m := camera_eeprom.o
camera_eeprom-y := common/v2/eeprom_driver.o common/v2/eeprom_i2c_common_driver.o \
  common/v2/eeprom_utils.o custom/eeprom_i2c_custom_driver.o custom/cam_cal_list.o
include $(B02)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/common/v2 -I$(src)/custom
ccflags-y += -I$(DMP)/drivers/misc/mediatek/cam_cal/inc
ccflags-y := -I$(src)/inc $(ccflags-y)

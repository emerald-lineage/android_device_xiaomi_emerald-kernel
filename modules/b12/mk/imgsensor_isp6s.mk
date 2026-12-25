obj-m := imgsensor_isp6s.o
imgsensor_isp6s-y := \
  common/v1_1/imgsensor.o common/v1_1/imgsensor_hw.o common/v1_1/imgsensor_i2c.o \
  common/v1_1/imgsensor_legacy.o common/v1_1/imgsensor_proc.o common/v1_1/imgsensor_pwr_seq.o \
  common/v1_1/imgsensor_sensor_list.o common/v1_1/seninf_clk.o common/v1_1/seninf.o \
  common/v1_1/n3d_fsync/n3d.o common/v1_1/n3d_fsync/n3d_clk.o common/v1_1/n3d_fsync/n3d_hw.o \
  common/v1_1/n3d_fsync/vsync_recorder.o common/v1_1/n3d_fsync/frame-sync/frame_sync.o \
  common/v1_1/n3d_fsync/frame-sync/frame_sync_algo.o common/v1_1/n3d_fsync/frame-sync/frame_monitor.o \
  common/v1_1/camera_hw/imgsensor_cfg_table.o common/v1_1/camera_hw/gpio/gpio.o \
  common/v1_1/camera_hw/mclk/mclk.o common/v1_1/camera_hw/regulator/regulator.o \
  common/v1_1/camera_hw/smartldo/smartldo.o \
  isp6s/seninf/seninf_impl.o \
  common/v1_1/gc16b3_aac_front_mipi_raw/gc16b3_aac_front_mipiraw_Sensor.o \
  common/v1_1/gc16b3_ofilm_front_mipi_raw/gc16b3_ofilm_front_mipiraw_Sensor.o \
  common/v1_1/ov02b10_aac_macro_mipi_raw/ov02b10_aac_mipi_raw_Sensor.o \
  common/v1_1/ov02b10_truly_macro_mipi_raw/ov02b10_truly_mipi_raw_Sensor.o \
  common/v1_1/ov08d10_aac_ultra_mipi_raw/ov08d10_aac_ultra_mipi_raw_Sensor.o \
  common/v1_1/ov08d10_ofilm_ultra_mipi_raw/ov08d10_ofilm_ultra_mipi_raw_Sensor.o \
  common/v1_1/ov16a1q_aac_front_mipi_raw/ov16a1q_aac_front_mipiraw_Sensor.o \
  common/v1_1/ov16a1q_ofilm_front_mipi_raw/ov16a1q_ofilm_front_mipiraw_Sensor.o \
  common/v1_1/ov64b40_sunny_main_mipi_raw/ov64b40_sunny_main_mipi_raw_Sensor.o \
  common/v1_1/s5khp3_ofilm_main_mipi_raw/s5khp3_ofilm_main_mipi_raw.o \
  common/v1_1/s5khp3_samsung_main_mipi_raw/s5khp3_samsung_main_mipi_raw.o \
  common/v1_1/s5khpx_sunny_main_mipi_raw/s5khpxsunnymainmipiraw_Sensor.o
ccflags-y += -I$(src)/inc -I$(src) -I$(src)/common/v1_1 \
  -I$(src)/common/v1_1/camera_hw -I$(src)/common/v1_1/n3d_fsync \
  -I$(src)/isp6s/camera_hw -I$(src)/isp6s/seninf
include $(B12)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -Wno-strict-prototypes -Wno-old-style-definition
ccflags-y += -UCONFIG_MTK_CCU -UCONFIG_MTK_CCU_RPROC
ccflags-y += -DCONFIG_CUSTOM_SMARTLDO=1 -DCONFIG_BUILD_TARGET_TANZANITE=1 \
  -DNO_I2C_MTK -DNO_CLK_METER -DSENINF_USE_RPM -DDFS_CTRL_BY_OPP -DSENINF_N3D_SUPPORT \
  -DGC16B3_AAC_FRONT_MIPI_RAW -DGC16B3_OFILM_FRONT_MIPI_RAW \
  -DOV02B10_AAC_MACRO_MIPI_RAW -DOV02B10_TRULY_MACRO_MIPI_RAW \
  -DOV08D10_AAC_ULTRA_MIPI_RAW -DOV08D10_OFILM_ULTRA_MIPI_RAW \
  -DOV16A1Q_AAC_FRONT_MIPI_RAW -DOV16A1Q_OFILM_FRONT_MIPI_RAW \
  -DOV64B40_SUNNY_MAIN_MIPI_RAW -DS5KHP3_OFILM_MAIN_MIPI_RAW \
  -DS5KHP3_SAMSUNG_MAIN_MIPI_RAW -DS5KHPX_SUNNY_MAIN_MIPI_RAW

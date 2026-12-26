obj-m := snd-soc-fs1815.o
snd-soc-fs1815-y := fsm_core.o fs1815.o fsm_i2c.o
include $(B15)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-dlkm/lib/modules/snd-soc-fs1815.ko (vendor_dlkm, 107080 Б,
# sha256 1b53b83fa7478c18e879dab080291b2a76f9a1b418bdc8fe05aab8aadf301f4a),
# depends —, импортов 58, экспортов 7 (exfsm_i2c_probe, exfsm_i2c_remove,
# fsm_add_card_controls, fsm_add_codec_controls, fsm_get_config,
# fsm_speaker_off, fsm_speaker_onn), modinfo name=snd_soc_fs1815, author
# FourSemi SW <support@foursemi.com>, description "FourSemi Smart PA Driver",
# version v4.0.9.3, license GPL, aliases foursemi:fs16xx,
# of:N*T*Cfoursemi,{fs16xx,fs1815}, i2c:{fs16xx,fs1815}.
# Источник: emerald510 kernel/sound/soc/codecs/fs1815 (Makefile:
# snd-soc-fs1815-objs := fsm_core.o fs1815.o fsm_i2c.o; fsm_i2c.c включает
# fsm_firmware.c/fsm_misc.c/fsm_sysfs.c). Снимок в src/emerald510/... с
# адаптацией под 6.12: FW_ACTION_HOTPLUG→true (fsm_firmware.c), probe/remove
# i2c под 6.12 (fsm_i2c.c), devm_gpio_request_one/devm_gpio_free →
# gpio_request_one/gpio_free, убраны shipmode-notifier (импорты
# shipmode_*_client нет в стоке) и экспорт fsm_speaker_shutdown (в стоке 7
# экспортов). CONFIG_FSM_MISC/FIRMWARE/I2C/SYSFS/FS1815 определены в
# fsm-dev.h под __KERNEL__; CONFIG_FSM_REGMAP/REGULATOR/CODEC/NONDSP не
# заданы (как в стоке). CONFIG_OF=y, CONFIG_COMPAT=y, CONFIG_PM_SLEEP=y,
# CONFIG_PM=y (out/.config). Заголовки <sound/soc.h>/<sound/control.h> из
# common/include.

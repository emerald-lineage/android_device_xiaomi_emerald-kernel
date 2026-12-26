obj-m := rfkill.o
rfkill-y := core.o
include $(B11)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток stock-dlkm/rfkill.ko (net/rfkill/core.c, depends —): CONFIG_RFKILL_LEDS=1
# из out/.config (в стоке led_trigger_*), CONFIG_RFKILL_INPUT не задан (в стоке
# нет input.c/master_switch_mode), поэтому только core.o. Исходник совпадает
# с common/net/rfkill/core.c.

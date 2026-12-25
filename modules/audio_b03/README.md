# audio_b03 — волна B03: 12 audio-модулей из исходников (25.12)

Замена закрытых audio-модулей стока 305 сборкой из открытых исходников: tanzanite-w-oss
(`MTK_kernel_device_modules aca9354`, 6.12) и emerald510 (`kernel/sound/soc/codecs/awinic`,
5.10 для `snd-soc-aw87xxx`). 11 модулей идут в `vendor_dlkm/`, `mtk-afe-external` — в
`vendor_ramdisk/` (пакуется сборкой). Стоковые `.ko` для сверки — `stock-dlkm/lib/modules` и
`stock-vramdisk`.

## Состав

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod |
|---|---|---|---|---|
| `mt6789-mt6366` | vendor_dlkm | tanzanite `sound/soc/mediatek/mt6789/mt6789-mt6366.c` | 55928 / `4b6595bae8f5c1d6f0b5ca41a46ddb9e8caecd41451c48ada0bd560aba8e0e77` | OK: 40/40 имп., kCFI 12/12, 0 эксп. |
| `mtk-afe-external` | vendor_ramdisk | tanzanite `sound/soc/mediatek/common/mtk-afe-external.c` | 22240 / `303c748c5db4db2f93485cd8349f98930d1403e6bcbc70ef94ab8a1a372880e6` | OK: 7/7, kCFI 17/17, эксп. 18/18 |
| `mtk-btcvsd` | vendor_dlkm | tanzanite `.../common/mtk-btcvsd.c` (копия MTK, не Xiaomi) | 47696 / `b17b4053046bcbcab7a23dac610a3c58df14ed0b3a2fc8db5b4a96dbb29ddea2` | OK: 48/48, kCFI 31/31 (1 opcode-diff), 0 эксп. |
| `mtk-scp-audiocommon` | vendor_dlkm | tanzanite `sound/soc/mediatek/audio_scp/*.c` (5) | 74288 / `ab31a5f648db3adf7e5bd5f80d4d1033c189bda6676e46ce494d83e15f06be92` | OK: 66/66, kCFI 50/50, эксп. 12/12 |
| `mtk-scp-ultra` | vendor_dlkm | tanzanite `.../ultrasound/ultra_common/mtk-scp-ultra.c` | 17368 / `d18dfd0a1487b7aec15e9095df9755a8ee571b1b9c023b64032fe8d85ca96331` | OK: 6/6, kCFI 7/7, эксп. 5/5 (3 CRC пропатчено) |
| `mtk-scp-vow` | vendor_dlkm | tanzanite `sound/soc/mediatek/vow/mtk-scp-vow.c` | 13768 / `bd09480be1afd143664ea51463ec81e921530adcaca3a9981421560cd1c74e43` | OK: 8/8, kCFI 5/5, 0 эксп. |
| `mtk-sp-spk-amp` | vendor_dlkm | tanzanite `.../common/mtk-sp-spk-amp.c` | 25400 / `3aa5dedd351b96037fd5539f6fa35e3b5d738e66aca1dd49fa35fc9ab8d33812` | OK: 12/12, kCFI 14/14, эксп. 9/9 (1 CRC) |
| `richtek_spm_cls` | vendor_dlkm | tanzanite `sound/soc/codecs/richtek/richtek_spm_cls.c` | 30736 / `cd8b4c30b420057f3a61048e77ff1e44212af7767d43f54d7ac4489e2feb4e2d` | OK: 24/24, kCFI 18/18, эксп. 6/6 (5 CRC) |
| `snd-soc-audiodsp-common` | vendor_dlkm | tanzanite `sound/soc/mediatek/audio_dsp` (6 .c, без `*-auto.c`) | 218200 / `3d8232ec9995d3ae14a42261a1a6a09c3458a3bf0d9dbe348d0655fc465b7168` | OK: 98/98, kCFI 183/183, эксп. 39/39 (9 CRC) |
| `snd-soc-aw87xxx` | vendor_dlkm | emerald510 `sound/soc/codecs/awinic` (6 .c) | 153512 / `853dcaeef5de200aa8487110176b2f2828bc2171eb5ec867530d280a9b1968dc` | OK: 53/53, kCFI 97/97 (5 opcode-diff), эксп. 3/3 |
| `snd-soc-mt6366` | vendor_dlkm | tanzanite `sound/soc/codecs/mt6358.c` | 262280 / `91fffc0fac75ec8dbc5cc448112b1644104d4d44cebf82ade310d1ce68d7a14b` | OK: 57/57, kCFI 71/71 (5 opcode-diff), эксп. 6/6 (5 CRC) |
| `snd-soc-mt6789-afe` | vendor_dlkm | tanzanite `sound/soc/mediatek/mt6789` (11 .c) | 533272 / `7be6afcea41fe408459f0a2fceb1c89a7efed8955134c8e0cce11b4950f8fdfe` | OK: 116/116, kCFI 149/149 (1 opcode-diff), эксп. 7/7 (1 CRC; `gpl` тоже) |

«имп.» — импорты, все CRC равны стоку; kCFI — real-diff 0; CRC экспортов, отличавшиеся у
genksyms, пропатчены `modules/tools/patch_exports_to_stock.py` до стоковых значений (модули:
`mtk-scp-ultra`, `mtk-sp-spk-amp`, `richtek_spm_cls`, `snd-soc-audiodsp-common`,
`snd-soc-mt6366`, `snd-soc-mt6789-afe`; у `gpl` не патчится — служебный символ). `depends` у всех
совпадает со стоком. Потребители этих экспортов в стоке импортируют стоковые CRC, поэтому после
патча модули взаимозаменяемы со стоком.

## Исходники, патчи и особенности

`src/` — снимок использованных исходников с сохранением путей:
`MTK_kernel_device_modules/sound/soc/{mediatek/{mt6789,common,audio_scp,audio_dsp,ultrasound,vow},codecs}`
и `emerald510/kernel/sound/soc/codecs/awinic`. `patches/*.patch` применяются `build.sh` к shadow-копии.

- **`snd-soc-mt6366` (`0001-snd-soc-mt6366-stock305.patch`).** В tanzanite `mt6358.c` есть более
  новые O6-правки (jack `USB_3_5` и экспорт `report_analog_usb_plug_in/out`), которых нет в стоке
  305: убраны, чтобы импорты/экспорты совпали со стоком. Добавлен вызов
  `fsm_add_codec_controls(cmpnt)` — сток 305 импортирует его из `snd-soc-fs1815` (в tanzanite
  исходнике вызов отсутствует, а оба модуля связаны через `depends`). Сборка без
  `CONFIG_DEVICE_MODULES_SND_SOC_MT6366` — тогда ветка efuse идёт через `regmap_update_bits` (как в
  стоке), без лишнего импорта `nvmem_device_read`.
- **`mt6789-mt6366` (`0002-mt6789-mt6366-stock305.patch`).** Убран O6-блок typec-notifier
  (`analog_usb_typec_event_setup`, `tcpc_dev_get_by_name`, `register_tcp_dev_notifier`,
  `report_analog_usb_plug_*`), которого нет в стоке 305 (лишние импорты tcpc и экспорт
  `report_analog_*`). `CONFIG_MIEV=1` и `CONFIG_SND_SOC_MT6366_ACCDET=1` — как в стоке
  (`cdev_tevent_*` из miev, `mt6358_accdet_init`).
- **`snd-soc-aw87xxx` (`0003-snd-soc-aw87xxx-6.12-adapt.patch`).** Сток 305 совпадает по составу
  функций именно с emerald510-версией awinic (97 функций, 53 импорта), а не с tanzanite-версией.
  Патч — адаптация 5.10 под 6.12: `#include <linux/vmalloc.h>`, `strlcpy`→`strscpy`,
  `request_firmware_nowait(..., true, ...)`, `devm_gpio_request_one`→`gpio_request_one`, убраны
  `devm_gpio_free` и shipmode-notifier хуки (в стоке 305 их нет), сигнатуры `probe/remove` под 6.12.
- **`mtk-btcvsd`.** В tanzanite две копии; сборка из копии `MTK_kernel_device_modules` (1650 строк)
  даёт 48/48 импортов стока и kCFI real-diff 0; копия `Xiaomi_Kernel_OpenSource` (1410 строк) дала
  бы 8 недостающих импортов и `sched_clock`.
- Флаги — в `mk/<модуль>.mk` поверх `common.mk`/`mgk_defs.mk` (конфиг device-модулей tanzanite
  `mgk_64_k612_defconfig`, как в `display_stack`). Ключевые: `CONFIG_MTK_TINYSYS_SCP_SUPPORT=1`
  (scp-модули), `CONFIG_MTK_ULTRASND_PROXIMITY=1` (`snd-soc-mt6789-afe`: ultra/elliptic),
  `CONFIG_SND_SOC_MTK_AUDIO_DSP=1` + `CONFIG_MTK_AUDIODSP_SUPPORT=1` (`mtk-sp-spk-amp`,
  `snd-soc-audiodsp-common`, `richtek_spm_cls`), `CONFIG_SND_SOC_AW87XXX=1`, `CONFIG_MTK_VOW_SUPPORT=1`,
  `CONFIG_MIEV=1`; `CONFIG_MTK_SCP_AUDIO`/`CONFIG_DEVICE_MODULES_VHOST_ADSP` не включаются (в стоке
  305 таких импортов нет). `NOSTDINC_FLAGS="-nostdinc -I$DMP/include"` — заголовки DMP важнее GKI.

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/audio_b03/build.sh
```

Скрипт собирает shadow-дерево в `/mnt/ssd/kernel-src/b03-build/mods` из `src/`, применяет патчи,
собирает `make -C /mnt/ssd/kernel-src/out ... KBUILD_EXTRA_SYMBOLS=stock305/stock.symvers.all`
(clang r547379), патчит CRC экспортов и кладёт stripped `.ko` в `b03-build/stripped/`.
Проверено: повторная сборка из `src/` даёт побайтово те же 12 `.ko`.

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b03-build/stripped/<модуль>.ko
```

12/12 OK. Подробности и тест на телефоне — `~/projects/emerald-buildnotes/reports/task-B03-audio-wave.md`.

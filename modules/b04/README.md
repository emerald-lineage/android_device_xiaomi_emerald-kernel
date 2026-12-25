# b04 — волна B04: 12 модулей audio/thermal-sensors из исходников (25.12)

Замена закрытых модулей стока 305 сборкой из открытых исходников tanzanite 6.12
(`MTK_kernel_device_modules aca9354` + `Xiaomi_Kernel_OpenSource` для IIO). Восемь модулей
идут в `vendor_dlkm/`, три — в `vendor_ramdisk/` (пакуются сборкой), `switch_class` — в оба
раздела (стоковые копии в `vendor_dlkm` и `vendor_ramdisk` байт-в-байт одинаковы). Стоковые
`.ko` для сверки — `stock-dlkm/lib/modules` и `stock-vramdisk`.

## Состав

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI (op) / эксп.) |
|---|---|---|---|---|
| `board_temp` | vendor_dlkm | tanzanite `drivers/thermal/mediatek/board_temp.c` | 22416 / `2658e34f724bfae5fa6fb8fac37cd958b9226b8f984c4c91cdd10627d2ac2eac` | OK: 19/19, 8/8 (0), 0/0 |
| `ccci_auxadc` | vendor_dlkm | tanzanite `drivers/misc/mediatek/eccci/ccci_auxadc.c` | 18392 / `bedc1ac000394e68df5ee4c2c761e896395850447f28a934b5f9552928fc30eb` | OK: 9/9, 6/6 (0), 3/3 |
| `md_cooling_all` | vendor_dlkm | tanzanite `drivers/thermal/mediatek/{md_cooling,md_cooling_debugfs}.c` | 45560 / `72a152cc57368ac5ca1b2755d63bcf7de1e99edd727455e796ec9b43036389e2` | OK: 42/42, 33/33 (0), 0/0 |
| `mi_thermal_message` | vendor_dlkm | tanzanite `drivers/thermal/mediatek/mi_thermal_message.c` | 39096 / `8ffb8cb95cce9d310ff81142e38539cf80a010ddf98752545989523e5de41f9f` | OK: 34/34, 42/42 (0), 0/0 |
| `snd-soc-mtk-common` | vendor_dlkm | tanzanite `sound/soc/mediatek/common` (8 .c) | 120264 / `fdedce32a85117c4389681c0a0bf41e969ca76afbf14848e349111842563e718` | OK: 82/82, 86/86 (3), 59/59 |
| `snd-soc-mtk-scp-ultra` | vendor_dlkm | tanzanite `sound/soc/mediatek/ultrasound/ultra_scp` (6 .c) | 73280 / `f18f49680fa35a3f9f0eec7132d1d3dddfca4c8516237cb329ee9e401a8fefed` | OK: 64/64, 58/58 (1), 3/3 |
| `snd-soc-rt5512` | vendor_dlkm | tanzanite `sound/soc/codecs/richtek/rt5512.c` | 64568 / `ec021260e8e1bfaded3855e854a3ae014d7bff2dfa3e7d184c53122d0b60efd8` | OK: 80/80, 37/37 (0), 2/2 |
| `snd-soc-tfa98xx` | vendor_dlkm | tanzanite `sound/soc/codecs/tfa98xx/src` (4 .c) | 301072 / `a4d02e7b949ce9c39b26676968a9b12228f23400fdd4f877414d44573fc46156` | OK: 92/92, 318/318 (3), 2/2 |
| `switch_class` | vendor_dlkm + vendor_ramdisk | tanzanite `sound/soc/codecs/switch/switch_class.c` | 22576 / `a695b55ff3f86663b6c2ffe492e526b87406f8638caba55f083180bfa9152b9c` | OK: 19/19, 9/9 (0), 6/6 |
| `kfifo_buf` | vendor_ramdisk | Xiaomi `drivers/iio/buffer/kfifo_buf.c` | 20952 / `c4e54f8901813434d4983d88441d6abc672cddd3f34e039ae038423344e0c827` | OK: 23/23, 14/14 (0), 4/4 |
| `industrialio-triggered-buffer` | vendor_ramdisk | Xiaomi `drivers/iio/buffer/industrialio-triggered-buffer.c` | 14408 / `73c28342f636b0a45743e5cc6aff22f9efd14c241e51349d806ca3cf92cff966` | OK: 8/8, 4/4 (0), 4/4 |
| `mt635x-auxadc` | vendor_ramdisk | tanzanite `drivers/iio/adc/mt635x-auxadc.c` | 51096 / `527909dce79f6041e18f3b74eacb3c7945ea81f6777f9abf28c18e0627ea84a3` | OK: 37/37, 27/27 (2), 0/0 |

«имп.» — импорты, все CRC равны стоку; kCFI — real-diff 0, в скобках opcode-only отличия
(не тип); CRC экспортов, отличавшиеся у genksyms, пропатчены до стоковых
`modules/tools/patch_exports_to_stock.py` (`kfifo_buf` 3, `industrialio-triggered-buffer` 3,
`snd-soc-mtk-common` 45, `snd-soc-mtk-scp-ultra` 2, `snd-soc-rt5512` 2, `snd-soc-tfa98xx` 2,
`switch_class` 3; у остальных 0). `depends` у всех совпадает со стоком, включая
`mi_thermal_message` (`mtk_disp_notify,main_chg,mtk_gpufreq_wrapper_legacy`) и
`snd-soc-mtk-common` (`snd-soc-audiodsp-common,mtk-afe-external,aee_aed,mtk-scp-ultra,adsp,audio_ipi,ccci_md_all,ccci_util_lib`).
Потребители в стоке импортируют стоковые CRC, поэтому после патча модули взаимозаменяемы со
стоком.

## Исходники, патчи и особенности

`src/` — снимок использованных исходников с сохранением путей (tanzanite
`MTK_kernel_device_modules` и `Xiaomi_Kernel_OpenSource`); `patches/` применяются `build.sh` к
shadow-копии.

- **`snd-soc-mtk-common` (`0001-snd-soc-mtk-common-stock305.patch`).** В tanzanite
  `mtk-afe-fe-dai.c` `is_semaphore_control_need()` при `CONFIG_MTK_AUDIODSP_SUPPORT` вызывает
  `is_adsp_feature_in_active()`, чего нет в стоке 305 (у стока в импортах нет этого символа;
  дизасм `mtk_memif_set_enable`/`disable`/`mtk_irq_set_enable`/`disable` показывает, что
  семафор берётся только при `is_scp_sema_support`, без проверки ADSP). Патч возвращает
  `return is_scp_sema_support;` — импорты/дефайны совпадают со стоком. В сборке
  `CONFIG_MTK_ECCI_DRIVER=1` (включает `mtk-usip.c`, как в `BUILD.bazel`), `CONFIG_SND_SOC_MTK_SRAM=1`;
  остальные конфиги — из `mgk_defs.mk` (`MTK_AUDIODSP_SUPPORT`, `SND_SOC_MTK_AUDIO_DSP`,
  `MTK_ULTRASND_PROXIMITY`, `MTK_VOW_SUPPORT`, `MTK_AEE_FEATURE`).
- **`snd-soc-tfa98xx`.** Собран теми же флагами, что в Bazel (`-DCONFIG_SND_SOC_TFA9874=1`,
  `-I inc`, 4 `.c` без `tfa_debug.c`), **без** `-DDEBUG` и `-DTFA_NON_DSP_SOLUTION` из Makefile:
  со стоком 305 совпадают импорты (92/92), набор символов (есть `send_tfa_cal_apr`, нет
  `tfa98xx_adsp_send_calib_values` и лишнего `_dev_printk`/`snd_pcm_format_*` от `pr_debug`/`dev_dbg`).
- **`mi_thermal_message`.** Для совпадения со стоком `CONFIG_MTK_GPU_LEGACY=1` и
  `CONFIG_XIAOMI_SMART_CHG=1` (импорт `gpufreq_set_limit` и `charger_thermal_notifier_call_chain`,
  `depends` как у стока); относительные `../../base/base.h`, `../../misc/...`, `../../gpu/...`
  идут через symlink'и на DMP-дерево.
- **`snd-soc-mtk-scp-ultra`.** В `BUILD.bazel` в модуль входит и `mtk-scp-ultra_dump.c`
  (`ULTRA_PCM_DUMP=1` в `mtk-scp-ultra-common.h`) — добавлен в композит.
- **`snd-soc-mtk-common`/`snd-soc-mtk-scp-ultra`/`snd-soc-rt5512`.** `CONFIG_MTK_TINYSYS_SCP_SUPPORT=1`
  (scp-модули), `CONFIG_SND_SOC_MTK_AUDIO_DSP=1` (`rt5512` → `richtek_spm_classdev_*`).
- **`mt635x-auxadc`.** Полное имя объекта `mt635x-auxadc.o` (гифен в имени файла).
- **`ccci_auxadc`.** `-DCCCI_KMODULE_ENABLE=1` (как `local_defines` в `BUILD.bazel`) и локальный
  `inc/` из `src/`.
- **`md_cooling_all`.** `md_cooling.c` + `md_cooling_debugfs.c` (`CONFIG_DEBUG_FS=y` в 6.12).
- Флаги — в `mk/<модуль>.mk` поверх `common.mk`/`mgk_defs.mk` (как в `audio_b03`/`display_stack`);
  `NOSTDINC_FLAGS="-nostdinc -I$DMP/include"` — заголовки DMP важнее GKI.

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b04/build.sh
```

Скрипт собирает shadow-дерево в `/mnt/ssd/kernel-src/b04-build/mods` из `src/`, применяет патч,
собирает `make -C /mnt/ssd/kernel-src/out ... KBUILD_EXTRA_SYMBOLS=stock305/stock.symvers.all`
(clang r547379), патчит CRC экспортов и кладёт stripped `.ko` в `b04-build/stripped/`.

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b04-build/stripped/<модуль>.ko
```

12/12 OK. Подробности, тестовые образы и тест на телефоне —
`~/projects/emerald-buildnotes/reports/task-B04-thermal-audio-wave.md`.

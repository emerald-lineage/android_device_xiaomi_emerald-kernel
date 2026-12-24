# FT3683G (тач FocalTech) из исходников emerald510 — B133

Активный тач этого телефона (`spi1.0 -> fts_ts`, панель Huaxing); `gt9916` на нём не используется.
Исходник — `emerald510` (5.10, ветка `emerald_r-u-oss`, коммит `b183d9c`), а НЕ tanzanite: в tanzanite
другая ветка драйвера (нет `fts_gesture_switch` для дабл-тапа и иначе FOD). Сверен и прошит 25.12.

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect -p OOMScoreAdjust=800 \
  -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 bash -c '
  export PATH=~/lineage/prebuilts/clang/host/linux-x86/clang-r547379/bin:\
~/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
  export DEVICE_MODULES_PATH=/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules
  make -C /mnt/ssd/kernel-src/out ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld \
    M=<эта папка> DEVICE_MODULES_PATH=$DEVICE_MODULES_PATH \
    KBUILD_EXTRA_SYMBOLS=/mnt/ssd/kernel-src/stock305/stock.symvers.all modules -j4'
llvm-strip --strip-debug ft3683g.ko
```

- `KBUILD_EXTRA_SYMBOLS` — `stock.symvers.all` (реальные владельцы символов, иначе `depends: chardev`).
- Kbuild добавляет `-DCONFIG_TCPC_CLASS=1 -DCONFIG_MI_DISP_NOTIFIER=1` (в GKI `.config` их нет, а в
  стоковом модуле эти пути включены: `mi_disp_register/unregister_client`, `tcpc_dev_get_from_name`,
  `register/unregister_tcp_dev_notifier`, `__flush_workqueue`).
- `focaltech_config.h`: `FTS_MODULE_NAME "huaxing"` (как в стоке/emerald510; tanzanite — tianma, файла
  `focaltech_ts_fw_tianma.bin` нет). Прошивка (`fw_sample.i` пустой, 0 Б, как в стоке) берётся
  `request_firmware` из `/vendor/firmware/focaltech_ts_fw_huaxing.bin`.
- `focaltech_core.h`: `FTS_PATCH_COMERR_PM 1` (как в стоке; защита SPI в suspend/resume, где работают
  FOD и дабл-тап).
- `xiaomi_touch.h` — локальный заголовок под ABI установленного стока 305: `Touch_Mode_NUM=42` (не 20),
  `touch_dfs_test` в конце структуры. `struct xiaomi_touch_interface` = 3568 Б, все смещения callback
  совпадают со стоковым `ft3683g.ko` (setModeValue 0x8f8, palm_sensor_write 0x938, touch_edge 0xda8,
  touch_hdle 0xdb0, fod_test 0xdb8). С tanzanite-заголовком (3040 Б) ядро не доходило до
  `fts_set_cur_value`, и FOD-режим не включался (`fts_set_cur_value`/`fts_fod_recovery` не вызывались).
  В `focaltech_core.h` include заменён на `"xiaomi_touch.h"`.

## Адаптации 5.10 → 6.12 (только API, логика не тронута)

`pde_data()` вместо `PDE_DATA`, `of_get_named_gpio()` вместо `of_get_named_gpio_flags` (флаги не
используются), `strscpy()` вместо `strlcpy`, `void fts_ts_remove()`, include `mi_disp_notifier.h` из
`mediatek_v2/v1/mi_disp/`, формат-строки `%lu`/`%d`, `DISP_ID0/1_DET = 512+50/512+52` (номера GPIO в
6.12; в 5.10 было 290+50/52 — с ними `fts_ts_spi_init` не находил FocalTech).

## Сверка со стоковым `vendor_dlkm/ft3683g.ko` (stock-dlkm/lib/modules)

- импорты `__versions`: 116 общих CRC равны; нет `strncpy` (заменён на `strscpy`) и
  `xiaomi_touch_mievent_report_int/str` (MIEV-логирование, которого нет в 5.10); добавлен `sized_strscpy`;
- kCFI: 236 общих функций, 0 реальных отличий (расхождения — опкоды);
- `depends`: `xiaomi,mediatek_drm_v1,tcpc_class,switch_class,hqsysfs` = сток;
- `DISP_ID` в `.init.text`: `mov w0,#0x232/#0x234` (562/564) = сток;
- нет стоковых `focal_touch_dfs_test` и `ini_init_test` (фабричный тест).

## Проверка на телефоне (25.12, 2.27 слот `_a`)

Прошито в `vendor_dlkm_a`: `ft3683g.ko` sha256
`b85f640e1b7efc8466ea650bda7b11eac5789b79986c684bcd820015cf6c208b` (не strip `fde385bf…`, 524 272 Б =
размер стокового). Пользователь: мультитач, дабл-тап, отпечаток (экран и с выключенного) работают,
быстро. В логе: `TP is focaltech`, probe OK, `focaltech_ts_fw_huaxing.bin` 163 444 Б,
`fts_set_cur_value: touch mode:10, value:1` → `Mode:FOD fod_status = 1` → `fts_fod_recovery`,
`fts_gesture_switch`, 0 ошибок/kCFI/Oops/FATAL. Логи: `logs/phone/2026-12-25-0030-touch510-fod/`.

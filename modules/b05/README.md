# b05 — волна B05: 12 модулей PMIC/regulators/thermal-sensors из исходников (25.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules aca9354`; `thermal-generic-adc` — из `Xiaomi_Kernel_OpenSource`
69291b3, в MTK-дереве его нет). Девять модулей идут в `vendor_ramdisk/` (пакуются сборкой),
три — в `vendor_dlkm/`. Стоковые `.ko` для сверки — `stock-vramdisk` и `stock-dlkm/lib/modules`.

## Состав

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI (op) / эксп.) |
|---|---|---|---|---|
| `extdev_io_class` | vendor_ramdisk | tanzanite `drivers/misc/mediatek/subpmic/extdev_io_class.c` | 31088 / `9aaef46a1416a5dfd9a634411715a4cf84eb3f6386a2fa5bbbd1f81fdd2e4352` | OK: 39/39, 10/10 (0), 5/5 |
| `leds-mtk` | vendor_ramdisk | tanzanite `drivers/leds/leds-mtk.c` | 43184 / `d17663539d65f27b346ee08806847cce9d7d025e37f7be354f0b1652acfa1b7a` | OK: 32/32, 24/24 (0), 10/10 |
| `mt6358-regulator` | vendor_ramdisk | tanzanite `drivers/regulator/mt6358-regulator.c` | 56400 / `8910241d0aeb1868151563223261eaaa82ad0aef50d0b44651ec00ddd258bc85` | OK: 34/34, 15/15 (0), 0/0 |
| `mt6375-adc` | vendor_ramdisk | tanzanite `drivers/iio/adc/mt6375-adc.c` | 24344 / `29777a06c459a54dcfeab6c419bbd0b8ac1787bde23b00f5f816d55e34c9e44c` | OK: 28/28, 7/7 (0), 0/0 |
| `mt6375-auxadc` | vendor_ramdisk | tanzanite `drivers/iio/adc/mt6375-auxadc.c` | 54920 / `1ede8a3d0dd010f73f63296075b826eeecca123034166093c08997c8d8481273` | OK: 69/69, 23/24 (0), 0/0 |
| `mt6577_auxadc` | vendor_ramdisk | tanzanite `drivers/iio/adc/mt6577_auxadc.c` | 33672 / `4426744b26cbe8cea20ef12b3ec026a6e7c61b7bf0087caf80b17cad68937142` | OK: 42/42, 12/12 (0), 0/0 |
| `mtk-dvfsrc-regulator` | vendor_ramdisk | tanzanite `drivers/regulator/mtk-dvfsrc-regulator.c` | 42816 / `13afced8eba00d2c7c2d14b2fee7970aea4a4666a0d3517366dae6909e73aa29` | OK: 16/16, 5/5 (0), 0/0 |
| `mtk-pmic-keys` | vendor_ramdisk | tanzanite `drivers/input/keyboard/mtk-pmic-keys.c` | 32232 / `dab3a2c9cde0ce656d3c9bbcb44c5fde98a8e96eb708a66c99abfa4f9afe8ba1` | OK: 33/33, 12/12 (0), 3/3 |
| `regulator-vibrator` | vendor_ramdisk | tanzanite `drivers/leds/regulator-vibrator.c` | 23640 / `7e1140a56c50d2d21c1ab9b88595a2aa59e4f4f4be3cb83f78a26733b1fc42c9` | OK: 18/18, 9/13 (0), 0/0 |
| `pmic_temp` | vendor_dlkm | tanzanite `drivers/thermal/mediatek/pmic_temp.c` | 37392 / `024340d099dd0c31bedab7511f78977c8601afb84dee739dff2914aed7a5561d` | OK: 24/24, 12/12 (0), 0/0 |
| `thermal-generic-adc` | vendor_dlkm | Xiaomi `drivers/thermal/thermal-generic-adc.c` | 17024 / `4eeaa418dc81114df2df0510aa0647046f9c10df7ed14db22c5646b7dcfbc2c0` | OK: 15/15, 4/4 (0), 0/0 |
| `thermal_trace` | vendor_dlkm | tanzanite `drivers/thermal/mediatek/thermal_trace.c` | 93216 / `ebf03c818645f4cea7a819ffc58cc4c6525b0d6f3ae7077a219af9795e29ff03` | OK: 53/53, 73/73 (0), 19/19 |

«имп.» — импорты, все CRC равны стоку; в скобках — kCFI-отличия только по opcode
(у `mt6375-auxadc` и `regulator-vibrator` real-diff 0); `depends` у всех совпадает со
стоком (`mt6375-adc → industrialio-triggered-buffer`, `mtk-dvfsrc-regulator → mtk-dvfsrc`,
`thermal_trace → thermal_interface`). CRC экспортов пропатчены
`modules/tools/patch_exports_to_stock.py`: `extdev_io_class` 4, `leds-mtk` 3,
`thermal_trace` 3; у остальных 0.

## Исходники и особенности

`src/` — снимок исходников с путями; `mk/` — Makefile на модуль; `build.sh` собирает
shadow-копию в `/mnt/ssd/kernel-src/b05-build` (`make -C out ... KBUILD_EXTRA_SYMBOLS=stock305/stock.symvers.all`,
clang r547379), патчит CRC и кладёт stripped `.ko` в `b05-build/stripped/`.

- **MTK-версии, а не GKI-mainline:** у `mt6358-regulator`, `mt6577_auxadc`,
  `mtk-dvfsrc-regulator`, `mtk-pmic-keys` в `Xiaomi_Kernel_OpenSource` лежат урезанные
  mainline-варианты; сток 305 собран из `MTK_kernel_device_modules` (экспорты
  `ktf_mtk_pmic_kpd_test`/`last_key_get`, alias `mediatek,mt6789-dvfsrc`, debugfs/nvmem в
  auxadc). Взяты MTK-исходники.
- **`mt6577_auxadc`:** `#if IS_BUILTIN(CONFIG_DEVICE_MODULES_MEDIATEK_MT6577_AUXADC)` при
  `-DCONFIG_...=1` выбирает built-in `rootfs_initcall` без `module_exit`, и пропадает импорт
  `platform_driver_unregister` (как в стоке). Флаг из `mgk_defs.mk` убран — собирается
  `module_platform_driver`, импорты/символы совпадают со стоком.
- **`thermal_trace`:** `CONFIG_MTK_THERMAL_JATM` в стоке не включён — при `=1` появляются
  4 лишних tracepoint'а и 12 экспортов (kCFI 97 против 73). Флаг убран из `mgk_defs.mk`.
  `md_cooling.h`/`thermal_interface.h`/`thermal_trace_local.h` берутся из DMP; `-I$(srctree)/drivers/thermal`
  убран из `common.mk` (иначе `#include "thermal_trace.h"` из `trace/define_trace.h` уходил
  в GKI-шный одноимённый файл) и оставлен только `pmic_temp`/`thermal-generic-adc`, которым
  нужен `thermal_core.h`/`thermal_hwmon.h`.
- **`mtk-dvfsrc-regulator`:** `#include "internal.h"` из GKI `drivers/regulator` —
  `-I$(srctree)/drivers/regulator` добавлен в `common.mk`.
- **`leds-mtk`:** `CONFIG_LEDS_MT_BRIGHTNESS_HW_CHANGED=1` (как в стоке) и `-I$DMP/include`.

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b05/build.sh
```

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b05-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

12/12 OK. Подробности, тестовые образы и тест на телефоне —
`~/projects/emerald-buildnotes/reports/task-B05-pmic-thermal-wave.md`.

# b06 — волна B06: 12 модулей clock/pwrap/pmic из исходников (25.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules aca9354`). Одиннадцать модулей идут в `vendor_ramdisk/`
(пакуются сборкой), `clk-disable-unused` — в `vendor_dlkm/`. Стоковые `.ko` для сверки —
`stock-vramdisk` и `stock-dlkm/lib/modules`.

## Состав

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI (op) / эксп.) |
|---|---|---|---|---|
| `clk-bringup` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/clk-bringup.c` | 16504 / `1d0da352cda5065d2388617ab9a247e82fcbe4494a0589649ac8643e85417f2c` | OK: 15/15, 7/7 (0), 0/0 |
| `clk-chk-mt6789` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/clkchk-mt6789.c` | 32968 / `2143dc0473fe244ff8d6917851914ae6c52383aed6b52c6fe3aa18f31341eb64` | OK: 12/12, 12/12 (0), 1/1 |
| `clk-common` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/` (8 файлов: `clk-mtk`, `clk-pll`, `clk-gate`, `clk-mux`, `clkchk`, `clk-fmeter`, `mtk-pd-chk`, `clkdbg`) | 215904 / `22fc119200d3a10f2c570e6e3d5de738ddcc629d62cf2a36c6d5c3554cb54c75` | OK: 78/78, 176/176 (0), 121/121 |
| `clk-dbg-mt6789` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/clkdbg-mt6789.c` | 25968 / `ebf3fd3df5fbdeeaea9201685cc83d52d218bc9ba8b4f57429b94e5c436efe91` | OK: 7/7, 6/6 (0), 0/0 |
| `clk-disable-unused` | vendor_dlkm | tanzanite `drivers/clk/mediatek/clk-disable-unused.c` | 16592 / `df273a10901d10345a98e1173f517f07e656a4d64cb7900621f300e347805e8d` | OK: 18/18, 3/3 (0), 0/0 |
| `clk-fmeter-mt6789` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/clk-fmeter-mt6789.c` | 38056 / `5ff7db9c0f40cebd1ee6bc70919464f1c8134754db8595cb07410a14ee4b1faf` | OK: 19/19, 9/9 (1), 0/0 |
| `clk-mt6789` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/clk-mt6789.c` | 60168 / `34a31f7d0d7936b89dae2d047a7edce7dd657f64a5bde8c1e7264f78b71c6bd2` | OK: 22/22, 8/9 (0), 1/1 |
| `clk-mt6789-bus` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/clk-mt6789-bus.c` | 26320 / `81d76bda8e15afe157963a6303841212bbba7074f8c01355dbce538c05a1f30d` | OK: 7/7, 3/3 (0), 0/0 |
| `mtk-pmic-wrap` | vendor_ramdisk | tanzanite `drivers/soc/mediatek/mtk-pmic-wrap.c` | 141624 / `69a81599e614b397638327a14ed611d9ff9fc922d20116d7bceef148eed1af1f` | OK: 35/35, 43/45 (4), 4/4 |
| `pmic_lbat_service` | vendor_ramdisk | tanzanite `drivers/misc/mediatek/power_throttling/pmic_lbat_service.c` | 76432 / `c1870e58ad73239901ad2984dde68a95b59bdc72ca0386e3bdd4fc15ddb047bf` | OK: 45/45, 31/31 (0), 12/12 |
| `pmic_lvsys_notify` | vendor_ramdisk | tanzanite `drivers/misc/mediatek/power_throttling/pmic_lvsys_notify.c` | 38640 / `26e7d2ce1c0f1988300312c358fb740bdf03ccee045b91a9b6363d505f0c71a2` | OK: 33/33, 12/12 (0), 5/5 |
| `rt5133-regulator` | vendor_ramdisk | tanzanite `drivers/regulator/rt5133-regulator.c` | 40872 / `bde845b4662a1ac10e0b516d35999e1606bbb5668d1e3cbd8dcb007fa4a2c8aa` | OK: 41/41, 13/13 (0), 0/0 |

«имп.» — импорты, все CRC равны стоку; в скобках — kCFI-отличия только по opcode
(real-diff 0); `depends` у всех совпадает со стоком (`clk-* → clk-common`,
`clk-common`/`mtk-pmic-wrap → aee_aed`, `rt5133-regulator → extdev_io_class`).
CRC экспортов пропатчены `modules/tools/patch_exports_to_stock.py`:
`clk-common` 68, `mtk-pmic-wrap` 1; у остальных 0.

## Исходники и особенности

`src/` — снимок исходников с путями; `mk/` — Makefile на модуль; `build.sh` собирает
shadow-копию в `/mnt/ssd/kernel-src/b06-build` (`make -C out ... KBUILD_EXTRA_SYMBOLS=stock305/stock.symvers.all`,
clang r547379), патчит CRC и кладёт stripped `.ko` в `b06-build/stripped/`.

- **`clk-common`** в tanzanite собирается из 8 исходников в один модуль (как в
  `BUILD.bazel`): `clk-mtk.c`, `clk-pll.c`, `clk-gate.c`, `clk-mux.c`, `clkchk.c`,
  `clk-fmeter.c`, `mtk-pd-chk.c`, `clkdbg.c`; в Makefile — `clk-common-y := ...`.
- **`clk-chk-mt6789` / `clk-dbg-mt6789`:** имена файлов исходников `clkchk-mt6789.c` /
  `clkdbg-mt6789.c` не совпадают с именами модулей — в Makefile заданы
  `clk-chk-mt6789-y := clkchk-mt6789.o` и `clk-dbg-mt6789-y := clkdbg-mt6789.o`.
- **`mtk-pmic-wrap`:** при `-DCONFIG_DEVICE_MODULES_MTK_PMIC_WRAP=1` исходник выбирает
  built-in `postcore_initcall` без `module_exit`, и пропадает импорт
  `platform_driver_unregister` (и `cleanup_module`). Флаг убран из `mgk_defs.mk` —
  собирается `module_platform_driver`, импорты/символы как в стоке.
- **`clk-common` / `clk-fmeter-mt6789` / `mtk-pmic-wrap`:** импорты и kCFI совпадают со
  стоком; у `mtk-pmic-wrap` 4 opcode-only отличия (real-diff 0); у `clk-mt6789` один
  лишний kCFI-символ (`cleanup_module`, как у модуля с `module_exit`, в стоке его нет —
  на сверку не влияет: kCFI 8/9 common, real-diff 0).
- В `common.mk` добавлены `-I$(DMP)/drivers/clk/mediatek`,
  `-I$(DMP)/include/linux/soc/mediatek`, `-I$(DMP)/drivers/misc/mediatek/power_throttling`.

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b06/build.sh
```

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b06-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

12/12 OK. Подробности, тестовые образы и тест на телефоне —
`~/projects/emerald-buildnotes/reports/task-B06-clock-pmic-wave.md`.

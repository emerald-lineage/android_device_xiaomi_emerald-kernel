# b07_misc — волна B07 (mtk-misc): подпачка 1, 5 из 12 модулей из исходников (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules`): `mtk_cm_mgr_mt6789`, `mtk_composite`, `mtk_cpu_power_throttling`,
`mtk_dynamic_loading_throttling` (vendor_dlkm) и `mtk_dvfsrc_helper` (vendor_ramdisk).
Стоковые `.ko` для сверки — `stock-vramdisk` и `stock-dlkm/lib/modules`. Каталог назван
`b07_misc`, а стенд — `/mnt/ssd/kernel-src/b07-misc-build/`: `modules/b07/`, `b07-build/`,
`b07-image/` заняты волной B07 clock/mmc (25.12).

**Подпачка 1 (5 модулей) собрана (`BUILD_OK`, `ИТОГ: 5/5 OK`), сверена (`verify_mod.py`
5/5 OK) и лежит в дереве** (`vendor_dlkm/`, `vendor_ramdisk/`); на телефон не прошивалась.
Остальные 7 модулей batch B07 — подпачка 2 (все `source`): `mtk_ioctl_powerhal`,
`mtk_ioctl_touch_boost`, `mtk_irtx_pwm`, `mtk_low_battery_throttling`,
`mtk_lpm_dbg_common_v1_legacy`, `mtk_lpm_dbg_mt6789_legacy`, `mtk_lpm_legacy`.

## Состав (подпачка 1)

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `mtk_cm_mgr_mt6789` | vendor_dlkm | tanzanite `drivers/misc/mediatek/cm_mgr_legacy_v1/mtk_cm_mgr_mt6789.c` | 32320 / `ba415c6e70606477ac5bf11c21413b5e69bd39fd8663f3739209e3da55b0c36b` | OK: 52/52, 12/12 (0, +1 лок.), 6/6, `mtk_cm_mgr_legacy_v1,mtk_dramc,mtk_cm_ipi_legacy_v1,mtk-dvfsrc` |
| `mtk-composite` (modinfo `mtk_composite`) | vendor_dlkm | tanzanite `drivers/misc/mediatek/flashlight/mtk-composite.c` (+ `.h`) | 22944 / `f8f4bdd9d0fe81279f469a5c1f9cb6f348fb4b419724cc102488e85b3c28de36` | OK: 26/26, 7/7 (0, +1 лок.), 0/0, — |
| `mtk_cpu_power_throttling` | vendor_dlkm | tanzanite `.../power_throttling/mtk_cpu_power_throttling.c` (+ `.h`, trace header) | 74696 / `3b5c5ce7411f9464129069ade06bc6711a82ae56d27ec49f43c706de5b8591b1` | OK: 52/52, 44/44 (0), 1/1, `mtk_low_battery_throttling,mtk_battery_oc_throttling,mtk_bp_thl` |
| `mtk-dvfsrc-helper` (modinfo `mtk_dvfsrc_helper`) | vendor_ramdisk | tanzanite `drivers/misc/mediatek/dvfsrc/` (10 `.c`) | 182776 / `5e5e2caa016f28f1ca8fa70010d5f2204bf6d79b30eac0a64b164e6262704829` | OK: 76/76, 118/119 (0, +2 лок.), 20/20, `mtk-dvfsrc,mtk-mmdvfs-debug,mtk_dramc,aee_aed` |
| `mtk_dynamic_loading_throttling` | vendor_dlkm | tanzanite `.../power_throttling/mtk_dynamic_loading_throttling.c` (+ `.h`) | 36944 / `10af95518dc9191c05f0c353e18a163e7e27874c5cb21431bef99ab5cf9b17c5` | OK: 41/41, 9/9 (0, +4 лок.), 1/1, — |

**5/5 OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(`patch_exports_to_stock.py`: 0 CRC пропатчено у всех 5 — экспортные CRC уже равны стоку),
`depends` и modinfo совпадают со стоком. «+N лок.» — локальные функции built, которых нет в
стоке (инлайнинг/версия компилятора), real-diff 0: `mtk_cm_mgr_mt6789` +1
(`cm_mgr_check_dram_type`), `mtk-composite` +1 (`fl_probe_complete`), `mtk-dvfsrc-helper` +2
(`dvfsrc_dump`, `mtk_dvfsrc_opp_setting_v4`; в стоке локальная `mtk_dvfsrc_regmap_debug_setting`),
`mtk_dynamic_loading_throttling` +4 (`dlpt_parse_dt`, `get_dlpt_imix`, `pmic_uvlo_init`,
`update_dlpt_imix_r`). `depends` у `mtk_cm_mgr_mt6789` — порядок приведён к стоковому
`patch_depends_to_stock.py` (см. ниже).

## Отличия конфигурации и грабли

- **`mtk_cpu_power_throttling`: `-UCONFIG_MTK_CPU_POWER_THROTTLING`.** Сток собран как `=m`, а
  исходник определяет `CREATE_TRACE_POINTS` под `#if !IS_BUILTIN(CONFIG_MTK_CPU_POWER_THROTTLING)`;
  `mgk_defs.mk` волны задаёт `-DCONFIG_MTK_CPU_POWER_THROTTLING=1`, что `IS_BUILTIN` считает
  `=y` → без `-U` пропали бы tracepoints и импорты `bpf_trace_run1/2`, `trace_event_*`,
  `perf_trace_*`. Include `-I$(src)`, `power_throttling`, `sched/core_ctl` (`core_ctl.h`);
  флаги `CONFIG_MTK_{LOW_BATTERY,BATTERY_OC}_POWER_THROTTLING`,
  `CONFIG_MTK_BATTERY_PERCENT_THROTTLING` уже в `mgk_defs.mk`.
- **`mtk_dvfsrc_helper`.** 10 объектов: `dvfsrc-helper dvfsrc-debug-v3 dvfsrc-debug-v2
  dvfsrc-sysfs dvfsrc-met dvfsrc-met-v6873 dvfsrc-met-v6983 dvfsrc-mb dvfsrc-debugfs dvfsrc-vsmr`
  (набор сверен с символами/строками стока: `mtk_dvfsrc_met_init`, `mt6873_met_config`,
  `mt6983_met_config`, `dvfsrc_mb_probe`, `dvfsrc_vsmr_probe`, `dvfsrc_dump_spm_info`,
  `dvfsrc_fake_temp_open`, sysfs-символы). **`-DCONFIG_MTK_DVFSRC_MET=1`**: в стоке MET
  включён (`dvfsrc-helper.c` вызывает `mtk_dvfsrc_met_init`, в модуле `dvfsrc-met.o`), в
  `mgk_defs.mk` есть только `CONFIG_MTK_DVFSRC_MET_MT6873=1`. `CONFIG_MTK_DVFSRC_{MB,DEBUGFS,VSMR}=1`,
  `CONFIG_MTK_DRAMC=1`, `CONFIG_MTK_AEE_FEATURE=1` уже в `mgk_defs.mk`. Include `-I$(src)`,
  `dvfsrc`, `include/mt-plat` (`aee.h`, `dvfsrc-exp.h`), `mmdvfs` (`mtk-mmdvfs-debug.h`).
  `obj-m := mtk-dvfsrc-helper.o` (`.ko` с дефисами, modinfo `mtk_dvfsrc_helper`).
- **`mtk_cm_mgr_mt6789`.** Из каталога донора `cm_mgr_legacy_v1/` (include `-I$(src)`,
  `cm_mgr_legacy_v1`, `gpu/drm/mediatek/mediatek_v2`, `tinysys_scmi`, `include/mt-plat`);
  `CONFIG_MTK_CM_IPI=1`, `CONFIG_MTK_DVFSRC=1`, `CONFIG_MTK_DRAMC=1` уже в `mgk_defs.mk`;
  зависит от `mtk_cm_mgr_legacy_v1`/`mtk_cm_ipi_legacy_v1` (B06, в дереве), `mtk_dramc`,
  `mtk-dvfsrc`. **Грабля `depends`:** modpost пишет `MODULE_INFO(depends)` в порядке
  неразрешённых символов .o (зависит от кодогенерации/тулчейна; сток собран kleaf/LTO) — у нас
  набор тот же, но порядок был `...,mtk-dvfsrc,mtk_dramc,mtk_cm_ipi_legacy_v1` против стока
  `...,mtk_dramc,mtk_cm_ipi_legacy_v1,mtk-dvfsrc`. Ядру порядок не важен (modprobe/depmod
  разбирают список), но `verify_mod.py` сравнивает строку точно. `patch_depends_to_stock.py`
  (вызывается `build.sh` после `patch_exports_to_stock.py`) переставляет токены в `.modinfo`
  на месте (длина та же) только при равном множестве токенов; иначе не трогает.
- **`mtk_composite`.** `obj-m := mtk-composite.o` → `mtk-composite.ko` (modinfo
  `name: mtk_composite`), include `-I$(src)`, `.../mediatek/flashlight`. V4L2 composite:
  26 импортов (`media_device_*`, `v4l2_*`, `__v4l2_async_nf_add_fwnode`, `of_graph_*`);
  `CONFIG_MEDIA_CONTROLLER=y`, `CONFIG_OF`, `CONFIG_COMPAT` из out/.config.
- **`mtk_dynamic_loading_throttling`.** include `-I$(src)`, `power_throttling`;
  `<linux/mfd/mt635x|mt6363|mt6377|mt6661/registers.h>`, `<mt6397/core.h>` из `$DMP/include`;
  `CONFIG_MTK_DYNAMIC_LOADING_POWER_THROTTLING=1` уже в `mgk_defs.mk`; `CONFIG_IIO=y` из ядра.

`power_throttling/`, `cm_mgr_legacy_v1/`, `flashlight/`, `dvfsrc/` скопированы целиком (общие
каталоги донора; в shadow каждый модуль получает свою копию); `common.mk` — копия b06_misc с
`include $(B07)/mgk_defs.mk`; `mgk_defs.mk` — из b06_misc (конфиг 2.27).

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b07_misc/build.sh
```

Юнит `emerald-kernel-mod`, clang r547379, `out/.config` 2.27 (6.12.30), `stock.symvers.all`.
Стенд — `/mnt/ssd/kernel-src/b07-misc-build/` (`mods/`, `stripped/`, `verify/*.json`), выходы —
`b07-misc-build/stripped/*.ko`, лог — `b07-misc-build/build-YYYYMMDD.log` (последний:
`build-20261226.log`, `BUILD_OK`, `ИТОГ: 5/5 OK`; выборочно — `build.sh mtk_composite`).
`build.sh` после сборки: `patch_exports_to_stock.py`, `patch_depends_to_stock.py`,
`llvm-strip --strip-debug` → `stripped/`, затем `verify_mod.py --json` по каждому `.ko`,
таблица «модуль: OK/RISK/FAIL (имп. / kCFI / эксп. / depends)» и строка `ИТОГ: N/N OK`.

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b07-misc-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

`vermagic` у всех собранных — локальный `6.12.30-4k-g6e872b4863d6` (как у всех волн).

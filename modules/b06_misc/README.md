# b06_misc — волна B06 (mtk-misc): подпачка 1, 5 из 12 модулей из исходников (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules`): `mi_rmap_efficiency` (vendor_dlkm);
`miev`, `mkp`, `mm-monitor-platform-mt6789` (модуль `mm_monitor_platform_mt6789`),
`mmprofile` (vendor_ramdisk). Стоковые `.ko` для сверки — `stock-vramdisk` и
`stock-dlkm/lib/modules`. Каталог назван `b06_misc`, а стенд —
`/mnt/ssd/kernel-src/b06-misc-build/`: `modules/b06/`, `b06-build/` заняты волной B06
clock/pwrap/pmic (25.12).

**Подпачка 1 (5 модулей) собрана (`BUILD_OK`, `ИТОГ: 5/5 OK`), сверена (`verify_mod.py`
5/5 OK), лежит в дереве** (`vendor_dlkm/`, `vendor_ramdisk/`). На телефон не прошивалась.
Остальные 7 модулей batch B06 — подпачка 2 (все `source`): `monitor_hang`, `mrdump`,
`mtk_apu_power_throttling`, `mtk_battery_oc_throttling`, `mtk_bp_thl`,
`mtk_cm_ipi_legacy_v1`, `mtk_cm_mgr_legacy_v1`.

## Состав (подпачка 1)

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `mi_rmap_efficiency` | vendor_dlkm | tanzanite `drivers/misc/mediatek/mi_rmap_efficiency/mi_rmap_efficiency.c` | 17728 / `720a6d61acecdc773efc27ce420ed083b3994fd70941ff2d21f77ed765c7b371` | OK: 15/15, 8/8 (0), 0/0, — |
| `miev` | vendor_ramdisk | tanzanite `drivers/misc/xiaomi/miev/` (2 `.c`) | 38272 / `864c33bd60075620cc8542126f850add86cdf9ad434208b67aecd4107bc6dda4` | OK: 42/42, 20/20 (0), 6/6, — |
| `mkp` | vendor_ramdisk | tanzanite `drivers/misc/mediatek/mkp/` (10 `.c`, вкл. `ext/mkp_pcpu.c`) | 89088 / `c0e0d01d14f360be61939f2939001b7cf0120f8de40fa565209feaa139a527ce` | OK: 76/76, 92/92 (0, +2 лок.), 0/0, `mrdump` |
| `mm-monitor-platform-mt6789` | vendor_ramdisk | tanzanite `drivers/misc/mediatek/mm_monitor/mm-monitor-platform-mt6789.c` | 14944 / `3e0edde38bf660ed6733ac0f16756add3cd664ff90def517dc70fa08ba4093fd` | OK: 2/2, 9/9 (0), 8/8, — |
| `mmprofile` | vendor_ramdisk | tanzanite `drivers/misc/mediatek/mmp/src/mmprofile.c` | 87696 / `19df083d196ef4d4f88a6633c15303d3caa61e25880459311be8534e418b6668` | OK: 46/46, 41/42 (0, +3 лок.), 17/17, `aee_aed` |

**5/5 OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(`patch_exports_to_stock.py`: 0 CRC пропатчено у всех 5 — экспортные CRC уже равны стоку),
`depends` и modinfo совпадают со стоком. «+N лок.» — локальные функции built, которых нет в
стоке (инлайнинг/версия компилятора), real-diff 0: `mkp` +2 (`do_policy_action_warning`,
`get_reserved_memory`), `mmprofile` +3 (`mmprofile_force_start`, `mmprofile_remote_start`,
`process_dbg_cmd`; в стоке локальная `mmprofile_register_static_events`).

## Отличия конфигурации и грабли

- **`mmprofile` — из `src/mmprofile.c`, а НЕ из `dummy/mmprofile.c`** (в `status.tsv` путь
  указывает dummy). В стоке 305 17 экспортов, среди них `mmprofile_enable_ftrace_event` /
  `_recursive` и `mmprofile_start`, 46 импортов (`debugfs_create_*`, `proc_*`, `misc_register`,
  `aee_is_printk_too_much`, `aee_kernel_warning_api_func`) — это `src/`-вариант (в DWARF стока
  путь `.../mediatek/mmp/src/mmprofile.c`); dummy даёт 13 экспортов и нет debugfs/ftrace.
  `mk/mmprofile.mk`: `mmprofile-y := src/mmprofile.o`, `-I$(src)` (`mmprofile_internal.h`);
  `CONFIG_MTK_AEE_FEATURE=1` уже в `mgk_defs.mk` (`mt-plat/aee.h` из
  `-I$(DMP)/drivers/misc/mediatek/include` в common.mk) → `depends: aee_aed`.
  `CONFIG_MTK_MMPROFILE_DEBUG` и `CONFIG_MTK_GMO_RAM_OPTIMIZE` (`FORBID_MMP_START`) не заданы —
  как в tanzanite defconfig (`CONFIG_MMPROFILE=m`).
- **`mkp`.** 10 объектов по `BUILD.bazel` (`mkp_main policy mkp_hvc mkp_api ksym mkp_demo
  mkp_rbtree helper mkp_module ext/mkp_pcpu`), `-DDEMO_MKP -DDEBUG_MKP_ENABLED
  -Wno-unused-but-set-variable` (как Makefile донора `demo_mkp = true`), include
  `-I$(src)` (trace events `trace_mkp.h`/`trace_mtk_mkp.h`), `-I$(srctree)/drivers/android`
  (`debug_kinfo.h`), `-I$(srctree)/arch/arm/include`, `-I$(srctree)/security/selinux/include`,
  `-I$(DMP)/drivers/misc/mediatek/{geniezone/public,mkp,aee/mrdump}` (`mrdump_helper.h`).
  `depends: mrdump` (импорты `aee_get_*`).
- **`miev`.** `miev-y := midevice.o mievent.o`, `-I$(src)`; `<miev/mievent.h>` берётся из
  `$DMP/include` (снимок в `src/MTK_kernel_device_modules/include/miev/mievent.h`),
  `CONFIG_MIEV=1` уже в `mgk_defs.mk` (заголовок проверяет `IS_ENABLED(CONFIG_MIEV)`).
  Экспорты `cdev_tevent_*` (6).
- **`mm_monitor_platform_mt6789`.** `obj-m := mm-monitor-platform-mt6789.o` (имя `.ko` с
  дефисами); include `-I$(src)` (`mtk-mm-monitor-controller.h`),
  `-I$(DMP)/drivers/misc/mediatek/include`, `-I$(DMP)/include/dt-bindings/memory`
  (`mt6789-smi-pd.h`). 2 импорта (`_printk`, `module_layout`), 8 экспортов.
- **`mi_rmap_efficiency`.** `-I$(src)`; `<trace/hooks/{mm,vmscan}.h>` из GKI
  (`common/include/trace/hooks/`). Зависит от tracepoint-хуков `android_vh_page_*`.
- `common.mk` — копия b05_misc с `include $(B06)/mgk_defs.mk`; `mgk_defs.mk` — из b05_misc
  (конфиг 2.27).

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b06_misc/build.sh
```

Юнит `emerald-kernel-mod`, clang r547379, `out/.config` 2.27 (6.12.30), `stock.symvers.all`.
Стенд — `/mnt/ssd/kernel-src/b06-misc-build/` (`mods/`, `stripped/`, `verify/*.json`), выходы —
`b06-misc-build/stripped/*.ko`, лог — `b06-misc-build/build-YYYYMMDD.log` (последний:
`build-20261226.log`, `BUILD_OK`, `ИТОГ: 5/5 OK`). `build.sh` после strip сам запускает
`verify_mod.py --json` по каждому `.ko`, печатает таблицу «модуль: OK/RISK/FAIL
(имп. / kCFI / эксп. / depends)» и строку `ИТОГ: N/N OK`.

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b06-misc-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

`vermagic` у всех собранных — локальный `6.12.30-4k-g6e872b4863d6` (как у всех волн).

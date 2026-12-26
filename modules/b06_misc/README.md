# b06_misc — волна B06 (mtk-misc): все 12 модулей из исходников, прошиты и проверены на телефоне (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12 (`MTK_kernel_device_modules`).
**Подпачка 1:** `mi_rmap_efficiency` (vendor_dlkm); `miev`, `mkp`,
`mm-monitor-platform-mt6789` (модуль `mm_monitor_platform_mt6789`), `mmprofile` (vendor_ramdisk).
**Подпачка 2:** `mtk_bp_thl`, `mtk_battery_oc_throttling`, `mtk_apu_power_throttling`
(vendor_dlkm); `mrdump`, `monitor_hang` (vendor_ramdisk).
**Подпачка 3:** `mtk_cm_ipi_legacy_v1`, `mtk_cm_mgr_legacy_v1` (vendor_dlkm).
Стоковые `.ko` для сверки — `stock-vramdisk` и `stock-dlkm/lib/modules`. Каталог назван
`b06_misc`, а стенд — `/mnt/ssd/kernel-src/b06-misc-build/`: `modules/b06/`, `b06-build/`
заняты волной B06 clock/pwrap/pmic (25.12).

**Все 12 модулей собраны (`BUILD_OK`, `ИТОГ: 12/12 OK`), сверены (`verify_mod.py` 12/12 OK),
лежат в дереве** (`vendor_dlkm/`, `vendor_ramdisk/`), **прошиты и проверены на телефоне**
26.12 (12/12 `Live`, initcall 0; слот `_a`); коммиты `85067f7` (подпачка 1), `c705d70`
(подпачки 1–2), `4db5d5f` (подпачка 3), все `port: adapt mtk-misc modules (batch B06)`.
В `status.tsv` все 12 → `tested`.

## Состав

| Модуль | Подпачка | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|---|
| `mi_rmap_efficiency` | 1 | vendor_dlkm | tanzanite `drivers/misc/mediatek/mi_rmap_efficiency/mi_rmap_efficiency.c` | 17728 / `720a6d61acecdc773efc27ce420ed083b3994fd70941ff2d21f77ed765c7b371` | OK: 15/15, 8/8 (0), 0/0, — |
| `miev` | 1 | vendor_ramdisk | tanzanite `drivers/misc/xiaomi/miev/` (2 `.c`) | 38272 / `864c33bd60075620cc8542126f850add86cdf9ad434208b67aecd4107bc6dda4` | OK: 42/42, 20/20 (0), 6/6, — |
| `mkp` | 1 | vendor_ramdisk | tanzanite `drivers/misc/mediatek/mkp/` (10 `.c`, вкл. `ext/mkp_pcpu.c`) | 89088 / `c0e0d01d14f360be61939f2939001b7cf0120f8de40fa565209feaa139a527ce` | OK: 76/76, 92/92 (0, +2 лок.), 0/0, `mrdump` |
| `mm-monitor-platform-mt6789` | 1 | vendor_ramdisk | tanzanite `drivers/misc/mediatek/mm_monitor/mm-monitor-platform-mt6789.c` | 14944 / `3e0edde38bf660ed6733ac0f16756add3cd664ff90def517dc70fa08ba4093fd` | OK: 2/2, 9/9 (0), 8/8, — |
| `mmprofile` | 1 | vendor_ramdisk | tanzanite `drivers/misc/mediatek/mmp/src/mmprofile.c` | 87696 / `19df083d196ef4d4f88a6633c15303d3caa61e25880459311be8534e418b6668` | OK: 46/46, 41/42 (0, +3 лок.), 17/17, `aee_aed` |
| `mrdump` | 2 | vendor_ramdisk | tanzanite `drivers/misc/mediatek/aee/mrdump/` (5 `.c` + `mrdump_arm64.c`, `desc/`) | 143840 / `3bb728effff951f8fb187bbc7855ac08da1dd60dfa3f1426eb2c6e43b30d2da3` | OK: 78/78, 132/132 (0, +4 лок.), 38/38, — |
| `monitor_hang` | 2 | vendor_ramdisk | tanzanite `drivers/misc/mediatek/monitor_hang/` (2 `.c`) | 73928 / `61171ef4b45db8606b76eab35a03291656e45caebaec785d818923ea4a1635aa` | OK: 88/88, 35/35 (0), 4/4, `mrdump` |
| `mtk_bp_thl` | 2 | vendor_dlkm | tanzanite `drivers/misc/mediatek/power_throttling/mtk_bp_thl.c` (+ `.h`, `mtk_md_power_throttling.h`) | 49072 / `e3e41084440a0a6ff6563f30778ca39f05807985d55681e6abbef46c6363304d` | OK: 40/40, 23/24 (0), 3/3, `ccci_md_all` |
| `mtk_battery_oc_throttling` | 2 | vendor_dlkm | tanzanite `.../power_throttling/mtk_battery_oc_throttling.c` (+ `.h`) | 47984 / `cae804f66a7726009d448cf3e8632629ec8b8b1c34fce57f1e7d909493541f62` | OK: 39/39, 23/23 (0), 3/3, — |
| `mtk_apu_power_throttling` | 2 | vendor_dlkm | tanzanite `.../power_throttling/mtk_apu_power_throttling.c` (+ `.h`) | 25400 / `d5f222318e946a4b7efd8205608421e34a6e02ce32b6ed4fbe90966bf2bc13d4` | OK: 17/17, 11/11 (0), 3/3, `mtk_low_battery_throttling,mtk_battery_oc_throttling,mtk_bp_thl` |
| `mtk_cm_ipi_legacy_v1` | 3 | vendor_dlkm | tanzanite `drivers/misc/mediatek/cm_mgr_legacy_v1/mtk_cm_ipi.c` (+ `mtk_cm_ipi.h`) | 15704 / `9adec7f551dff04fbdf9095e450e28e3705357c5a50539709fb201c559000976` | OK: 5/5, 5/5 (0), 5/5, `tinysys-scmi` |
| `mtk_cm_mgr_legacy_v1` | 3 | vendor_dlkm | tanzanite `.../cm_mgr_legacy_v1/mtk_cm_mgr_common.c` (+ `mtk_cm_mgr_common.h`) | 74176 / `bd719c8f884f085eb8718648db0d1c8700118cf006eb5135b4de7cc8ce7ebf39` | OK: 38/38, 44/44 (0), 42/42, `mtk_cm_ipi_legacy_v1,mtk_disp_notify` |

**12/12 OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(`patch_exports_to_stock.py`: `mtk_cm_mgr_legacy_v1` 2 — `cm_mgr_check_dts_setting`,
`cm_mgr_set_pdev`; остальные 0), `depends` и modinfo совпадают со стоком. «+N лок.» — локальные
функции built, которых нет в стоке (инлайнинг/версия компилятора), real-diff 0: `mkp` +2
(`do_policy_action_warning`, `get_reserved_memory`), `mmprofile` +3 (`mmprofile_force_start`,
`mmprofile_remote_start`, `process_dbg_cmd`; в стоке локальная `mmprofile_register_static_events`),
`mrdump` +4 (`aee_rr_show_in_log`, `mrdump_cblock_update`, `print_pstate`, `show_kaslr`); в
стоке локальная `parse_md_setting` у `mtk_bp_thl`.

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
- **`miev`.** `miev-y := midevice.o mievent.o`, `-I$(src)`; `<miev/mievent.h>` из
  `$DMP/include` (снимок в `src/.../include/miev/`), `CONFIG_MIEV=1` уже в `mgk_defs.mk`.
  Экспорты `cdev_tevent_*` (6).
- **`mm_monitor_platform_mt6789`.** `obj-m := mm-monitor-platform-mt6789.o` (`.ko` с дефисами);
  include `-I$(src)` (`mtk-mm-monitor-controller.h`), `-I$(DMP)/drivers/misc/mediatek/include`,
  `-I$(DMP)/include/dt-bindings/memory` (`mt6789-smi-pd.h`); 2 импорта, 8 экспортов.
- **`mi_rmap_efficiency`.** `-I$(src)`; `<trace/hooks/{mm,vmscan}.h>` из GKI
  (`common/include/trace/hooks/`); импорт tracepoint-хуков `android_vh_page_*`.
- **`mrdump`.** 6 объектов: `mboot_params.o mrdump_control.o mrdump_helper.o mrdump_mini.o
  mrdump_panic.o mrdump_arm64.o` (arm64, не `mrdump_arm.o`; `arch_initcall` + `module_exit`);
  include `-I$(src)`, `aee`, `aee/mrdump`, `include`, `include/mt-plat` (`<mrdump.h>`),
  `mmp`, `log_store`, `mtprof`, `mediatek_v2`, `-I$(srctree)/kernel`
  (`<printk/printk_ringbuffer.h>`, `<sched/sched.h>`), `-I$(srctree)/drivers/android`
  (`debug_kinfo.h`); `KASAN_SANITIZE := n`; param `lbaooo`; 38 экспортов (`aee_get_*`,
  `aee_rr_*`, `mrdump_*`). `CONFIG_MTK_AEE_IPANIC=1` уже в `mgk_defs.mk`.
- **`monitor_hang`.** `monitor_hang-y := hang_detect.o hang_unwind.o`; include `-I$(src)`,
  `aee` (`"aed/aed.h"`), `aee/mrdump` (`"mrdump/mrdump_mini.h"`), `include`, `include/mt-plat`,
  `-I$(srctree)/arch/arm64/include`, `-I$(srctree)/kernel` (`-I$(srctree)/include` не нужен —
  собралось 88/88). `depends: mrdump` (`aee_rr_rec_hang_detect_timeout_count`,
  `mrdump_common_die`, `mrdump_regist_hang_bt`, `mrdump_mini_add_hang_raw`); экспорты
  `monitor_hang_regist_ldt`, `register_hang_callback`, `unregister_hang_callback`.
  `CONFIG_MTK_HANG_DETECT=1`, `CONFIG_MTK_HANG_DETECT_DB=1`, `CONFIG_MTK_AEE_IPANIC=1` уже в
  `mgk_defs.mk`; `HANG_PROC`/`HANG_YOCTO`/`HANG_DETECT_LOG` не заданы (как в defconfig).
- **`mtk_bp_thl`.** 1 объект (`mtk_bp_thl_dbg.c` не входит); include `-I$(src)`,
  `power_throttling`, `include/mt-plat` (`mtk_ccci_common.h`). `CONFIG_MTK_ECCCI_DRIVER=1` уже
  в `mgk_defs.mk` → `exec_ccci_kern_func`, `ccci_set_power_throttle_cb` → `depends: ccci_md_all`;
  экспорты `register_bp_thl_*` (3).
- **`mtk_battery_oc_throttling`.** 1 объект; include `-I$(src)`, `power_throttling`;
  `<linux/mfd/mt635x|mt6377/registers.h>`, `<mt6397/core.h>` из `$DMP/include` (common.mk).
- **`mtk_apu_power_throttling`.** 1 объект; include `-I$(src)`, `power_throttling`
  (`mtk_{low_battery,battery_oc}_throttling.h`, `mtk_bp_thl.h`); флаги
  `CONFIG_MTK_LOW_BATTERY_POWER_THROTTLING=1`, `CONFIG_MTK_BATTERY_OC_POWER_THROTTLING=1`,
  `CONFIG_MTK_BATTERY_PERCENT_THROTTLING=1` уже в `mgk_defs.mk` (иначе выпадают импорты
  `register_low_battery_notify`/`register_battery_oc_notify`/`register_bp_thl_notify`) →
  `depends: mtk_low_battery_throttling,mtk_battery_oc_throttling,mtk_bp_thl`;
  `mtk_low_battery_throttling` не собирается (стоковый, волна B07).
- **`mtk_cm_ipi_legacy_v1`**, **`mtk_cm_mgr_legacy_v1`** — оба из каталога донора
  `drivers/misc/mediatek/cm_mgr_legacy_v1/` (скопирован целиком; в shadow у каждого модуля своя
  копия). `mtk_cm_ipi_legacy_v1-y := mtk_cm_ipi.o`, include `-I$(src)`, `cm_mgr_legacy_v1`,
  `tinysys_scmi` (`<tinysys-scmi.h>` + `protocol.h`), `depends: tinysys-scmi`. `mtk_cm_mgr_legacy_v1-y
  := mtk_cm_mgr_common.o`, include `-I$(src)`, `cm_mgr_legacy_v1`, `mediatek_v2`
  (`mtk_disp_notify.h`), `tinysys_scmi`, `include/mt-plat` (`dvfsrc-exp.h`; `<mtk_dvfsrc.h>`,
  `<dramc.h>` — из `$DMP/include`, common.mk). `-Wall -Werror` из BUILD.bazel НЕ добавлялись
  (в WARN волны `-Wno-error`). CONFIG уже в `mgk_defs.mk`: `CONFIG_MTK_CM_IPI=1` (ветка CM_IPI:
  импорты `cm_ipi_init`/`cm_get_ipi_enable`/`cm_mgr_to_sspm_command`, как в стоке; ветки
  `USE_CM_MGR_AT_SSPM`/`TINYSYS_SSPM_V1/V2`/`sspm_ipi*.h` не компилируются), `CONFIG_MTK_DVFSRC=1`,
  `CONFIG_MTK_DRAMC=1`; `CONFIG_MTK_CM_MGR_MT6877` не задан (как в defconfig, только неиспользуемый
  enum). `mtk_cm_mgr_mt6789` в B06 не входит.
- `power_throttling/` и `cm_mgr_legacy_v1/` скопированы целиком (несколько модулей из разных `.c`
  одного каталога); в shadow каждый модуль получает копию в `mods/<модуль>/drivers/misc/mediatek/...`.
- `common.mk` — копия b05_misc с `include $(B06)/mgk_defs.mk`; `mgk_defs.mk` — из b05_misc
  (конфиг 2.27). `src/` — снимок `drivers/misc/mediatek/{mi_rmap_efficiency,mkp,mm_monitor,mmp,
  monitor_hang,power_throttling,aee/mrdump,cm_mgr_legacy_v1}`, `drivers/misc/xiaomi/miev`,
  `include/miev/mievent.h`.

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b06_misc/build.sh
```

Юнит `emerald-kernel-mod`, clang r547379, `out/.config` 2.27 (6.12.30), `stock.symvers.all`.
Стенд — `/mnt/ssd/kernel-src/b06-misc-build/` (`mods/`, `stripped/`, `verify/*.json`), выходы —
`b06-misc-build/stripped/*.ko`, лог — `b06-misc-build/build-YYYYMMDD.log` (последний:
`build-20261226.log`, `BUILD_OK`, `ИТОГ: 12/12 OK`, все 12 модулей подпачек 1–3; выборочно —
`build.sh mrdump mtk_cm_ipi_legacy_v1`). `build.sh` после strip сам запускает
`verify_mod.py --json` по каждому `.ko`, печатает таблицу «модуль: OK/RISK/FAIL
(имп. / kCFI / эксп. / depends)» и строку `ИТОГ: N/N OK`.

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b06-misc-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

`vermagic` у всех собранных — локальный `6.12.30-4k-g6e872b4863d6` (как у всех волн).

## Проверка на телефоне (26.12, ~10:25, слот `_a`, 2.27, userdebug)

Прошито 26.12: `vendor_boot_a` = `85ff56909215dd852705b22aec949821dd4ae56a19c7ad9471e2765074a36125`
(67 108 864 Б) из bootloader; `vendor_dlkm_a` = `8141c9bd6148ab1672396c73b9244ca5df25260b4f7b2cb06292d73f08421dba`
(46 329 856 Б) из fastbootd с `resize-logical-partition vendor_dlkm_a 46329856` (раздел вырос
46 084 096 → 46 329 856; образы и скрипты — `/mnt/ssd/kernel-src/b06-misc-image/`).
Бэкап/откат B05 — `/mnt/hdd/emerald-backups/kit-20261226-b06/` (`vendor_boot_a-b05-base.img`
`797208c4…`, `vendor_dlkm_a-b05-base.img` `3de0c204…`, `SHASUMS.txt`, `README.txt`; откат —
`vendor_boot_a` из bootloader, `vendor_dlkm_a` из fastbootd с resize обратно 46084096).

- `boot_completed=1`, `Enforcing`, `userdebug`, `adb root`; **12/12 `Live`**, 12 модулей B05
  (`mcupm`, `mdp_drv_mt6789`, `hqsysfs`, …) тоже Live.
- **initcall `returned 0` у 10 модулей с `module_init`** (mrdump, mkp, miev, monitor_hang,
  mmprofile, mm_monitor_platform_mt6789, mtk_battery_oc_throttling, mtk_bp_thl,
  mtk_apu_power_throttling, mi_rmap_efficiency). `mtk_cm_ipi_legacy_v1` и
  `mtk_cm_mgr_legacy_v1` — библиотечные без своего `module_init`: их вызывает
  `mtk_cm_mgr_mt6789` (`cm_ipi_init scmi_cm_id 7`, «cm ipi is ready!», `platform_cm_mgr_probe
  Done`, probe `c530000.cm_mgr` returned 0) — как и в стоке/B05.
- sha256 6 `.ko` в `/vendor_dlkm/lib/modules` совпали со сборкой (`sha256sum -c` OK);
  6 ramdisk-модулей Live, `vendor_boot_a` на устройстве = sha образа.
- Узлы: `/dev/miev` (504,0), `/dev/mmp` (misc 115), `/proc/{miev,mmprofile}`,
  `/sys/module/mrdump/parameters/lbaooo=0`, holders: `monitor_hang`←mrdump, `mmprofile`←
  mdp_drv_mt6789/mediatek_drm_v1/mtk_mml/…, `mtk_cm_mgr_legacy_v1`←mtk_cm_mgr_mt6789,mtk_fpsgo_v3,
  `mtk_cm_ipi_legacy_v1`←mtk_cm_mgr_mt6789,mtk_cm_mgr_legacy_v1, `mm_monitor_platform_mt6789`←
  mtk_mm_monitor_controller; `/sys/kernel/cm_mgr/dbg_cm_mgr`; mievent работает; camera 3 устройства.
- dmesg: без kCFI/Oops/BUG/hung task (5 WARNING/5 Call trace — как на B05); FATAL 0, ANR 0;
  AVC 94 (B05 105, те же классы; `/dev/miev` getattr был и в B05); dropbox новых записей нет;
  thermal 0, батарея 100 %. Регрессов нет. Логи —
  `~/projects/emerald-build/logs/phone/2026-12-26-1025-b06-misc-test/` (`summary.txt` и полные
  `dmesg.txt`, `logcat.txt`, `module-sha-dlkm.txt`, `partitions.txt`).
- `status.tsv`: все 12 → `tested`; отчёт —
  `~/projects/emerald-buildnotes/reports/task-B06-mtk-misc-wave.md`.

# b07_misc — волна B07 (mtk-misc): все 12 модулей из исходников, прошиты и проверены на телефоне (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12 (`MTK_kernel_device_modules`).
**Подпачка 1:** `mtk_cm_mgr_mt6789`, `mtk_composite` (`mtk-composite.ko`),
`mtk_cpu_power_throttling`, `mtk_dynamic_loading_throttling` (vendor_dlkm);
`mtk_dvfsrc_helper` (`mtk-dvfsrc-helper.ko`, vendor_ramdisk).
**Подпачка 2 (vendor_dlkm):** `mtk_low_battery_throttling`, `mtk_ioctl_powerhal`,
`mtk_ioctl_touch_boost`, `mtk_irtx_pwm`, `mtk_lpm_legacy` (`mtk-lpm-legacy.ko`).
**Подпачка 3 (vendor_dlkm):** `mtk_lpm_dbg_common_v1_legacy`
(`mtk-lpm-dbg-common-v1-legacy.ko`), `mtk_lpm_dbg_mt6789_legacy`
(`mtk-lpm-dbg-mt6789-legacy.ko`).
Стоковые `.ko` для сверки — `stock-vramdisk` и `stock-dlkm/lib/modules`. Каталог назван
`b07_misc`, а стенд — `/mnt/ssd/kernel-src/b07-misc-build/`: `modules/b07/`, `b07-build/`,
`b07-image/` заняты волной B07 clock/mmc (25.12).

**Все 12 модулей собраны (`BUILD_OK`, `ИТОГ: 12/12 OK`), сверены (`verify_mod.py` 12/12 OK),
лежат в дереве** (`vendor_dlkm/`, `vendor_ramdisk/`) и **прошиты/проверены на телефоне** 26.12
(12/12 `Live`, Enforcing, слот `_a`); коммиты `2a7bff7` (подпачка 1), `a0fce3d` (подпачки 1–2),
`584ba70` (подпачка 3), все `port: adapt mtk-misc modules (batch B07)`. В `status.tsv` все
12 → `tested`.

## Состав

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `mtk_cm_mgr_mt6789` | vendor_dlkm | tanzanite `drivers/misc/mediatek/cm_mgr_legacy_v1/mtk_cm_mgr_mt6789.c` | 32320 / `ba415c6e70606477ac5bf11c21413b5e69bd39fd8663f3739209e3da55b0c36b` | OK: 52/52, 12/12 (0, +1 лок.), 6/6, `mtk_cm_mgr_legacy_v1,mtk_dramc,mtk_cm_ipi_legacy_v1,mtk-dvfsrc` |
| `mtk-composite` (modinfo `mtk_composite`) | vendor_dlkm | tanzanite `drivers/misc/mediatek/flashlight/mtk-composite.c` (+ `.h`) | 22944 / `f8f4bdd9d0fe81279f469a5c1f9cb6f348fb4b419724cc102488e85b3c28de36` | OK: 26/26, 7/7 (0, +1 лок.), 0/0, — |
| `mtk_cpu_power_throttling` | vendor_dlkm | tanzanite `.../power_throttling/mtk_cpu_power_throttling.c` (+ `.h`, trace header) | 74696 / `3b5c5ce7411f9464129069ade06bc6711a82ae56d27ec49f43c706de5b8591b1` | OK: 52/52, 44/44 (0), 1/1, `mtk_low_battery_throttling,mtk_battery_oc_throttling,mtk_bp_thl` |
| `mtk-dvfsrc-helper` (modinfo `mtk_dvfsrc_helper`) | vendor_ramdisk | tanzanite `drivers/misc/mediatek/dvfsrc/` (10 `.c`) | 182776 / `5e5e2caa016f28f1ca8fa70010d5f2204bf6d79b30eac0a64b164e6262704829` | OK: 76/76, 118/119 (0, +2 лок.), 20/20, `mtk-dvfsrc,mtk-mmdvfs-debug,mtk_dramc,aee_aed` |
| `mtk_dynamic_loading_throttling` | vendor_dlkm | tanzanite `.../power_throttling/mtk_dynamic_loading_throttling.c` (+ `.h`) | 36944 / `10af95518dc9191c05f0c353e18a163e7e27874c5cb21431bef99ab5cf9b17c5` | OK: 41/41, 9/9 (0, +4 лок.), 1/1, — |
| `mtk_low_battery_throttling` | vendor_dlkm | tanzanite `.../power_throttling/mtk_low_battery_throttling.c` (+ `.h`, `_trace.h`) | 121312 / `c35f9fdab4198fad15437e0044b83a4a0b136e63a16e94d2aaa58e512e1e2682` | OK: 74/74, 66/67 (0, +1 лок.), 4/4, `pmic_lbat_service,pmic_lvsys_notify` |
| `mtk_ioctl_powerhal` | vendor_dlkm | tanzanite `.../performance/perf_ioctl/ioctl_powerhal.c` (+ `.h`) | 25288 / `173d9ac1d56c3a3d0f364447bc4ba542fc4847a3800dd5ad95abd8a508bad622` | OK: 15/15, 8/8 (0), 12/12, — |
| `mtk_ioctl_touch_boost` | vendor_dlkm | tanzanite `.../performance/perf_ioctl/ioctl_touch_boost.c` (+ `.h`) | 15848 / `710d5310af3319ec248d72441ed9254c4df72cfe527e9336d727de0ae45ac4d3` | OK: 10/10, 5/5 (0), 2/2, — |
| `mtk_irtx_pwm` | vendor_dlkm | tanzanite `drivers/misc/mediatek/irtx/mtk_irtx_pwm.c` | 17512 / `2fea4e5c49ea3f8cfba3ec6c8289855fa77dd750647050b46e33e8ec34a42643` | OK: 16/16, 6/6 (0), 0/0, `mtk-pwm` |
| `mtk-lpm-legacy` (modinfo `mtk_lpm_legacy`) | vendor_dlkm | tanzanite `drivers/misc/mediatek/lpm_legacy/` (15 `.c`) | 102008 / `345a36a55f43d035de33574c1edfa695358825e0e0a613db12843815a80ca487` | OK: 77/77, 92/92 (0), 48/48, — |
| `mtk-lpm-dbg-common-v1-legacy` (modinfo `mtk_lpm_dbg_common_v1_legacy`) | vendor_dlkm | tanzanite `.../lpm_legacy/modules/debug/{v1,v1/gs,cpc_v3}/` (18 `.c`) | 159312 / `819f71a5c88e6032a3d998c599f8be0e8008a6fa8dd308858366a2566a2fe43e` | OK: 103/103, 125/125 (0), 27/27, `mtk-lpm-legacy` |
| `mtk-lpm-dbg-mt6789-legacy` (modinfo `mtk_lpm_dbg_mt6789_legacy`) | vendor_dlkm | tanzanite `.../lpm_legacy/modules/debug/k6789/` (9 `.c`) | 78472 / `781451de9e5d1e9ee96cd134a280b054cc3d8c66569cb58f3cf5971fe00555c3` | OK: 51/51, 26/26 (0), 0/0, `mtk-lpm-dbg-common-v1-legacy,mtk-lpm-legacy` |

**12/12 OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(`patch_exports_to_stock.py`: 0 CRC пропатчено у всех 12 — экспортные CRC уже равны стоку),
`depends` и modinfo совпадают со стоком. «+N лок.» — локальные функции built, которых нет в
стоке (инлайнинг/версия компилятора), real-diff 0: `mtk_cm_mgr_mt6789` +1
(`cm_mgr_check_dram_type`), `mtk-composite` +1 (`fl_probe_complete`), `mtk-dvfsrc-helper` +2
(`dvfsrc_dump`, `mtk_dvfsrc_opp_setting_v4`; в стоке локальная `mtk_dvfsrc_regmap_debug_setting`),
`mtk_dynamic_loading_throttling` +4 (`dlpt_parse_dt`, `get_dlpt_imix`, `pmic_uvlo_init`,
`update_dlpt_imix_r`), `mtk_low_battery_throttling` +1 (`pt_notify_init`; в стоке локальная
`KTF_check_vbat`).

## Отличия конфигурации и грабли

- **`mtk_cpu_power_throttling`: `-UCONFIG_MTK_CPU_POWER_THROTTLING`.** Сток собран как `=m`, а
  исходник определяет `CREATE_TRACE_POINTS` под `#if !IS_BUILTIN(CONFIG_MTK_CPU_POWER_THROTTLING)`;
  `mgk_defs.mk` волны задаёт `-DCONFIG_MTK_CPU_POWER_THROTTLING=1`, что `IS_BUILTIN` считает
  `=y` → без `-U` пропали бы tracepoints и импорты `bpf_trace_run1/2`, `trace_event_*`,
  `perf_trace_*`. Include `-I$(src)`, `power_throttling`, `sched/core_ctl` (`core_ctl.h`).
- **`mtk_dvfsrc_helper`.** 10 объектов (`dvfsrc-helper`, `dvfsrc-debug-v3`, `dvfsrc-debug-v2`,
  `dvfsrc-sysfs`, `dvfsrc-met`, `dvfsrc-met-v6873`, `dvfsrc-met-v6983`, `dvfsrc-mb`,
  `dvfsrc-debugfs`, `dvfsrc-vsmr`); **`-DCONFIG_MTK_DVFSRC_MET=1`** (в стоке MET включён:
  `mtk_dvfsrc_met_init`, `mt6873_met_config`, `mt6983_met_config`; в `mgk_defs.mk` только
  `CONFIG_MTK_DVFSRC_MET_MT6873=1`); include `-I$(src)`, `dvfsrc`, `include/mt-plat`
  (`aee.h`, `dvfsrc-exp.h`), `mmdvfs` (`mtk-mmdvfs-debug.h`); `obj-m := mtk-dvfsrc-helper.o`.
- **`mtk_cm_mgr_mt6789`.** Из `cm_mgr_legacy_v1/` (include `-I$(src)`, `cm_mgr_legacy_v1`,
  `gpu/drm/mediatek/mediatek_v2`, `tinysys_scmi`, `include/mt-plat`); `CONFIG_MTK_CM_IPI=1`,
  `CONFIG_MTK_DVFSRC=1`, `CONFIG_MTK_DRAMC=1` уже в `mgk_defs.mk`; `-Wall -Werror` из
  BUILD.bazel не добавлял. **Грабля `depends`:** modpost пишет `MODULE_INFO(depends)` в
  порядке неразрешённых символов .o (сток собран kleaf/LTO) — набор тот же, порядок был
  другой; `patch_depends_to_stock.py` (вызывается `build.sh` после `patch_exports_to_stock.py`)
  переставляет токены в `.modinfo` на месте (длина та же) только при равном множестве токенов
  (поэтому `verify_mod.py` снова даёт OK).
- **`mtk_composite`.** `obj-m := mtk-composite.o` → `mtk-composite.ko` (modinfo
  `mtk_composite`), include `-I$(src)`, `.../mediatek/flashlight`; V4L2 composite, 26 импортов;
  `CONFIG_MEDIA_CONTROLLER=y`, `CONFIG_OF`, `CONFIG_COMPAT` из out/.config.
- **`mtk_dynamic_loading_throttling`.** include `-I$(src)`, `power_throttling`;
  `<linux/mfd/mt635x|mt6363|mt6377|mt6661/registers.h>`, `<mt6397/core.h>` из `$DMP/include`;
  `CONFIG_MTK_DYNAMIC_LOADING_POWER_THROTTLING=1` уже в `mgk_defs.mk`; `CONFIG_IIO=y` из ядра.
- **`mtk_low_battery_throttling`.** Из `power_throttling/` (include `-I$(src)`,
  `power_throttling`; `mtk_low_battery_throttling.h`, `_trace.h`, `pmic_lbat_service.h`,
  `pmic_lvsys_notify.h`); `CREATE_TRACE_POINTS` в исходнике безусловный;
  `CONFIG_MTK_LOW_BATTERY_POWER_THROTTLING=1` уже в `mgk_defs.mk`; `depends:
  pmic_lbat_service,pmic_lvsys_notify` (модули волны B06 clock/pmic 25.12, в дереве).
- **`mtk_ioctl_powerhal`, `mtk_ioctl_touch_boost`.** Из `performance/perf_ioctl/`:
  `mtk_ioctl_powerhal-y := ioctl_powerhal.o`, `mtk_ioctl_touch_boost-y := ioctl_touch_boost.o`;
  include `-I$(src)`, `performance`, `perf_ioctl`. `CONFIG_COMPAT=y` из out/.config;
  экспорты `powerhal_adpf_*_fp`/`powerhal_dsu_sport_mode_fp` (12) и `touch_boost_get_cmd_fp`
  (2); depends пусто.
- **`mtk_irtx_pwm`.** include `-I$(src)`, `drivers/misc/mediatek/include` (`<mt-plat/mtk_pwm.h>`,
  `<mt-plat/mtk_pwm_hal.h>`), `pwm/pwm_v2/include` (как BUILD.bazel; Makefile донора ссылался
  на `pwm_v1/include`). `CONFIG_MTK_IRTX_PWM_SUPPORT=1`, `CONFIG_MTK_PWM=1` уже в
  `mgk_defs.mk`; `-Wall -Werror` из BUILD.bazel не добавлял; `MTK_IRTX_PWM_TEST_ENABLED`
  источником не используется; `depends: mtk-pwm`, 0 экспортов.
- **`mtk_lpm_legacy`.** `obj-m := mtk-lpm-legacy.o`, 15 объектов по glob из
  `lpm_legacy/BUILD.bazel`: `lpm_call.o lpm_module.o lpm_registry.o`,
  `lpm_trace_event/lpm_trace_event.o`, `platform/{lpm_platform,lpm_irqremain,lpm_resource_ctrl,lpm_rc,lpm_trace}.o`,
  `mtk_lpm_fs/{mtk_cpuidle_sysfs,mtk_lp_sysfs,mtk_suspend_sysfs,mtk_spm_sysfs,mtk_lpm_sysfs,mtk_lp_sysfs_procfs}.o`
  (`modules/` — другие модули, не входит). Include: `-I$(src)`, `inc`, `platform`,
  `inc/lpm_trace_event` (`TRACE_INCLUDE_PATH "."` + `lpm_trace_event.h`), `lpm_trace_event`,
  `mtk_lpm_fs`, `modules`, `modules/include`. `CONFIG_MTK_GIC_V3_EXT` в `mgk_defs.mk` и
  tanzanite defconfig не задан (как в стоке: импорты `irq_to_desc`/`irq_set_irq_type`);
  48 экспортов (`lpm_*`, `mtk_*sysfs_*`, tracepoints), 77 импортов.
- **`mtk_lpm_dbg_common_v1_legacy`.** 18 объектов по glob `modules/debug/BUILD.bazel`:
  `cpc_v3/{mtk_cpuidle_cpc,mtk_dbg_cpuidle_cpc}.o`, 13 `v1/*.o` (`lpm_dbg_cpuidle_*`,
  `lpm_dbg_fs_common`, `lpm_dbg_logger`, `lpm_dbg_pm`, `lpm_dbg_rc_fs`, `lpm_dbg_timer`,
  `lpm_dbg_trace`, `lpm_pwr_gs`, `mtk_cpupm_dbg`), `v1/gs/{lpm_pwr_gs_common,lpm_pwr_gs_dump_clk,
  lpm_pwr_gs_dump_pmic}.o` (подкаталог `v1/cpc/` в glob BUILD не входит). Include: `-I$(src)`,
  `inc`, `inc/lpm_trace_event`, `platform`, `mtk_lpm_fs`, `modules/include` (`lpm_dbg_common_v1.h`,
  `gs/*`, `lpm_dbg_cpc_v3.h`, `mtk_cpupm_dbg.h`), `modules/debug`, `modules/debug/v1`,
  `modules/debug/cpc_v3`, `-I$(DMP)/drivers/misc/mediatek/include`.
  **Грабля `-DCONFIG_MTK_LPM_GS_DUMP_SUPPORT=1`** (только этому модулю): в
  `v1/lpm_dbg_fs_common.c:50-58` (`spm_power_gs_dump`) единственный вызов `lpm_callee_get(...)`;
  в стоке 305 флаг включён (импорт `lpm_callee_get_impl` есть, `mt_power_gs_dump_suspend` нет),
  а в tanzanite defconfig `=n` и в `mgk_defs.mk` его нет — без флага RISK
  (имп. 102/103, missing `lpm_callee_get_impl`). `CONFIG_MTK_POWER_GS_LEGACY` и
  `CONFIG_MTK_PMIC_NEW_ARCH` не заданы (как в стоке), `CONFIG_MTK_LPM_MT6983=1` уже есть.
- **`mtk_lpm_dbg_mt6789_legacy`.** 9 объектов по glob `k6789/BUILD.bazel`: `dbg_fs.o dbg_init.o
  dbg_power_gs.o dbg_spm_fs.o lpm_logger.o lpm_trace_event.o mtk_cg_array.o mtk_dcm_array.o
  mtk_power_gs_6366_array.o`. Include: базовые (`inc`, `inc/lpm_trace_event` для
  `<lpm_trace_event/lpm_trace_event.h>`/`TRACE_INCLUDE_PATH "."`, `platform`, `mtk_lpm_fs`,
  `modules/include`, `modules/debug`, `modules/debug/v1`) + `modules/debug/k6789`,
  `modules/debug/k6789/inc` (`<cond.h>`, `<lpm_pcm_def.h>`, `<lpm_spm_comm.h>`, `<pwr_ctrl.h>`,
  `<spm_reg.h>`, `mtk_power_gs_array.h`), `-I$(DMP)/drivers/misc/mediatek/include`
  (`<mt-plat/mtk_ccci_common.h>`). **`-DMTK_LPM_MODE_MODULE`** (local_defines BUILD.bazel
  k6789: `dbg_init.c` под ним вызывает init-цепочку внутри `module_init(dbg_init)`).
  `depends: mtk-lpm-dbg-common-v1-legacy,mtk-lpm-legacy`.
- `emerald510` для `mtk_irtx_pwm`/`mtk_low_battery_throttling` (в status.tsv
  `tanzanite+emerald510`) не содержит их файлов → оба из tanzanite. `common.mk` — копия
  b06_misc с `include $(B07)/mgk_defs.mk`; `mgk_defs.mk` — из b06_misc (конфиг 2.27).
  `src/` — снимок `drivers/misc/mediatek/{cm_mgr_legacy_v1,flashlight,power_throttling,dvfsrc,
  irtx,lpm_legacy,performance/perf_ioctl}` (общие каталоги донора скопированы целиком).

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b07_misc/build.sh
```

Юнит `emerald-kernel-mod`, clang r547379, `out/.config` 2.27 (6.12.30), `stock.symvers.all`.
Стенд — `/mnt/ssd/kernel-src/b07-misc-build/` (`mods/`, `stripped/`, `verify/*.json`), выходы —
`b07-misc-build/stripped/*.ko`, лог — `b07-misc-build/build-YYYYMMDD.log` (последний:
`build-20261226.log`, `BUILD_OK`, `ИТОГ: 12/12 OK`, все 12 модулей подпачек 1–3; выборочно —
`build.sh mtk_composite mtk_lpm_dbg_common_v1_legacy`). `build.sh` после сборки:
`patch_exports_to_stock.py`, `patch_depends_to_stock.py`, `llvm-strip --strip-debug` →
`stripped/`, затем `verify_mod.py --json` по каждому `.ko`, таблица «модуль: OK/RISK/FAIL
(имп. / kCFI / эксп. / depends)» и строка `ИТОГ: N/N OK`.

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b07-misc-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

`vermagic` у всех собранных — локальный `6.12.30-4k-g6e872b4863d6` (как у всех волн).

## Проверка на телефоне (26.12, ~11:04, слот `_a`, 2.27, userdebug)

Прошито 26.12: `vendor_boot_a` = `e801cdcf218e37a51b94b1daeaf2f3525909c0460f9020cc46df648c169c7b58`
(67 108 864 Б) из bootloader; `vendor_dlkm_a` = `b60c6c0ef27cb597067f5954efcd3c7d0d582d035eaa7d11fead3a36a0eeceb9`
(47 050 752 Б) из fastbootd с `resize-logical-partition vendor_dlkm_a 47050752` (раздел вырос
46 329 856 → 47 050 752; образы и скрипты — `/mnt/ssd/kernel-src/b07-misc-image/`).
Бэкап/откат B06 — `/mnt/hdd/emerald-backups/kit-20261226-b07/` (`vendor_boot_a-b06-base.img`
`85ff5690…`, `vendor_dlkm_a-b06-base.img` `8141c9bd…`, `SHASUMS.txt`, `README.txt`; откат —
`vendor_boot_a` из bootloader, `vendor_dlkm_a` из fastbootd с resize обратно 46329856).

- `boot_completed=1`, `Enforcing`, `userdebug`, `adb root`; **12/12 `Live`** (mtk_dvfsrc_helper в
  ramdisk; 11 в dlkm); 24 модуля B05/B06 тоже Live (36/36).
- initcall `returned 0` у 11 модулей (`mtk_dvfsrc_helper`, `mtk_cm_mgr_mt6789`, `mtk_composite`,
  `mtk_cpu_power_throttling`, `mtk_dynamic_loading_throttling`, `mtk_low_battery_throttling`,
  `mtk_ioctl_powerhal`, `mtk_ioctl_touch_boost`, `mtk_irtx_pwm`, `mtk_lpm_legacy`,
  `mtk_lpm_dbg_mt6789_legacy` через `dbg_init`); `mtk_lpm_dbg_common_v1_legacy` — библиотечный
  без своего `module_init` (`lpm_dbg_init` идёт из `dbg_init` mt6789), как в стоке B06.
- sha256 11 `.ko` в `/vendor_dlkm/lib/modules` совпали со сборкой (`sha256sum -c` OK);
  ramdisk-модуль Live, `vendor_boot_a` на устройстве = sha образа.
- Узлы: `/proc/{mtk_lpm,perfmgr_powerhal,perfmgr_touch_boost,touch_boost}`,
  `/sys/kernel/{cm_mgr,helio-dvfsrc}`, `/sys/class/pwm/pwmchip0`,
  `/sys/class/video4linux/{video0,video1,video2}` (`mtk_composite_probe Probe done`),
  `/dev/stpwmt`; probe `mtk_cpu_power_throttling` OK (freq_limit 900000/2147483647).
- dmesg: без kCFI/Oops/BUG/hung task (5 WARNING/5 Call trace/4 taint — как на B06); FATAL 0,
  ANR 0; AVC 97 (B06 94, те же классы); dropbox новых после 10:30:45 нет; thermal 0, батарея
  100 %. Регрессов нет. Логи —
  `~/projects/emerald-build/logs/phone/2026-12-26-1104-b07-misc-test/` (`summary.txt` и полные
  `dmesg.txt`, `logcat.txt`, `module-sha-dlkm.txt`, `partitions.txt`, `nodes.txt`).
- `status.tsv`: все 12 → `tested`; отчёт —
  `~/projects/emerald-buildnotes/reports/task-B07-mtk-misc-wave.md`.

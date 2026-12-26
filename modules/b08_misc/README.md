# b08_misc — волна B08 (mtk-misc): подпачка 1 из 12 (5 модулей) — собраны, сверены, в дереве; НЕ прошиты (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12 (`MTK_kernel_device_modules`).
**Подпачка 1 (5 из 12):** **vendor_dlkm** — `mtk_lpm_plat_v1_legacy`
(`mtk-lpm-plat-v1-legacy.ko`, dep `mtk-lpm-legacy`), `mtk_md_power_throttling` (dep
`mtk_low_battery_throttling,mtk_battery_oc_throttling,mtk_bp_thl,pmic_lbat_service,ccci_md_all`),
`mtk_mdpm`; **vendor_ramdisk** — `mtk_mm_monitor_controller`
(`mtk-mm-monitor-controller.ko`, dep `mm-monitor-platform-mt6993,mtk-smi`),
`mtk_mmdebug_vcp_stub` (`mtk-mmdebug-vcp-stub.ko`).
Остальные 7 модулей B08 (подпачки 2–3): `mtk_mmdvfs_debug`, `mtk_mmdvfs_ftrace`,
`mtk_pbm`, `mtk_perf_common`, `mtk_printk_ctrl`, `mtk_pwm`, `mtk_qos`.
Стоковые `.ko` для сверки — `stock-vramdisk` и `stock-dlkm/lib/modules`. Каталог назван
`b08_misc`, а стенд — `/mnt/ssd/kernel-src/b08-misc-build/`: `modules/b08/`, `b08-build/`,
`b08-image/` заняты волной B08 USB/UFS (25.12).

**Подпачка 1: 5/5 модулей собраны (`BUILD_OK`, `ИТОГ: 5/5 OK`), сверены (`verify_mod.py`
5/5 OK) и лежат в дереве** (`vendor_dlkm/`, `vendor_ramdisk/`); **на телефон НЕ
прошивались** — тестовый образ (`vendor_boot` + `vendor_dlkm`), бэкап, ревью `install`,
прошивка и телефонная проверка — после сборки всех 12 модулей B08.

## Состав (подпачка 1)

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `mtk_lpm_plat_v1_legacy` (modinfo `mtk_lpm_plat_v1_legacy`) | vendor_dlkm | tanzanite `.../lpm_legacy/modules/platform/v1/` (3 `.c`: `lpm_plat.c`, `lpm_plat_apmcu.c`, `suspend_v1/lpm_plat_suspend.c`) | 38296 / `8b86c6f3a5bb7250935c80d927e07d83753354d6040967587d2e721da84d2834` | OK: 44/44, 31/31 (0), 0/0, `mtk-lpm-legacy` |
| `mtk_md_power_throttling` | vendor_dlkm | tanzanite `.../power_throttling/mtk_md_power_throttling.c` (+ `.h`) | 30512 / `cf35e2bdafff5c1bb04b45fb8e6ef6b42d9bede43b17d6190e031961575d1354` | OK: 26/26, 12/12 (0), 0/0, `mtk_low_battery_throttling,mtk_battery_oc_throttling,mtk_bp_thl,pmic_lbat_service,ccci_md_all` |
| `mtk_mdpm` | vendor_dlkm | tanzanite `.../mdpm/` (`mtk_mdpm.c` + `.h`, platform table) | 149808 / `e13c939cfce94929000a5fa3ef801cf66ee4fb3d42d76c0b9cd0d04d365161d2` | OK: 24/24, 17/17 (0), 2/2, — |
| `mtk_mm_monitor_controller` (modinfo `mtk_mm_monitor_controller`) | vendor_ramdisk | tanzanite `.../mm_monitor/mtk-mm-monitor-controller.c` (+ `.h`, `mmmc_events.h`) | 147480 / `55e84e06c6cc5aa501c51ec2ba07be53e5f6bed93f185920e997cb5bea08f7d6` | OK: 70/70, 88/88 (0), 23/23, `mm-monitor-platform-mt6993,mtk-smi` |
| `mtk_mmdebug_vcp_stub` (modinfo `mtk_mmdebug_vcp_stub`) | vendor_ramdisk | tanzanite `.../mmdebug/mtk-mmdebug-vcp-stub.c` (+ `.h`) | 12168 / `f7ccbafb04029442eb2468de30f41b4d40ac3b50cf9e3174c6b16d13ee13cd83` | OK: 1/1, 2/2 (0), 3/3, — |

**5/5 OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(`patch_exports_to_stock.py`: 0 CRC пропатчено у всех 5), `depends` и modinfo совпадают
со стоком.

## Отличия конфигурации и грабли

- **`mtk_lpm_plat_v1_legacy`.** 3 объекта (`modules/platform/v1/lpm_plat.o`,
  `lpm_plat_apmcu.o`, `suspend_v1/lpm_plat_suspend.o`); **`-DMTK_LPM_MODE_MODULE`**
  (local_defines BUILD.bazel v1: без него `lpm_early_initcall`/`lpm_late_initcall` не
  вызываются из `module_init(lpm_plat_init)`). Include: `-I$(src)`, `inc`,
  `inc/lpm_trace_event`, `platform`, `mtk_lpm_fs`, `modules/include`,
  `modules/platform/v1{,/suspend_v1}`, `misc/mediatek/include`, `mcupm/include`.
- **`mtk_md_power_throttling`.** 1 объект; `CONFIG_MTK_MD_POWER_THROTTLING=1` и
  LOW_BATTERY/OC/PERCENT — уже в `mgk_defs.mk` (emerald-сборка стока =m, здесь 1 —
  импорты/CRC совпали, 26/26); `emerald510` файла не содержит (tanzanite). Include:
  power_throttling, gpufreq, sched/core_ctl, `include/mt-plat`.
- **`mtk_mdpm`.** 1 объект; `CONFIG_MTK_MDPM=1`, `CONFIG_MTK_ECCCI_DRIVER=1` —
  в `mgk_defs.mk`; include: `include/mt-plat`, `pbm` (`mtk_pbm.h`). 2 экспорта.
- **`mtk_mm_monitor_controller`: `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3`.** В стоковом `.ko`
  нет импорта `of_find_compatible_node` и строк `arm,smmu-v3`/`mtk,smmu-shared`
  (`mtk_smmu_get_shared_device()` возвращает `dev`); в исходнике этот вызов даёт inline
  `smmu_v3_enabled()` из `mtk-smmu-v3.h` под `IS_ENABLED(CONFIG_DEVICE_MODULES_ARM_SMMU_V3)`,
  а `mgk_defs.mk` волны задаёт макрос =1 → был 1 лишний импорт. `-U` в `mk` убирает ветку.
- **`mtk_mm_monitor_controller`: symvers-копия для `depends`.** Контроллер вызывает 8
  общих символов (`get_mmmc_subsys_max`, `get_freq_from_mux_id`, `get_mminfra_pd`,
  `is_valid_offset_value`, `enable_mminfra_funnel`, `mminfra_fake_engine_bus_settings`,
  `emi_moniter_settings`, `get_power_domains`), которые экспортируют все
  `mm-monitor-platform-*.c` с одинаковыми именами/CRC; CONFIG выбора платформы в
  исходниках нет — `depends` берётся modpost из `Module.symvers`. В
  `stock.symvers.all` они приписаны `mm-monitor-platform-mt6789` (реальный платформенный
  модуль в стоковом vendor_boot 305), а в стоковом контроллере
  `depends=mm-monitor-platform-mt6993,mtk-smi` (артефакт вендорской сборки). `build.sh`
  для этого модуля готовит `$B/mtk-mm-monitor-controller.symvers` (8 строк
  `mm-monitor-platform-mt6789` → `mm-monitor-platform-mt6993`) и собирает только его с
  этой копией; остальные 4 модуля — с обычным `stock.symvers.all`. Подготовка подпачки —
  `/mnt/ssd/kernel-src/b08-misc-build/prep-sub1.md`.
- **`mtk_mmdebug_vcp_stub`.** 1 объект; `CONFIG_MTK_MMDEBUG=1`; include `-I$(src)`,
  `misc/mediatek/include`. 3 экспорта.

## Сборка и проверка

Стенд `/mnt/ssd/kernel-src/b08-misc-build/` (`mods/`, `stripped/`, `verify/*.json`), лог
`build-20261226.log` (`BUILD_OK`, `ИТОГ: 5/5 OK`), запуск — `build.sh` в защищённом юните
(`systemd-run --user --unit=emerald-kernel-mod ... -p OOMScoreAdjust=800 -p MemoryHigh=11G
-p OOMPolicy=continue -p Nice=10 bash .../b08_misc/build.sh`). `verify_mod.py` 5/5 OK;
`strip` в `stripped/`, `patch_exports_to_stock.py` (0 CRC) и `patch_depends_to_stock.py`
(порядок depends у всех 5 совпал со стоком без правки). Статус: собрано, сверено, в
дереве; НЕ прошито; в `status.tsv` — `verified` (правит оркестратор).

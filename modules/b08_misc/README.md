# b08_misc — волна B08 (mtk-misc): все 12 модулей из исходников — прошиты и проверены на телефоне (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12 (`MTK_kernel_device_modules`).
**Подпачка 1 (5 из 12):** **vendor_dlkm** — `mtk_lpm_plat_v1_legacy`
(`mtk-lpm-plat-v1-legacy.ko`, dep `mtk-lpm-legacy`), `mtk_md_power_throttling` (dep
`mtk_low_battery_throttling,mtk_battery_oc_throttling,mtk_bp_thl,pmic_lbat_service,ccci_md_all`),
`mtk_mdpm`; **vendor_ramdisk** — `mtk_mm_monitor_controller`
(`mtk-mm-monitor-controller.ko`, dep `mm-monitor-platform-mt6993,mtk-smi`),
`mtk_mmdebug_vcp_stub` (`mtk-mmdebug-vcp-stub.ko`).
**Подпачка 2 (5 из 12):** **vendor_ramdisk** — `mtk_mmdvfs_debug` (`mtk-mmdvfs-debug.ko`),
`mtk_mmdvfs_ftrace` (`mtk-mmdvfs-ftrace.ko`), `mtk_printk_ctrl`; **vendor_dlkm** —
`mtk_pwm` (`mtk-pwm.ko`), `mtk_qos` (dep `sspm_v3,mtk_dramc,emi,tinysys-scmi`).
**Подпачка 3 (2 из 12), vendor_dlkm:** `mtk_pbm` (dep
`mtk_dynamic_loading_throttling,mtk_mdpm`) и `mtk_perf_common` (dep
`mtk_qos,mtk-dvfsrc-helper,thermal_interface,cpufreq_sugov_ext,blocktag,mtk_gpu_hal`).
Стоковые `.ko` для сверки — `stock-vramdisk` и `stock-dlkm/lib/modules`. Каталог назван
`b08_misc`, а стенд — `/mnt/ssd/kernel-src/b08-misc-build/`: `modules/b08/`, `b08-build/`,
`b08-image/` заняты волной B08 USB/UFS (25.12).

**Все 12 модулей собраны (`BUILD_OK`, `ИТОГ: 12/12 OK`), сверены (`verify_mod.py` 12/12 OK),
лежат в дереве** (`vendor_dlkm/`, `vendor_ramdisk/`) и **прошиты/проверены на телефоне**
26.12 (12/12 `Live`, Enforcing, слот `_a`); коммиты `a30b558` (подпачка 1), `e754eaf`
(подпачка 2), `78bdde0` (подпачка 3), все `port: adapt mtk-misc modules (batch B08)`.
В `status.tsv` все 12 → `tested`.

## Состав (все 12 модулей)

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `mtk_lpm_plat_v1_legacy` (modinfo `mtk_lpm_plat_v1_legacy`) | vendor_dlkm | tanzanite `.../lpm_legacy/modules/platform/v1/` (3 `.c`: `lpm_plat.c`, `lpm_plat_apmcu.c`, `suspend_v1/lpm_plat_suspend.c`) | 38296 / `8b86c6f3a5bb7250935c80d927e07d83753354d6040967587d2e721da84d2834` | OK: 44/44, 31/31 (0), 0/0, `mtk-lpm-legacy` |
| `mtk_md_power_throttling` | vendor_dlkm | tanzanite `.../power_throttling/mtk_md_power_throttling.c` (+ `.h`) | 30512 / `cf35e2bdafff5c1bb04b45fb8e6ef6b42d9bede43b17d6190e031961575d1354` | OK: 26/26, 12/12 (0), 0/0, `mtk_low_battery_throttling,mtk_battery_oc_throttling,mtk_bp_thl,pmic_lbat_service,ccci_md_all` |
| `mtk_mdpm` | vendor_dlkm | tanzanite `.../mdpm/` (`mtk_mdpm.c` + `.h`, platform table) | 149808 / `e13c939cfce94929000a5fa3ef801cf66ee4fb3d42d76c0b9cd0d04d365161d2` | OK: 24/24, 17/17 (0), 2/2, — |
| `mtk_mm_monitor_controller` (modinfo `mtk_mm_monitor_controller`) | vendor_ramdisk | tanzanite `.../mm_monitor/mtk-mm-monitor-controller.c` (+ `.h`, `mmmc_events.h`) | 147480 / `55e84e06c6cc5aa501c51ec2ba07be53e5f6bed93f185920e997cb5bea08f7d6` | OK: 70/70, 88/88 (0), 23/23, `mm-monitor-platform-mt6993,mtk-smi` |
| `mtk_mmdebug_vcp_stub` (modinfo `mtk_mmdebug_vcp_stub`) | vendor_ramdisk | tanzanite `.../mmdebug/mtk-mmdebug-vcp-stub.c` (+ `.h`) | 12168 / `f7ccbafb04029442eb2468de30f41b4d40ac3b50cf9e3174c6b16d13ee13cd83` | OK: 1/1, 2/2 (0), 3/3, — |
| `mtk_mmdvfs_debug` (modinfo `mtk_mmdvfs_debug`) | vendor_ramdisk | tanzanite `.../mmdvfs/mtk-mmdvfs-debug.c` (+ `mtk-mmdvfs-debug.h`) | 19760 / `cace92a242eaee7ff378afba26d76b2e9bb482c67e84efa6bb35a903dfadce87` | OK: 2/2, 11/11 (0), 8/8, — |
| `mtk_mmdvfs_ftrace` (modinfo `mtk_mmdvfs_ftrace`) | vendor_ramdisk | tanzanite `.../mmdvfs/mtk-mmdvfs-ftrace.c` (+ `mtk-mmdvfs-ftrace.h`, `mmdvfs_events.h`) | 35168 / `7591c4dda40cfa3299764c8dba9037d8ddca8afca69a151ac67ece2f56a6176b` | OK: 15/15, 35/35 (0), 6/6, — |
| `mtk_printk_ctrl` | vendor_ramdisk | tanzanite `.../mtprintk/mtk_printk_ctrl.c` | 24280 / `cc579f9c66be485af890b0670867c4e33b76b2a3eb44f05c060fa62305eec147` | OK: 21/21, 14/14 (0), 10/10, — |
| `mtk_pwm` (modinfo `mtk_pwm`) | vendor_dlkm | tanzanite `.../pwm/` (`mtk_pwm.c` + `pwm_v2/mtk_pwm_hal.c`, `pwm_v2/include/mach/mtk_pwm_prv.h`) | 73224 / `628e11d8da4e5add0621b890312a0d14c797beabcdda3ebefe33f702d5a30c4b` | OK: 27/27, 87/87 (0), 5/5, — |
| `mtk_qos` (modinfo `mtk_qos`) | vendor_dlkm | tanzanite `.../qos/` (6 `.c`: `mtk_qos_common.c`, `mtk_qos_bound.c`, `mtk_qos_sysfs.c`, `mtk_qos_share.c`, `qos-v6893.c`, `mtk_qos_scmi.c`) | 62904 / `ff7d187a52da7eccff0378b7a88443160f9e5a0e1bf71d9a5a05bff44b093613` | OK: 37/37, 64/64 (0), 33/33, `sspm_v3,mtk_dramc,emi,tinysys-scmi` |
| `mtk_pbm` | vendor_dlkm | tanzanite `.../pbm/mtk_pbm.c` (+ `mtk_pbm.h`, `mtk_pbm_common.h`, `mtk_pbm_gpu_cb.h`) | 53024 / `bd9339c37b195172c55bb864b169906c3d967943148538f77d37b5c45257d20b` | OK: 54/54, 31/31 (0), 6/6, `mtk_dynamic_loading_throttling,mtk_mdpm` |
| `mtk_perf_common` | vendor_dlkm | tanzanite `.../perf_common/` (4 `.c`: `perf_common.c`, `perf_tracker.c`, `perf_freq_tracker.c`, `perf_xmu.c`) | 122400 / `3d3baef412fc0e957948797ef94ee2a45c53be7ccb51b87cd4aee9910480f1ab` | OK: 91/91, 94/94 (0), 4/4, `mtk_qos,mtk-dvfsrc-helper,thermal_interface,cpufreq_sugov_ext,blocktag,mtk_gpu_hal` |

**12/12 OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(`patch_exports_to_stock.py`: `mtk_mmdvfs_debug` 2 — `mmdvfs_debug_ops_set`,
`mmdvfs_debug_status_dump`; `mtk_qos` 2 — `qos_ipi_init`, `qos_ipi_recv_init`; у остальных
0 CRC), `depends` и modinfo совпадают со стоком (`patch_depends_to_stock.py`: порядок у всех
12 совпал без правки).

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
  этой копией; остальные модули — с обычным `stock.symvers.all`. Подготовка подпачки —
  `/mnt/ssd/kernel-src/b08-misc-build/prep-sub1.md`.
- **`mtk_mmdebug_vcp_stub`.** 1 объект; `CONFIG_MTK_MMDEBUG=1`; include `-I$(src)`,
  `misc/mediatek/include`. 3 экспорта.
- **`mtk_mmdvfs_debug`.** 1 объект (`mtk-mmdvfs-debug.c`), include `-I$(src)`,
  `misc/mediatek/include`; 8 экспортов (2 CRC пропатчено `patch_exports_to_stock.py`).
- **`mtk_mmdvfs_ftrace`.** 1 объект (`mtk-mmdvfs-ftrace.c`, `mmdvfs_events.h`), include
  `-I$(src)`; 14 tracepoint-импортов (`bpf_trace_run2`, `perf_trace_*`, `trace_event_*`).
- **`mtk_printk_ctrl`.** 1 объект (`mtk_printk_ctrl.c`); include `-I$(src)`,
  `misc/mediatek/include/mt-plat` (`aee.h`), `$(srctree)/kernel` (`printk_ringbuffer.h`);
  `CONFIG_MTK_PRINTK=1`, `CONFIG_MTK_PRINTK_UART_CONSOLE=1` уже в `mgk_defs.mk` (как в
  стоке: `console_list*` в импортах); `LOG_TOO_MUCH_WARNING`/`MTK_PRINTK_DEBUG` не заданы
  (как в стоке — нет `kthread`/kmsg/`aee_kernel_warning_api`).
- **`mtk_pwm`.** 2 объекта: `mtk_pwm.o`, `pwm_v2/mtk_pwm_hal.o` (по `BUILD.bazel`, не по
  закомментированному `Makefile`); KO с дефисом `mtk-pwm.ko` (`obj-m := mtk-pwm.o`,
  `mtk-pwm-y` — как `mtk-dvfsrc-helper`); **`-DMTK_PWM_TEST_ENABLED=0`** (local_defines
  BUILD); include `-I$(src)`, `misc/mediatek/include`, `pwm/pwm_v2/include`
  (`<mach/mtk_pwm_prv.h>`); `CONFIG_MTK_PWM=1` уже был.
- **`mtk_qos`.** 6 объектов: `mtk_qos_common.o`, `mtk_qos_bound.o`, `mtk_qos_sysfs.o`,
  `mtk_qos_share.o`, `qos-v6893.o`, `mtk_qos_scmi.o` (по `BUILD.bazel`, не по `Makefile`
  с `qos-v6873`/legacy); **`-DMTK_SCMI`** (local_defines BUILD); include `-I$(src)`,
  `sspm/v3`, `tinysys_scmi`, `misc/mediatek/include`, `include/soc/mediatek`; в
  `mgk_defs.mk` `CONFIG_MTK_TINYSYS_SSPM_SUPPORT=1`, `TINYSYS_SSPM_V3=1`, `MTK_DRAMC=1`,
  `MTK_EMI=1`, `MTK_TINYSYS_SCMI=1`; 33 экспорта (2 CRC пропатчено —
  `qos_ipi_init`/`qos_ipi_recv_init`), depends `sspm_v3,mtk_dramc,emi,tinysys-scmi`.
- **`mtk_pbm`.** 1 объект (`mtk_pbm.c`, вместе с `mtk_pbm_common.h`/`mtk_pbm_gpu_cb.h`);
  include `-I$(src)`, `power_throttling` (`mtk_dynamic_loading_throttling.h`), `mdpm`
  (`mtk_mdpm.h`), `drivers/gpu/mediatek/gpufreq` (`mtk_gpufreq.h`), `gpueb`; конфиги
  `CONFIG_MTK_PBM=1`, `MTK_MDPM=1`, `MTK_DYNAMIC_LOADING_POWER_THROTTLING=1`,
  `MTK_GPUFREQ_V2=1` уже были; 6 экспортов, depends `mtk_dynamic_loading_throttling,mtk_mdpm`.
- **`mtk_perf_common`: `-UCONFIG_MTK_GEARLESS_SUPPORT`.** 4 объекта (`perf_common.o`,
  `perf_tracker.o`, `perf_freq_tracker.o`, `perf_xmu.o` — glob `**/*.c` BUILD); include
  `-I$(src)`, `qos`, `sched`, `drivers/thermal/mediatek`, `cpufreq_v2/inc`,
  `include/mt-plat`, `drivers/ufs`. Сток 305 собран без `CONFIG_MTK_GEARLESS_SUPPORT`
  (в его импортах нет `is_wl_support`/`get_dsu_freq_state`; `is_wl_support` вообще не
  экспортируется стоком → modpost undefined), при этом `CONFIG_MTK_CPUFREQ_SUGOV_EXT=1`
  в стоке включён (есть `is_gearless_support`). В `mgk_defs.mk` GEARLESS=1 → `-U` в `mk`
  `mtk_perf_common.mk` (ветка `perf_tracker.c:320` под `SUGOV_EXT && GEARLESS`). Остальные
  конфиги уже были (`PERF_COMMON/TRACKER`, `DRAMC`, `QOS_FRAMEWORK`, `DVFSRC`,
  `CPUFREQ_SUGOV_EXT`, `THERMAL_INTERFACE`, `CHARGER`, `BLOCK_IO_TRACER`,
  `GPU_SWPM_SUPPORT`); `CONFIG_MEDIATEK_CPU_DVFS` не задан — как в стоке (нет
  `mt_cpufreq_get_cur_freq`); 4 экспорта, depends
  `mtk_qos,mtk-dvfsrc-helper,thermal_interface,cpufreq_sugov_ext,blocktag,mtk_gpu_hal`.
- `common.mk` — из b07_misc (`include $(B08)/mgk_defs.mk`) + include-пути B08 (mmdebug,
  mdpm, pbm, sched/core_ctl, gpufreq); `mgk_defs.mk` — копия b07_misc (конфиг 2.27);
  `patch_depends_to_stock.py` — копия из b07_misc.

## Сборка и проверка

Стенд `/mnt/ssd/kernel-src/b08-misc-build/` (`mods/`, `stripped/`, `verify/*.json`), лог
`build-20261226.log` (`BUILD_OK`, `ИТОГ: 12/12 OK`), запуск — `build.sh` в защищённом
юните (`systemd-run --user --unit=emerald-kernel-mod ... -p OOMScoreAdjust=800
-p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 bash .../b08_misc/build.sh`).
`verify_mod.py` 12/12 OK; `strip` в `stripped/`, `patch_exports_to_stock.py` (2 CRC у
`mtk_mmdvfs_debug`, 2 у `mtk_qos`), `patch_depends_to_stock.py` (порядок зависит совпал у
всех 12). Первая сборка 11/12: `mtk_perf_common` падал на modpost `is_wl_support
undefined` — исправлено `-UCONFIG_MTK_GEARLESS_SUPPORT` (подготовка подпачки —
`/mnt/ssd/kernel-src/b08-misc-build/prep-sub3.md`).

## Проверка на телефоне (26.12, ~11:37, слот `_a`, 2.27, userdebug)

Прошито 26.12: `vendor_boot_a` = `53d21467f6fb9cc9261683e46c926d0afa7c21f57d51bafb9d8635aa218c265c`
(67 108 864 Б) из bootloader; `vendor_dlkm_a` = `0df80d449aa1ba0037c7cc1e081132d690d460421a055320f25c79c1df2540fc`
(47 595 520 Б) из fastbootd с `resize-logical-partition vendor_dlkm_a 47595520` (раздел вырос
47 050 752 → 47 595 520; образы и скрипты — `/mnt/ssd/kernel-src/b08-misc-image/`).
Бэкап/откат B07 — `/mnt/hdd/emerald-backups/kit-20261226-b08/` (`vendor_boot_a-b07-base.img`
`e801cdcf…`, `vendor_dlkm_a-b07-base.img` `b60c6c0e…`, `SHASUMS.txt`, `README.txt`; откат —
`vendor_boot_a` из bootloader, `vendor_dlkm_a` из fastbootd с resize обратно 47050752).

- `boot_completed=1`, `Enforcing`, `userdebug`, `adb root`; **12/12 `Live`**; 36 модулей
  B05/B06/B07 тоже Live (48/48, без MISSING).
- initcall `returned 0` у 9 модулей (`mtk_printk_ctrl`, `mtk_mm_monitor_controller`, `mtk_qos`
  (probe done enable=1), `mtk_mdpm`, `mtk_pbm`, `mtk_md_power_throttling`, `mtk_pwm`,
  `mtk_lpm_plat_v1_legacy`, `mtk_perf_common`); без своего `module_init` 3 библиотечных
  (`mtk_mmdebug_vcp_stub`, `mtk_mmdvfs_debug` — holders `mtk_dvfsrc_helper`,
  `mediatek_drm_v1`, `mmqos_common`, `mtk_mmdvfs_ftrace`) — Live, как в стоке.
- sha256 7 `.ko` в `/vendor_dlkm/lib/modules` совпали со сборкой (`sha256sum -c` OK);
  5 ramdisk-модулей Live (файлы на устройстве не смонтированы; `vendor_boot_a` = sha
  образа B08, cpio проверен до прошивки).
- Узлы: `/proc/{mtprintk,pbm,mmqos,mtk_freq_qos,mtk_lpm,perfmgr,perfmgr_powerhal,
  perfmgr_touch_boost,touch_boost,mmprofile}`; `/sys/class/pwm/pwmchip0`;
  `/sys/class/video4linux/{video0,video1,video2}`; `/sys/module` все 12; params
  (`mtk_mmdvfs_debug`: `ap_set_rate force_step ftrace vote_step`; `mtk_mm_monitor_controller`:
  `mmmc_log`, `mtk_mmmc_dump`, …; `mtk_printk_ctrl`: `disable_uart`; `mtk_perf_common`:
  `enable_timer`).
- dmesg: без kCFI/Oops/BUG/hung task (5 WARNING/5 Call trace/4 taint — как на B06/B07);
  `md get_temp_thresholds failed` и `mtk_mmdvfs_debug_release_step0: without fp` — те же,
  что в B06/B07; FATAL 0, ANR 0; AVC 90 (B07 97, те же классы), dmesg avc 35; dropbox новых
  после 11:16:28 нет; thermal 0, батарея 100 % (30,2 °C). Регрессов нет, откат не нужен.
  Логи — `~/projects/emerald-build/logs/phone/2026-12-26-1137-b08-misc-test/`
  (`summary.txt` и полные `dmesg.txt`, `logcat.txt`, `module-sha-dlkm.txt`,
  `partitions.txt`, `nodes.txt`).
- `status.tsv`: все 12 → `tested`; отчёт —
  `~/projects/emerald-buildnotes/reports/task-B08-mtk-misc-wave.md`.

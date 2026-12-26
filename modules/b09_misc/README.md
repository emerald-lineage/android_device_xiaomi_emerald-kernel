# b09_misc — волна B09 (mtk-misc): все 12 модулей из исходников — прошиты и проверены на телефоне (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12 (`MTK_kernel_device_modules`).
**Подпачка 1 (5 из 12):** **vendor_ramdisk** — `mtk_slbc` (`mtk_slbc.ko`), `mtk_smi_dbg`
(`mtk-smi-dbg.ko`, dep `mtk-smi,emi,clk-common`); **vendor_dlkm** — `mtk_ssc`
(`mtk-ssc.ko`, dep `tinysys-scmi,aee_aed`), `mtk_ssc_dbg_v2` (`mtk-ssc-dbg-v2.ko`, dep
`mtk-ssc`), `mtk_swpm_legacy` (`mtk-swpm-legacy.ko`, dep `sspm_v3`).
**Подпачка 2 (5 из 12):** **vendor_ramdisk** — `mtk_swpm_perf_arm_pmu_legacy`
(`mtk-swpm-perf-arm-pmu-legacy.ko`), `perf_helper`; **vendor_dlkm** —
`mtk_swpm_dbg_common_v1_legacy` (`mtk-swpm-dbg-common-v1-legacy.ko`, dep
`mtk-swpm-legacy,ged,mtk_gpu_hal,mtk-swpm-perf-arm-pmu-legacy`), `mtk_vow` (`mtk-vow.ko`,
dep `scp,mtk_tinysys_ipi`), `nfc_i2c`, `perf_helper` (в обоих разделах, как в стоке 305).
**Подпачка 3 (2 из 12):** **vendor_ramdisk** — `pidmap`; **vendor_dlkm** — `rps_perf`.
Стоковые `.ko` для сверки — `stock-vramdisk` и `stock-dlkm/lib/modules`. Каталог `b09_misc`,
стенд `/mnt/ssd/kernel-src/b09-misc-build/`: `modules/b09/`, `b09-build/`, `b09-image/` заняты
волной B09 IOMMU/TCPC/USB (25.12).

**Все 12 модулей собраны (`BUILD_OK`, `ИТОГ: 12/12 OK`), сверены (`verify_mod.py` 12/12 OK),
лежат в дереве** (`vendor_dlkm/`, `vendor_ramdisk/`) и **прошиты/проверены на телефоне**
26.12 (12/12 `Live`, Enforcing, слот `_a`); коммиты `ce9555a` (подпачка 1), `0b78143`
(подпачка 2), `757defe` (подпачка 3), все `port: adapt mtk-misc modules (batch B09)`.
В `status.tsv` все 12 → `tested`.

## Состав (все 12 модулей)

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `mtk_slbc` | vendor_ramdisk | tanzanite `.../slbc/slbc.c` (+ `.h`, `slbc_ops.h`, `slbc_sdk.h`, `mtk_slbc_sram.h`) | 36976 / `557c7a0389f496f99b099687c346be9d5571667bb3149ddd7052db834dfd3908` | OK: 1/1, 41/41 (0), 44/44, — |
| `mtk_smi_dbg` (modinfo `mtk_smi_dbg`) | vendor_ramdisk | tanzanite `.../smi/mtk-smi-dbg.c` (+ `.h`) | 108032 / `88f88fd1c0ee863b7bc5cd700bc467f2a640d68ccececfbb4fd779a90065a9b4` | OK: 79/79, 63/64 (0), 27/27, `mtk-smi,emi,clk-common` |
| `mtk_ssc` | vendor_dlkm | tanzanite `.../ssc/ssc_module.c` (+ `inc/ssc_module.h`) | 28816 / `6cee9e3894e94b104a38395a9f3ad068ba1b1a3e0125cc038f2e919510bbb4a4` | OK: 26/26, 11/11 (0), 7/7, `tinysys-scmi,aee_aed` |
| `mtk_ssc_dbg_v2` (modinfo `mtk_ssc_dbg_v2`) | vendor_dlkm | tanzanite `.../ssc/debug/v2/ssc_dbg_v2.c` (+ `ssc_sysfs.h`) | 18528 / `57469f2a788e688480dbef19e5e34043c396ae45ec86b6d0755744fceda4912f` | OK: 12/12, 6/6 (0), 0/0, `mtk-ssc` |
| `mtk_swpm_legacy` (modinfo `mtk_swpm_legacy`) | vendor_dlkm | tanzanite `.../swpm_legacy_v2/` (`swpm_module.c`, `swpm_module_ext.c`, `mtk_swpm_fs/mtk_swpm_{common_sysfs,sysfs_procfs}.c`) | 42520 / `e3e2f59ce63a2188807db075bb30ce6bdaa226063fabc1be4ba29e104a7c6137` | OK: 26/26, 37/37 (0), 25/25, `sspm_v3` |
| `mtk_swpm_perf_arm_pmu_legacy` (modinfo `mtk_swpm_perf_arm_pmu_legacy`) | vendor_ramdisk | tanzanite `.../swpm_legacy_v2/swpm_perf_arm_pmu.c` (+ `inc/swpm_perf_arm_pmu.h`) | 22696 / `3e6668dcfc858359d47e9827c97fafec60ea694a033d83b67b7c6c03bd487c53` | OK: 12/12, 10/10 (0), 5/5, — |
| `mtk_swpm_dbg_common_v1_legacy` (modinfo `mtk_swpm_dbg_common_v1_legacy`) | vendor_dlkm | tanzanite `.../swpm_legacy_v2/modules/debug/v1/swpm_dbg_fs_common.c` (+ `.h`, `swpm_dbg_common_v1.h`) | 19032 / `fb73bd624f874633839ee9d0cdf708aa3da725b2b2ba4aebf3f7ca86583dfe12` | OK: 15/15, 8/8 (0), 4/4, `mtk-swpm-legacy,ged,mtk_gpu_hal,mtk-swpm-perf-arm-pmu-legacy` |
| `mtk_vow` (modinfo `mtk_vow`) | vendor_dlkm | tanzanite `.../vow/ver02/` (`vow.c`, `vow_scp.c`) | 139088 / `c9fcb711a46bc985c1d2978de370b768b29dc7df456bbe8b5dc54a7259e9b362` | OK: 54/54, 76/77 (0), 2/2, `scp,mtk_tinysys_ipi` |
| `nfc_i2c` | vendor_dlkm | tanzanite `.../nfc/nxp-nfc/` (3 `.c`: `common.c`, `common_ese.c`, `i2c_drv.c`) | 52920 / `c11d6b5e9c13bf6adac75884a37fb632c855f569f890a3cc5ede501694fcb17b` | OK: 58/58, 32/32 (0), 6/6, — |
| `perf_helper` | vendor_dlkm + vendor_ramdisk | tanzanite `drivers/misc/perfhelper/perfhelper.c` (+ `perfhelper.h`) | 54888 / `61ed614ba204bfcdd770e4122c8357ee48873ecd8fa82fca76cde412d335321c` | OK: 65/65, 30/30 (0), 0/0, — |
| `pidmap` | vendor_ramdisk | tanzanite `.../pidmap/pidmap.c` | 24128 / `46f4618ce88eec41c396cd3c734a42a8743c74005494946e2ffc1981f4d5926f` | OK: 24/24, 10/10 (0), 1/1, — |
| `rps_perf` | vendor_dlkm | tanzanite `.../rps/rps_perf.c` (+ `rps_perf.h`) | 14168 / `6cf9b8671752b480fb224f27e9367060a69a2b76333d16473caad43e85adf292` | OK: 12/12, 1/1 (0), 1/1, — |

**12/12 OK**: импорты 100 % (CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(`patch_exports_to_stock.py`: `mtk_smi_dbg` 5 CRC, `mtk_ssc` 1 — `ssc_kobj`, `nfc_i2c` 5 CRC
(4 `nfc_i2c_dev_*` + `nfc_ese_pwr`/`perform_ese_cold_reset`), `rps_perf` 1 — `set_rps_map`, у
остальных 0), `depends` и modinfo совпадают со стоком (`patch_depends_to_stock.py`: порядок у
всех 12 совпал без правки). У `mtk-smi-dbg` (63/64) и `mtk-vow` (76/77) kCFI по 1 локальной
функции built при real-diff 0.

## Отличия конфигурации и грабли

- **`mtk_slbc`.** `obj-m := mtk_slbc.o`, `mtk_slbc-y := slbc.o` (исходник `slbc.c`, KO
  `mtk_slbc.ko` с подчёркиванием); 1 объект (по `BUILD.bazel` — только `slbc.c`); include
  `-I$(src)`, `misc/mediatek/include`, `mt-plat`, `sspm`, `sspm/v3`, `tinysys_scmi`,
  `dma-buf/heaps`, `$(srctree)/include`; CONFIG-веток в коде нет.
- **`mtk_smi_dbg`: `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3`.** В `mtk-smi-dbg.c:30,1319,1535`
  ветка под макросом добавляет `mtk_smmu_set_pm_ops`/`smmu_v3_enabled` и строку
  `arm,smmu-v3`; в стоке их нет (импорт `of_find_compatible_node` — из
  `for_each_compatible_node`), в `mgk_defs.mk` макрос =1 → `-U` в `mk`. Include:
  `$(DMP)/include/soc/mediatek`, `hw_sem`, `clk/mediatek`, `iommu`,
  `iommu/arm/arm-smmu-v3`, `misc/mediatek/include`; `CONFIG_MTK_EMI=1`,
  `CONFIG_DEVICE_MODULES_MTK_SMI=1`; `CONFIG_MTK_SMI_DEBUG` не задан.
- **`mtk_ssc`.** `mtk-ssc.o` + `mtk-ssc-y := ssc_module.o`; include `src/inc`,
  `misc/mediatek/include`, `mt-plat`, `tinysys_scmi`, `gpufreq/v2/include`, `aee/aed`;
  `CONFIG_MTK_AEE_FEATURE=1` (mgk_defs), `CONFIG_ARM_SCMI_PROTOCOL=y` (`out/.config`);
  `CONFIG_GPU_SUPPORT` не задан — как в стоке (нет gpufreq-импортов). 1 CRC пропатчен
  (`ssc_kobj`).
- **`mtk_ssc_dbg_v2`.** `mtk-ssc-dbg-v2.o` + `mtk-ssc-dbg-v2-y := debug/v2/ssc_dbg_v2.o`;
  include `src/inc`, `src/debug/v2`, `misc/mediatek/include`, `mt-plat`; dep `mtk-ssc`.
- **`mtk_swpm_legacy`.** Стоковый `.ko` — `mtk-swpm-legacy.ko` (дефисы, `description
  "mtk swpm module"`, `depends sspm_v3`) — цель `mtk-swpm-legacy` из
  `swpm_legacy_v2/BUILD.bazel` (4 объекта: `swpm_module.o`, `swpm_module_ext.o`,
  `mtk_swpm_fs/mtk_swpm_common_sysfs.o`, `mtk_swpm_fs/mtk_swpm_sysfs_procfs.o`), а не
  `mtk_swpm.c`/`mtk_swpm_common.c` из `swpm_legacy/Makefile` (в `status.tsv` source_path
  указывает на `swpm_legacy/Makefile` — для сборки используется `swpm_legacy_v2`).
  `CONFIG_MTK_TINYSYS_SSPM_SUPPORT=1` → `sspm_reserve_mem_get_{phys,size,virt}` (sspm_v3).
- **`mtk_swpm_perf_arm_pmu_legacy`.** `mtk-swpm-perf-arm-pmu-legacy.o` +
  `-y := swpm_perf_arm_pmu.o` (1 объект); include `src/inc`; CONFIG в исходнике нет;
  экспорты `swpm_arm_pmu_*`, `swpm_arm_dsu_pmu_*`.
- **`mtk_swpm_dbg_common_v1_legacy`: `-DCONFIG_MTK_SWPM_PERF_ARMV8_PMU_LEGACY_V2=1`.**
  1 объект `modules/debug/v1/swpm_dbg_fs_common.o`; include `src`, `modules/debug/v1`,
  `inc`, `mtk_swpm_fs`, misc/include, mt-plat. В `swpm_dbg_fs_common.c:16,93,206` под этим
  макросом вызовы `swpm_arm_pmu_*`/`swpm_arm_dsu_pmu_*` (в стоковых импортах есть, сток
  `depends` содержит `mtk-swpm-perf-arm-pmu-legacy`); в `mgk_defs.mk` только
  `CONFIG_MTK_SWPM_PERF_ARMV8_PMU=1` → задаём локально.
- **`mtk_vow`: исходник `ver02` (не `ver01`), `-UCONFIG_MTK_AEE_FEATURE`.** `ver01` —
  старый код 5.10 (`set_fs`/`KERNEL_DS`, `struct timespec`, лишний аргумент) и на 6.12 не
  компилируется; в tanzanite 6.12 есть `vow/ver02/` с `ver02/BUILD.bazel` (srcs `vow.c` +
  `vow_scp.c`). Стоковый `mtk-vow.ko` собран из ver02: строки `payloaddump`/
  `pmic_6366_version`/`DumpData_Wait_Queue`, экспорт `vow_ipi_send`, импорты
  `nvmem_device_read`/`devm_nvmem_device_get`/`scp_*`. `mtk-vow.o` + `-y := ver02/vow.o
  ver02/vow_scp.o`; include `src`, `src/ver02`, `vow`, `scp/include`, `misc/include`,
  `mt-plat`. `VOW_ASSERT` в `vow_assert.h` под `#ifdef CONFIG_MTK_AEE_FEATURE` вызывает
  `aee_kernel_exception_api` (mgk_defs =1 для `mtk_ssc`) → локально `-UCONFIG_MTK_AEE_FEATURE`
  (иначе лишний `aee_aed`: сток `depends scp,mtk_tinysys_ipi`).
- **`nfc_i2c`: 3 объекта, правки в копии снимка.** Стоковый `nfc_i2c.ko` (53776 Б,
  depends —, 6 экспортов: `nfc_ese_pwr`, `perform_ese_cold_reset`,
  `nfc_i2c_dev_{probe,remove,suspend,resume}`) собран из `common.o`, `common_ese.o`,
  `i2c_drv.o`: без `cold_reset.c`/`nfc_vbat_monitor.c` и без `CONFIG_NXP_COLD_RESET`/
  `CONFIG_NXP_NFC_VBAT_MONITOR` (в импортах нет `i2c_register/del_driver`,
  `kthread_create_on_node`, `msleep`, `wake_up_process`; холодный reset-таймер и
  `perform_ese_cold_reset` — из `common_ese.c`), без `module_init`/`module_exit`. В копии
  снимка: удалён донорский `Kbuild` (перекрывал наш Makefile → `make` ничего не собирал);
  в `device_log.h` добавлен include guard (его подключали `common.h` и `cold_reset.h`);
  в `i2c_drv.c` блок `i2c_device_id`/`driver`/`module_init`/`module_exit` заменён на
  `EXPORT_SYMBOL(nfc_i2c_dev_probe/remove/suspend/resume)`. `mk/nfc_i2c.mk`: 3 объекта,
  include `src`, misc/include, mt-plat, mt-plat/mt6789/include, pmic/include; 5 CRC
  пропатчено.
- **`perf_helper`: исходник `drivers/misc/perfhelper/perfhelper.c`.** Не
  `mediatek/kswapd_aff/perf_helper.c` (там только `kswapd_affinity`; в `status.tsv`
  source_path неверный). Стоковый `perf_helper.ko` (55984 Б, depends —, 65 импортов,
  30 kCFI, в `stock-vramdisk` тот же sha) содержит `kswapd_pid`, `kdamond_cpuset`,
  `kcompactd_pid`, `perflock_exception/records`, `mimd*`, `global_reclaim`,
  `memcg_reclaim_once`, `android_vh_tune_scan_type` — это `perfhelper/perfhelper.c`
  (1029 строк; в stock-строке путь `drivers/misc/perf_helper/perf_helper.c` — та же версия).
  `mk/perf_helper.mk`: `obj-m := perf_helper.o`, `perf_helper-y := perfhelper.o`, `-I$(src)`;
  CONFIG-веток нет (`CONFIG_PERF_HELPER=1` уже в mgk_defs). Стоковый `perf_helper.ko` есть
  в обоих разделах (`stock-dlkm` и `stock-vramdisk`, sha одинаковый), поэтому `.ko`
  заменён и в `vendor_dlkm/perf_helper.ko` (и добавлен в `patch-images.py` для
  `vendor_dlkm`), и в `vendor_ramdisk/perf_helper.ko` (упаковывается сборкой).
- **`pidmap`.** 1 объект (`pidmap.c`); include `-I$(src)`, `misc/mediatek/include`,
  `include/mt-plat` (`<mt-plat/mtk_pidmap.h>`); `CONFIG_MTK_PID_MAP=1` уже в `mgk_defs.mk`;
  CONFIG-веток в коде нет; экспорт `get_pidmap_aee_buffer`, depends — (как в стоке).
- **`rps_perf`.** 1 объект (`rps_perf.c`, `rps_perf.h`); include `-I$(src)`;
  `#if IS_ENABLED(CONFIG_RPS)` (`CONFIG_RPS=y` в `out/.config`), `CONFIG_MTK_NET_RPS=1` уже в
  `mgk_defs.mk`; экспорт `set_rps_map` (1 CRC пропатчен), depends —.
- `common.mk` — из b08_misc с `include $(B09)/mgk_defs.mk`; `mgk_defs.mk` — копия b08_misc
  (конфиг 2.27; уже есть `MTK_SLBC=1`, `MTK_SSC_MODULE=1`, `MTK_SSC_DBG_V2=1`,
  `TINYSYS_SSPM_SUPPORT=1`, `TINYSYS_SSPM_V3=1`, `MTK_AEE_FEATURE=1`, `PERF_HELPER=1`);
  `patch_depends_to_stock.py` — копия из b08_misc.

## Сборка и проверка

Стенд `/mnt/ssd/kernel-src/b09-misc-build/` (`mods/`, `stripped/`, `verify/*.json`), лог
`build-20261226.log` (`BUILD_OK`, `ИТОГ: 12/12 OK`), запуск — `build.sh` в защищённом юните
(`systemd-run --user --unit=emerald-kernel-mod ... -p OOMScoreAdjust=800 -p MemoryHigh=11G
-p OOMPolicy=continue -p Nice=10 bash .../b09_misc/build.sh`). `verify_mod.py` 12/12 OK;
`strip` в `stripped/`, `patch_exports_to_stock.py` (5 CRC у `mtk_smi_dbg`, 1 у `mtk_ssc`, 5 у `nfc_i2c`, 1 у
`rps_perf`, остальные 0), `patch_depends_to_stock.py` (порядок зависит совпал у всех 12).
Подготовка подпачек — `/mnt/ssd/kernel-src/b09-misc-build/prep-sub{1,2,3}.md`; история правок
(ver02, AEE, nfc, perf_helper) — в отчёте `reports/task-B09-mtk-misc-wave.md`.

## Проверка на телефоне (26.12, ~12:40, слот `_a`, 2.27, userdebug)

Прошито 26.12: `vendor_boot_a` = `a76a410a03eb3c04e96b3f6a4177b71c72d8f589d97e8ad4b6d672dfc01c95c3`
(67 108 864 Б) из bootloader; `vendor_dlkm_a` = `ef66646d2723c3085070661eb38b1eda7622bb17617740a745844b2cb6698856`
(47 992 832 Б) из fastbootd с `resize-logical-partition vendor_dlkm_a 47992832` (раздел вырос
47 595 520 → 47 992 832; образы и скрипты — `/mnt/ssd/kernel-src/b09-misc-image/`).
Бэкап/откат B08 — `/mnt/hdd/emerald-backups/kit-20261226-b09/` (`vendor_boot_a-b08-base.img`
`53d21467…`, `vendor_dlkm_a-b08-base.img` `0df80d44…`, `SHASUMS.txt`, `README.txt`; откат —
`vendor_boot_a` из bootloader, `vendor_dlkm_a` из fastbootd с resize обратно 47595520).

- `boot_completed=1`, `Enforcing`, `userdebug`, `adb root`; **12/12 `Live`**; 48 модулей
  B05–B08 тоже Live (60/60, без MISSING).
- initcall `returned 0` у 9 модулей (`mtk_slbc`, `mtk_smi_dbg`, `pidmap`,
  `mtk_swpm_perf_arm_pmu_legacy`, `mtk_ssc`, `mtk_ssc_dbg_v2`, `mtk_vow`,
  `mtk_swpm_legacy`, `perf_helper`); без своего `module_init` 3 библиотечных
  (`mtk_swpm_dbg_common_v1_legacy`, `nfc_i2c` — holder `tms_device_modules`, `rps_perf` —
  holders `ccmni`,`mtk_u_ether`) — Live/используются, как в стоке. `mtk_vow` — holder
  `mtk_scp_vow`; `mtk_ssc` — holder `mtk_ssc_dbg_v2`; `mtk_swpm_legacy` — holders
  `mtk_swpm_dbg_v6789`,`mtk_swpm_dbg_common_v1_legacy`; `mtk_slbc`/`mtk_smi_dbg` — по 7/9
  держателей.
- sha256 8 `.ko` в `/vendor_dlkm/lib/modules` совпали со сборкой (`sha256sum -c` OK);
  5 ramdisk-модулей Live (файлы на устройстве не смонтированы; `vendor_boot_a` = sha
  образа B09, cpio проверен до прошивки).
- Узлы: `/dev/{nq-nci,vow}`, `/proc/{pidmap,swpm/{dram_bw,dump_power,enable,gpu_debug,
  pmu_ms_mode,swpm_arm_dsu_pmu,swpm_arm_pmu,swpm_pmsr_en,swpm_pmsr_trigger},kswapd_pid,
  kcompactd_pid,kdamond_cpuset,global_reclaim,perflock_records,perflock_exception,mimdlog}`,
  `/sys/class/{nfc,nxpnfc}`; `/sys/module` все 12; params `mtk_smi_dbg` (`smi_ut_dump`,
  `smi_larb_enable_dump`, …); `rps_cpus=3f` на `wlan0`, `p2p0`, `ccmni0`, `ccmni1`.
- dmesg: без kCFI/Oops/BUG/hung task (5 WARNING/5 Call trace/4 taint — как на B08);
  FATAL 0, ANR 0; AVC 95 (B08 90, те же классы), dmesg avc 34; новых dropbox после
  11:40:50 нет; thermal 0, батарея 100 % (29,0 °C). Регрессов нет, откат не нужен.
  Логи — `~/projects/emerald-build/logs/phone/2026-12-26-1240-b09-misc-test/`
  (`summary.txt` и полные `dmesg.txt`, `logcat.txt`, `module-sha-dlkm.txt`,
  `partitions.txt`, `nodes.txt`).
- `status.tsv`: все 12 → `tested`; отчёт —
  `~/projects/emerald-buildnotes/reports/task-B09-mtk-misc-wave.md`.

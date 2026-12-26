# b09_misc — волна B09 (mtk-misc): подпачка 1 из 12 (5 модулей) — собраны, сверены, в дереве; НЕ прошиты (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12 (`MTK_kernel_device_modules`).
**Подпачка 1 (5 из 12):** **vendor_ramdisk** — `mtk_slbc` (`mtk_slbc.ko`), `mtk_smi_dbg`
(`mtk-smi-dbg.ko`, dep `mtk-smi,emi,clk-common`); **vendor_dlkm** — `mtk_ssc`
(`mtk-ssc.ko`, dep `tinysys-scmi,aee_aed`), `mtk_ssc_dbg_v2` (`mtk-ssc-dbg-v2.ko`, dep
`mtk-ssc`), `mtk_swpm_legacy` (`mtk-swpm-legacy.ko`, dep `sspm_v3`).
Остальные 7 модулей B09 (подпачки 2–3): `mtk_swpm_dbg_common_v1_legacy`,
`mtk_swpm_perf_arm_pmu_legacy`, `mtk_vow`, `nfc_i2c`, `perf_helper`, `pidmap`, `rps_perf`.
Стоковые `.ko` для сверки — `stock-vramdisk` и `stock-dlkm/lib/modules`. Каталог `b09_misc`,
стенд `/mnt/ssd/kernel-src/b09-misc-build/`: `modules/b09/`, `b09-build/`, `b09-image/` заняты
волной B09 IOMMU/TCPC/USB (25.12).

**Подпачка 1: 5/5 модулей собраны (`BUILD_OK`, `ИТОГ: 5/5 OK`), сверены (`verify_mod.py`
5/5 OK) и лежат в дереве** (`vendor_dlkm/`, `vendor_ramdisk/`); **на телефон НЕ
прошивались** — тестовый образ (`vendor_boot` + `vendor_dlkm`), бэкап, ревью `install`,
прошивка и телефонная проверка — после сборки всех 12 модулей B09.

## Состав (подпачка 1)

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `mtk_slbc` | vendor_ramdisk | tanzanite `.../slbc/slbc.c` (+ `.h`, `slbc_ops.h`, `slbc_sdk.h`, `mtk_slbc_sram.h`) | 36976 / `557c7a0389f496f99b099687c346be9d5571667bb3149ddd7052db834dfd3908` | OK: 1/1, 41/41 (0), 44/44, — |
| `mtk_smi_dbg` (modinfo `mtk_smi_dbg`) | vendor_ramdisk | tanzanite `.../smi/mtk-smi-dbg.c` (+ `.h`) | 108032 / `88f88fd1c0ee863b7bc5cd700bc467f2a640d68ccececfbb4fd779a90065a9b4` | OK: 79/79, 63/64 (0), 27/27, `mtk-smi,emi,clk-common` |
| `mtk_ssc` | vendor_dlkm | tanzanite `.../ssc/ssc_module.c` (+ `inc/ssc_module.h`) | 28816 / `6cee9e3894e94b104a38395a9f3ad068ba1b1a3e0125cc038f2e919510bbb4a4` | OK: 26/26, 11/11 (0), 7/7, `tinysys-scmi,aee_aed` |
| `mtk_ssc_dbg_v2` (modinfo `mtk_ssc_dbg_v2`) | vendor_dlkm | tanzanite `.../ssc/debug/v2/ssc_dbg_v2.c` (+ `ssc_sysfs.h`) | 18528 / `57469f2a788e688480dbef19e5e34043c396ae45ec86b6d0755744fceda4912f` | OK: 12/12, 6/6 (0), 0/0, `mtk-ssc` |
| `mtk_swpm_legacy` (modinfo `mtk_swpm_legacy`) | vendor_dlkm | tanzanite `.../swpm_legacy_v2/` (`swpm_module.c`, `swpm_module_ext.c`, `mtk_swpm_fs/mtk_swpm_{common_sysfs,sysfs_procfs}.c`) | 42520 / `e3e2f59ce63a2188807db075bb30ce6bdaa226063fabc1be4ba29e104a7c6137` | OK: 26/26, 37/37 (0), 25/25, `sspm_v3` |

**5/5 OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(`patch_exports_to_stock.py`: `mtk_ssc` 1 CRC — `ssc_kobj` `0x2c0e0e48 -> 0x444cae57`; у
остальных 0), `depends` и modinfo совпадают со стоком (`patch_depends_to_stock.py`: порядок
у всех 5 совпал без правки). У `mtk-smi-dbg` kCFI 63/64 при real-diff 0 — 1 локальная
функция built.

## Отличия конфигурации и грабли

- **`mtk_slbc`.** `obj-m := mtk_slbc.o`, `mtk_slbc-y := slbc.o` (исходник `slbc.c`, имя
  модуля с подчёркиванием, KO `mtk_slbc.ko`); 1 объект (по `BUILD.bazel` — только `slbc.c`,
  не `slbc_mt*.c`); include `-I$(src)`, `misc/mediatek/include`, `mt-plat`, `sspm`,
  `sspm/v3`, `tinysys_scmi`, `dma-buf/heaps`, `$(srctree)/include`; CONFIG-веток в коде нет.
- **`mtk_smi_dbg`: `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3`.** В `mtk-smi-dbg.c:30,1319,1535`
  ветка `#if IS_ENABLED(CONFIG_DEVICE_MODULES_ARM_SMMU_V3)` добавляет
  `mtk_smmu_set_pm_ops`/`smmu_v3_enabled` и строку `arm,smmu-v3`; в стоковом `.ko` их нет
  (импорт `of_find_compatible_node` в стоке — из `for_each_compatible_node`, строки 1415+),
  а `mgk_defs.mk` волны задаёт макрос =1 → `-U` в `mk`. Include: `$(DMP)/include/soc/mediatek`,
  `hw_sem`, `clk/mediatek`, `iommu`, `iommu/arm/arm-smmu-v3`, `misc/mediatek/include`.
  `CONFIG_MTK_EMI=1`, `CONFIG_DEVICE_MODULES_MTK_SMI=1`; `CONFIG_MTK_SMI_DEBUG` не задан.
- **`mtk_ssc`.** `mtk-ssc.o` + `mtk-ssc-y := ssc_module.o`; include `src/inc`,
  `misc/mediatek/include`, `mt-plat`, `tinysys_scmi`, `gpufreq/v2/include`, `aee/aed`;
  `CONFIG_MTK_AEE_FEATURE=1` (mgk_defs), `CONFIG_ARM_SCMI_PROTOCOL=y` (`out/.config`) —
  импорты `aee_kernel_exception_api_func`, `get_scmi_tinysys_info`/`scmi_tinysys_*`;
  `CONFIG_GPU_SUPPORT` не задан — как в стоке (нет gpufreq-импортов). 1 CRC пропатчен
  (`ssc_kobj`).
- **`mtk_ssc_dbg_v2`.** `mtk-ssc-dbg-v2.o` + `mtk-ssc-dbg-v2-y := debug/v2/ssc_dbg_v2.o`;
  include `src/inc`, `src/debug/v2`, `misc/mediatek/include`, `mt-plat`; dep `mtk-ssc`
  (`ssc_enable`, `ssc_kobj`, 7 экспортов у mtk-ssc).
- **`mtk_swpm_legacy`.** Стоковый `.ko` — `mtk-swpm-legacy.ko` (дефисы, `description
  "mtk swpm module"`, `depends sspm_v3`) — это цель `mtk-swpm-legacy` из
  `swpm_legacy_v2/BUILD.bazel` (4 объекта: `swpm_module.o`, `swpm_module_ext.o`,
  `mtk_swpm_fs/mtk_swpm_common_sysfs.o`, `mtk_swpm_fs/mtk_swpm_sysfs_procfs.o`), а не
  `mtk_swpm.c`/`mtk_swpm_common.c` из `swpm_legacy/Makefile` (там имя `mtk_swpm_legacy.o` с
  подчёркиваниями; в `status.tsv` source_path указывает на `swpm_legacy/Makefile` — для
  сборки используется `swpm_legacy_v2`). `CONFIG_MTK_TINYSYS_SSPM_SUPPORT=1` →
  `sspm_reserve_mem_get_{phys,size,virt}` (sspm_v3), как в стоке. Include `src`, `src/inc`,
  `src/mtk_swpm_fs`, `misc/mediatek/include`, `mt-plat`, `tinysys_scmi`, `sspm/v3`, `qos`.
- `common.mk` — из b08_misc с `include $(B09)/mgk_defs.mk`; `mgk_defs.mk` — копия b08_misc
  (конфиг 2.27); `patch_depends_to_stock.py` — копия из b08_misc.

## Сборка и проверка

Стенд `/mnt/ssd/kernel-src/b09-misc-build/` (`mods/`, `stripped/`, `verify/*.json`), лог
`build-20261226.log` (`BUILD_OK`, `ИТОГ: 5/5 OK`), запуск — `build.sh` в защищённом юните
(`systemd-run --user --unit=emerald-kernel-mod ... -p OOMScoreAdjust=800 -p MemoryHigh=11G
-p OOMPolicy=continue -p Nice=10 bash .../b09_misc/build.sh`). `verify_mod.py` 5/5 OK;
`strip` в `stripped/`, `patch_exports_to_stock.py` (1 CRC у `mtk_ssc`), `patch_depends_to_stock.py`
(порядок зависит совпал у всех 5). Подготовка подпачки —
`/mnt/ssd/kernel-src/b09-misc-build/prep-sub1.md`. Статус: собраны, сверены, в дереве; НЕ
прошиты; в `status.tsv` 5 строк B09 — `verified` (правит оркестратор).

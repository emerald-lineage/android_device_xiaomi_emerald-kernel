# b16 — волна B16 (группа other, 4 модуля): 2/4 OK + 2/4 RISK (собраны и сверены, не прошиты)

Статус: **B16 собрана и сверена 26.12.2026 18:11 (`ИТОГ: 2/4 OK`, `BUILD_OK`):
2/4 OK (`teeperf`, `timer_mediatek`) + 2/4 RISK (`system_heap`,
`xiaomi_spi_tee`); `.ko` разложены в дерево (`vendor_ramdisk/` 3 файла,
`vendor_dlkm/` 1 файл), на телефон не прошивались, тестовые образы не
делались, коммитов нет, `status.tsv` не менялся.**
Состав (4 модуля): `system_heap` (`vendor_ramdisk`), `teeperf`
(`vendor_ramdisk`), `timer_mediatek` (`vendor_ramdisk`), `xiaomi_spi_tee`
(`vendor_dlkm`, зависит от `mtk_disp_notify,spi-mt65xx`).
Подготовка — `/mnt/ssd/kernel-src/b16-build/prep-sub1.md`, сборка/сверка —
лог `build-20261226.log` (18:11), `.ko` сохранены в `all-ko/` (и лежат в
`stripped/`), json — `verify/`. Стенд — `/mnt/ssd/kernel-src/b16-build/`.
Исходники — снимок tanzanite 6.12 в
`modules/b16/src/MTK_kernel_device_modules/...` (20 файлов).

## Сборка: результаты

Сборка в юните `emerald-kernel-mod` (`OOMScoreAdjust=800`, `MemoryHigh=11G`),
лог `build-20261226.log` (запуск `=== 2026-12-26 18:11:49 b16 build`,
`ИТОГ: 2/4 OK`, `BUILD_OK`), `run-sub1.log`: unit success, 5.424 с, CPU
8.906 с, пик памяти 241.6 МБ (swap 0). 4 json в `verify/`; `.ko` — в
`all-ko/` (и `stripped/`).

| Модуль | Раздел | stripped .ko | размер (сток) | sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|---|
| `system_heap` | vendor_ramdisk | `system_heap.ko` | 158904 (158736) | `6ffdf87038243e2699803c9365286f8ac98866435ac6ae0a85a8c36b184d1777` | **RISK:** имп. 109/109 (crc-diff 0, missing 0, extra 1 `of_find_compatible_node`), kCFI 101/101 real-diff 0, эксп. 36/36, — |
| `teeperf` | vendor_ramdisk | `teeperf.ko` | 23800 (23968) | `d53a889678e556f1a27f1d2b02ca51dc019a3badad2d74b9ab5a49e68867695f` | OK: 27/27, 11/11 real-diff 0, 0/0, — |
| `timer_mediatek` | vendor_ramdisk | `timer-mediatek.ko` | 23080 (23408) | `fe4aa51effb9f9ff8969eea5285d4aa85ef83c6f78dc1c23d75ca4c4e79d256b` | OK: 23/23, 16/16 real-diff 0, 0/0, — |
| `xiaomi_spi_tee` | vendor_dlkm | `xiaomi_spi_tee.ko` | 61176 (58984) | `ab2f418f6ba77dbe5bafcadc46c2f9c77df0b6b6d811200bfb50758609adc86e` | **RISK:** имп. 67/67 (crc-diff 0, missing 0, extra 4 `__kmalloc_noprof`,`kfree`,`mem_alloc_profiling_key`,`param_ops_uint`), kCFI 27/27 real-diff 0, эксп. 0/0, `mtk_disp_notify,spi-mt65xx` |

**2/4 OK + 2/4 RISK.** `teeperf`, `timer_mediatek` — импорты 100 % (CRC равны
стоку), kCFI real-diff 0, экспорты совпадают (0/0), `depends` и modinfo
совпадают со стоком. `patch_exports_to_stock.py`: 23 CRC у `system_heap`,
0 у остальных 3. `patch_depends_to_stock.py`: порядок совпал у всех 4
(`xiaomi_spi_tee` — `mtk_disp_notify,spi-mt65xx`).

**RISK `system_heap`:** 1 лишний импорт `of_find_compatible_node` (crc-diff 0,
missing 0, kCFI 101/101 real-diff 0, эксп. 36/36). Причина: MTK-вариант
6.12 вызывает inline `smmu_v3_enabled()` из `mtk-smmu-v3.h:779` →
`of_find_compatible_node`; в стоке этого вызова нет. Символ экспортируется
ядром, поведение не ломается; RISK к ревьюеру.

**`xiaomi_spi_tee`:** адаптация под сток — `FP_POWER_REGULATOR`: в
`fp_platform.c` прямой `regulator_get/set_voltage/enable/get_voltage/disable`
(`regulator_set_voltage(..., 3000000, 3000000)`, сток 0x2dc6c0; было 3300000
из донорского `fp_power_ctrl.c`; в `fp_driver.h` добавлен include regulator); причина: в tanzanite питание
вынесено в отдельный `fp_power_ctrl` (нет в стоке/DT), а на телефоне
fingerprint@0 на spi3 (`compatible = "xiaomi,xiaomi-fp"`) реально использует
регулятор `regulator.14` (`vfp`). **RISK:** extra 4 импорта
(`__kmalloc_noprof`, `kfree`, `mem_alloc_profiling_key`, `param_ops_uint` —
символы профилирования/аллокатора, экспортируются ядром, проверено
`/proc/kallsyms`), crc-diff 0, missing 0, kCFI 27/27 real-diff 0, эксп.
0/0, `depends` `mtk_disp_notify,spi-mt65xx`.

Расхождение `source_path` со `status.tsv`: у `system_heap` и `timer_mediatek`
указаны Xiaomi-пути (`Xiaomi_Kernel_OpenSource/...`), но стоки собраны из
MTK-вариантов (подтверждение по символам/строкам — `prep-sub1.md`), взяты
MTK-варианты; `status.tsv` не правился.

Флаги/маппинг (подробно — `prep-sub1.md`): `system_heap` — 5 объектов
(`mtk-deferred-free-helper.o mtk_cache_pool.o mtk_dmabuf_monitor.o
mtk_page_pool.o mtk_system_heap.o`), `-I$(src)`; `teeperf` — 2 объекта
(`main.o user.o`), `-I$(src)`, `CONFIG_TEE_PERF_SUPPORT=1` (mgk_defs);
`timer_mediatek` — 1 объект, `-DTIMER_MEDIATEK_TEST_ENABLED=0`, `-I$(src)
-I$(srctree)/drivers/clocksource -I$(DMP)/drivers/clocksource`,
`CONFIG_DEVICE_MODULES_MTK_TIMER=1` (mgk_defs); `xiaomi_spi_tee` — 3 объекта
(`fp_driver.o fp_netlink.o fp_platform.o`),
`-DCONFIG_FP_MTK_PLATFORM -DFP_POWER_REGULATOR`, `-I$(src)`,
`CONFIG_COMPAT=y` (out/.config).

**Раскладка в дерево** (sha256 совпали с `all-ko/`): `vendor_ramdisk/` —
3 файла (`system_heap.ko`, `teeperf.ko`, `timer-mediatek.ko`);
`vendor_dlkm/` — 1 файл (`xiaomi_spi_tee.ko`). Волна готова к тестовым
образам и ревьюеру; на телефон не прошивалась.

## Статус в status.tsv

`/mnt/ssd/kernel-src/mod-kit/status.tsv`: все 4 модуля B16 — `verified`.
Всего: **379 `tested`, 4 `verified`, 5 `built`, 0 `source`, 10 `closed`**.

## Дальше

Тестовые образы (`vendor_boot` + `vendor_dlkm`), ревьюер на чек-поинт
`install`, прошивка и проверка на телефоне; затем 5 `built` с batch `-`
(`gt9916`, Mali trio, `mtk_peak_power_budget` — ждут волны/телефона).

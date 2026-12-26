# b16 — волна B16 (группа other, 4 модуля): 4/4 `tested` (собраны, сверены, прошиты и проверены на телефоне; 2 OK + 2 принятых RISK)

Статус: **B16 — 4/4 `tested` (собраны и сверены 26.12.2026 18:11
(`ИТОГ: 2/4 OK`, `BUILD_OK`): 2/4 OK (`teeperf`, `timer_mediatek`) + 2/4
RISK (`system_heap`, `xiaomi_spi_tee`); `.ko` в дереве (`vendor_ramdisk/`
3 файла, `vendor_dlkm/` 1 файл); прошиты и проверены на телефоне 26.12.2026
18:19–18:22, PASS, регрессий нет). `status.tsv`: 383 `tested`, 0 `verified`,
5 `built`, 0 `source`, 10 `closed`.**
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
`vendor_dlkm/` — 1 файл (`xiaomi_spi_tee.ko`).

## Прошивка и проверка на телефоне (26.12.2026, PASS)

Образы `/mnt/ssd/kernel-src/b16-image/` (база — установленный B15, снят с
телефона; `README.txt`, `notes.md`, `images.sha256`, `build.log`, `flash.log`):
- `vendor_boot-b16.img` — `51b16b57f8403e106fbd3233b1877cf05d32960e0fd0c43a1af0ea04f3399af9`
  (67 108 864 Б; 3 ramdisk-модуля: `system_heap`, `teeperf`,
  `timer-mediatek`; dtb/bootconfig/vendor_ramdisk01 не тронуты).
- `vendor_dlkm-b16.img` — `302438e4a19fc96ebada4fe93dcd6962970acd4621466ea90ea370df8688aedc`
  (53 456 896 Б; 1 dlkm-модуль `xiaomi_spi_tee`). Партиция 53 395 456 →
  **53 456 896**, resize `fastboot resize-logical-partition vendor_dlkm_a 53456896`.
- Бэкап/откат B15 — `/mnt/hdd/emerald-backups/kit-20261226-b16/`
  (`vendor_boot_a-b15-base.img` `8460f1491f11032ea2d56cd665ce25c7a3e8e74fa00704049097b09f7e52ac56`,
  `vendor_dlkm_a-b15-base.img` `cba7ef4ff23d822c9b27022814e2848dc2e09312ccdbd3ffbbf454bd95c0842e`,
  `SHASUMS.txt`; откат + resize обратно 53 395 456).
- Прошивка 26.12 ~18:18, слот `_a`: `vendor_boot_a` из bootloader,
  `vendor_dlkm_a` из fastbootd (resize + flash); boot 18:19. Проверка —
  18:22, build 2.27, userdebug, adb root.

Проверка (`~/projects/emerald-build/logs/phone/2026-12-26-1815-b16-test/`,
`summary.txt`):
- **4/4 `Live`**, **4/4 sha256 MATCH**: 3 ramdisk `.ko` — из `vendor_boot_a`
  (read-only dd, sha `51b16b57…`) — 3/3; 1 dlkm `.ko` на
  `/vendor_dlkm/lib/modules/xiaomi_spi_tee.ko` против `b16-build/all-ko` — 1/1.
- **initcall:** 4/4 `returned 0` (`timer_mediatek` 0.462, `system_heap` 0.706,
  `teeperf` 1.121, `xiaomi_spi_tee` 6.949911).
- dmesg: Oops=0, BUG=0, kCFI=0, hung task=0, WARNING=5 / Call trace=5 — тот же
  набор, что B15 (та же тройка boot-warning, cmdq, e2fsck, eBPF); новых
  ошибок от B16 нет. logcat: FATAL EXCEPTION=0, ANR in=0; dropbox: новых
  падений/ANR нет (известный `MI_RIC` SIGABRT — pre-existing). Регрессии:
  60/60 prev-модулей `Live` (B15/B14/B13/B12/B11 по 12/12).
- Функционально: **`xiaomi_spi_tee`** — Live (refcnt 3, coresize 36864,
  param `bufsiz`), `/sys/bus/spi/devices/spi3.0/driver -> xiaomi-fp`,
  `/dev/xiaomi-fp` (462,0), dmesg `fp_init`/`fp_probe`/`fp_parse_dts`
  (irq_gpio 512, pinctrl OK), `fp_power_on` `power on regulator_value 3000000`,
  `fp probe success`, `fp_open Success` (irq 17), `fp_spi_clk` enable/disable,
  `FP_IOC_*` работают; `regulator.14` (`vfp`) state=enabled,
  microvolts=3000000, num_users=1; `fingerprint-service.odm` и `udfps` живы.
  **`system_heap`** — Live (refcnt 60, holders camera_fdvt_isp51, ged,
  mdp_drv_mt6789, mediatek_drm_v1, mtk_heap_debug, mtk_mml, mtk_sec_heap,
  mtk_vcodec_dec/enc), dma_heap `system`/`system-uncached`/`mtk_mm`/
  `mtk_mm-uncached` созданы, `/dev/dma_heap` — 8 узлов; `/dev/video0/1/2`,
  3 камеры, `camerahalserver`, `c2-mediatek-64b` и `media.camera` на месте.
  **`teeperf`** — Live, `/dev/teeperf` (500,1), `[TEEPERF]: not set cpu index`
  штатно. **`timer_mediatek`** — Live, initcall 0, clocksource
  `arch_sys_counter`.
- Базовое: `/data` f2fs rw, `wlan0` UP, battery 100 %, overlays emerald все 6,
  zram/swap активен, `system_server`/`surfaceflinger` OK, `boot_completed=1`.
  Итог: **B16 PASS, 4/4 `tested`**.

RISK `system_heap` (1 лишний импорт `of_find_compatible_node`) и
`xiaomi_spi_tee` (extra 4 импорта `__kmalloc_noprof`, `kfree`,
`mem_alloc_profiling_key`, `param_ops_uint`; адаптация `FP_POWER_REGULATOR` —
напряжение 3000000 вместо 3300000 из донорского `fp_power_ctrl.c`) **приняты
и проверены на телефоне**; подтверждение — на аудите.

Коммиты `emerald-kernel`: `dfaaccc` (`port: adapt other modules (batch B16)`)
+ финальный `docs: B16 other tested on phone`.

## Статус в status.tsv

`/mnt/ssd/kernel-src/mod-kit/status.tsv`: все 4 модуля B16 — `tested`.
Всего: **383 `tested`, 0 `verified`, 5 `built`, 0 `source`, 10 `closed`**.

## Дальше

B16 закрыта (4/4 `tested`). Остаток — 5 `built` с batch `-`
(`gt9916`, Mali trio `mali_kbase/mali_mgm/mali_prot_alloc`,
`mtk_peak_power_budget` — ждут волны/телефона).

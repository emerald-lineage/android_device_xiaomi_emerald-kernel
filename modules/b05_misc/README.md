# b05_misc — волна B05 (mtk-misc): все 12 модулей из исходников, прошиты и проверены на телефоне (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules aca9354`) + 4 emerald-драйверов АФ из emerald510:
`hqsys_pcba`, `hqsysfs`, `irq-dbg`, `log_store` (vendor_ramdisk);
`iorap2`, `lm3643`, `load_track`, `main2af`, `main3af`, `mainaf`,
`mcupm`, `mdp_drv_mt6789` (vendor_dlkm).
Стоковые `.ko` для сверки — `stock-vramdisk` и `stock-dlkm/lib/modules`.
Каталог назван `b05_misc`, а стенд — `/mnt/ssd/kernel-src/b05-misc-build/`:
`modules/b05/`, `b05-build/`, `b05-image/` заняты прошлой волной B05
(PMIC/regulators/thermal-sensors, 25.12).

## Состав

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `hqsys_pcba` | vendor_ramdisk | tanzanite `drivers/misc/hqsysfs/hqsys_pcba.c` | 20256 / `daffcfdb81b4296fd46a29ce17b81419cbf2a2b2531ef38106e2c6e2860f5509` | OK: 11/11, 5/5 (0), 2/2, — |
| `hqsysfs` | vendor_ramdisk | tanzanite `drivers/misc/hqsysfs/hqsysfs.c` | 25976 / `8f0cd3335312312fb19c1155923272854dc655af1eba81090e5daa7653b73af8` | OK: 16/16, 12/12 (0), 4/4, `hqsys_pcba` |
| `irq-dbg` | vendor_ramdisk | tanzanite `drivers/misc/mediatek/sda/irq-dbg.c` | 20496 / `1f5f673e460da918e6be164a5a3dfaf840d10100b70bfa760e84dc1432c9234a` | OK: 16/16, 4/4 (0), 1/1, — |
| `log_store` | vendor_ramdisk | tanzanite `drivers/misc/mediatek/log_store/log_store.c` | 39664 / `d8dd41e46676c33471ab790fb6caa6c1150c3f9e4c5b6100f0411f61526b2c43` | OK: 38/38, 20/21 (0, +1 лок.), 15/15, `mrdump` |
| `iorap2` | vendor_dlkm | tanzanite `drivers/misc/xiaomi/iorap2/` (8 `.c`) | 112176 / `e306f9d0feaca36079cf999fac50c3041c37b16b878511abe3dcc4b867f7e7a8` | OK: 119/119, 46/46 (0), 0/0, — |
| `lm3643` | vendor_dlkm | tanzanite `drivers/misc/mediatek/flashlight/v4l2/lm3643.c` | 37704 / `31f756fdbaccb066138f483fd0901a90b34f88a73d49b004dcd78fbe57a9acb8` | OK: 34/34, 21/21 (0), 0/0, `flashlight` |
| `load_track` | vendor_dlkm | tanzanite `performance/load_track/load_track.c` | 24968 / `088ac907299d26fb8286ebec962c9239023476559be5bb86417ee0e6cdde5004` | OK: 21/21, 6/6 (0), 3/3, — |
| `main2af` | vendor_dlkm | tanzanite `lens/vcm/proprietary/main2/` (14 `.c`) | 163568 / `92f0f79cf05734272dafb7e8719e46d803e0cb0ac299e329de2a9bf6cf2011b7` | OK: 44/44, 80/84 (0, +4 лок.), 1/1, — |
| `main3af` | vendor_dlkm | tanzanite `lens/vcm/proprietary/main3/` (4 `.c`) | 55216 / `3b64011996c90209ede932aea170bd2a8beb071e6882901658eff2bd47019843` | OK: 41/41, 31/34 (0, +3 лок.), 0/0, — |
| `mainaf` | vendor_dlkm | tanzanite `lens/vcm/proprietary/main/` (36 `.c`) + 4 `emerald_*` из emerald510 | 269368 / `62d850867cd352c21a37a2d47590461c1de0586d2b6e72ad10697fa23f489ba3` | OK: 44/44, 178/183 (0, +7 лок.), 1/1, — |
| `mcupm` | vendor_dlkm | tanzanite `drivers/misc/mediatek/mcupm/v2/` (4 `.c`) | 63320 / `fb072917402cac88a9e89af57a04ffe8735334ec70635754c2ae5b8271038c55` | OK: 63/63, 39/40 (0, +1 лок.), 8/8, `mtk-mbox,mtk_tinysys_ipi,emi-mpu` |
| `mdp_drv_mt6789` | vendor_dlkm | tanzanite `drivers/misc/mediatek/mdp/` (14 `.c`) | 787904 / `1d2275babde82e58cedee4429961bed3fa3869ff96dbedfb96e7b6110861eb66` | OK: 227/227, 656/656 (0), 2/2, `cmdq_helper_inf,aee_aed,iommu_debug,mtk-icc-core,mtk-cmdq-drv-ext,mmprofile,cmdq-sec-drv,mtk_sec_heap,mtk-smi-dbg,system_heap` |

**12/12 OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(CRC пропатчены `patch_exports_to_stock.py`: `hqsys_pcba` 1 — `get_pcba_msg`,
`hqsysfs` 1 — `register_kboj_under_hqsysfs`, `mdp_drv_mt6789` 1 — `mdp_dpc_register`;
остальные 0), `depends` и modinfo (`name`, `depends`, `license`, `description`, `author`)
совпадают со стоком. «+N лок.» — лишние локальные функции built (инлайнинг/версия
компилятора), real-diff 0: у `mcupm` в стоке один локальный символ `timesync_sync_base`,
в сборке — `timesync_sync_base_internal` (только built, real-diff 0).
Таблицы `g_stAF_DrvList` у `mainaf` (29 записей), `main2af` (11) и `main3af` (2) совпадают
со стоком 305 по составу и порядку; у `mainaf` в стоке есть неиспользуемый символ
`GT9764AF_PowerDown_Main`, которого нет в исходнике tanzanite (не экспорт, не ссылается;
kCFI real-diff 0).

## Отличия конфигурации и грабли

- **Источник.** Всё из tanzanite `MTK_kernel_device_modules` (`aca9354`), кроме 4 АФ-драйверов
  `common/emerald_{ak7314af,dw9800vaf,gt9764bavaf,gt9764vaf}` из emerald510 (взяты без правок).
  `src/` — снимок поддеревьев `drivers/misc/{hqsysfs,xiaomi/iorap2,mediatek/{sda,flashlight/v4l2,log_store,performance/load_track,mcupm,mdp,lens/vcm/proprietary/{main,main2,main3}}}`,
  `include/linux/hqsysfs.h`; `build.sh` копирует их в shadow-стенд и кладёт `mk/<модуль>.mk`
  как Makefile.
- **`hqsys_pcba`, `hqsysfs`.** `<linux/hqsysfs.h>` из `$DMP/include`
  (`NOSTDINC_FLAGS="-nostdinc -I$DMP/include"`), локальные заголовки — `-I$(src)`.
  `hqsysfs` зависит от `hqsys_pcba` (импорт `get_pcba_msg`).
- **`iorap2`.** Композит из 8 `.o` по Makefile; `pte_hot_preread.c` включает `<mm/swap.h>` —
  нужен `-I$(srctree)` (а не `-I$(srctree)/mm`: первая сборка упала на `mm/swap.h`).
- **`irq-dbg`.** `obj-m := irq-dbg.o` → файл `irq-dbg.ko`, modinfo `name: irq_dbg`.
  Без `CONFIG_MTK_IRQ_DBG_LEGACY` (в `mgk_defs.mk` только `CONFIG_MTK_IRQ_DBG=1`; стоковые
  импорты совпали с non-legacy веткой). `sched/sched.h`, `workqueue_internal.h` —
  `-I$(srctree)/kernel` из `common.mk`, плюс `-I$(DMP)/drivers/misc/mediatek/sda/include`.
- **`lm3643`.** `CONFIG_MTK_FLASHLIGHT=1` и `THERMAL=1` оставлены; `PT`, `PT_STRICT`, `DLPT`,
  `PPB` сняты (`-U`), как у `flashlight` — иначе лишние импорты `flashlight_pt_is_low`,
  `flashlight_kicker_pbm_by_device_id`. `CONFIG_MTK_FLASHLIGHT_SUBPMIC=1` задан явно.
- **`load_track`.** Одиночный `load_track.c`; `CONFIG_MTK_LOAD_TRACKER=1` уже в `mgk_defs.mk`;
  экспорты `reg_loading_tracking_sp`, `unreg_loading_tracking_sp`.
- **`log_store`.** `CONFIG_MTK_DRAM_LOG_STORE=1` уже в `mgk_defs.mk`, но `log_store.c`
  использует `CONFIG_MTK_DRAM_LOG_STORE_SIZE` — задан `0x100` в `mk/log_store.mk`
  (как в tanzanite `mgk_64_k612_defconfig`). `CONFIG_MTK_LOG_STORE_BOOTPROF` не включён
  (совпадает со стоком: нет `set_emmc_config`/`register_bootprof_write_log`).
  `-I$(DMP)/drivers/misc/mediatek/aee/mrdump` для `mrdump_helper.h`, `-I$(srctree)/kernel`
  (из `common.mk`) для `<printk/printk_ringbuffer.h>`; `depends: mrdump`.
- **`main2af`, `main3af`.** Собираются из всех `.c` `common/` (как glob в BUILD.bazel, а не по
  закомментированному Makefile): 14 и 4 объектов. Include: `-I$(src) -I$(src)/inc`,
  у `main2af` ещё `-I$(src)/common/lc898212xdaf_f/inc`.
- **`mainaf`.** Порт стока 305: в снимок `main/` добавлены 4 драйвера emerald510, в
  `inc/lens_info.h` — `AFDRV_EMERALD_*`, в `inc/lens_list.h` — extern-прототипы, в
  `main/main_lens.c` — 4 записи в начало `g_stAF_DrvList` в порядке стока
  (`EMERALD_GT9764VAF`, `EMERALD_DW9800VAF`, `EMERALD_GT9764BAVAF`, `EMERALD_AK7314AF`).
  Блок `CONFIG_BUILD_TARGET_TANZANITE` не включается (в стоке его драйверов
  `GT9764BASAF`/`PD9302AAF` нет, их файлы в `mk/mainaf.mk` не входят).
- **`mcupm`.** Версия **v2**, а не v1: в стоке 305 путь `mcupm/v2/mcupm_driver.c`
  (4 объекта `mcupm_driver/logger/plt/timesync`); include `-I$(src) -I$(src)/include -I$(src)/v2/include`,
  V2-заголовки лежат внутри `v2/`. `-DCONFIG_MTK_EMI_LEGACY=1` (без него другая ветка
  импортов EMI); `CONFIG_MTK_TINYSYS_MCUPM_SUPPORT=1` уже в `mgk_defs.mk`.
  `depends: mtk-mbox,mtk_tinysys_ipi,emi-mpu` — совпал со стоком.
- **`mdp_drv_mt6789`.** 14 `.c` из `mdp/BUILD.bazel` (platforms_need_secure): `mdp_mt6789.o`
  + 13 общих `cmdq_*/mdp_*.o`; defines `MET_USER_EVENT_SUPPORT CMDQ_AEE_READY CMDQ_MDP_COLOR
  MML_STASH_SUPPORT CMDQ_SECURE_PATH_SUPPORT CMDQ_LARGE_MAX_FIRSTERROR_BUFFER` (как в
  `mdp/Makefile` под mt6789; `<linux/met_drv.h>` под `CMDQ_MET_READY`, он не задан).
  **Грабля:** `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3` обязателен — в `mgk_defs.mk` волны он
  включён (как в `mgk_64_k612_defconfig`), а в стоке 305 выключен. С ним: в
  `mdp_common.c:1664` (`#if (!(IS_ENABLED(CONFIG_DEVICE_MODULES_ARM_SMMU_V3)))`) выпадал блок
  `cmdq_mdp_init_secure_id()` → 2 missing (`dmabuf_to_sec_id`, `dmabuf_to_tmem_type`, экспорт
  `mtk_sec_heap`), и `smmu_v3_enabled()` в `mdp_ioctl_ex.c:1629` (inline из `mtk-smmu-v3.h:770`)
  тянул лишний `of_find_compatible_node` → RISK (225/227). С `-U` импорты 227/227 (разбор —
  `/mnt/ssd/kernel-src/b05-misc-build/verify/mdp-risk-analysis.md`).
- `common.mk` — копия B04 + `-I$(DMP)/drivers/misc/mediatek/sda/include`;
  `mgk_defs.mk` — побайтово из B04 (конфиг 2.27).

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b05_misc/build.sh
```

Юнит `emerald-kernel-mod` (12 модулей), clang r547379, `out/.config` 2.27
(6.12.30), `stock.symvers.all`. Стенд — `/mnt/ssd/kernel-src/b05-misc-build/` (`mods/`,
`stripped/`, `verify/*.json`), выходы — `b05-misc-build/stripped/*.ko`, лог —
`/mnt/ssd/kernel-src/b05-misc-build/build-YYYYMMDD.log` (последний:
`build-20261226.log`, `BUILD_OK`, `ИТОГ: 12/12 OK`). `build.sh` после сборки сам запускает
`verify_mod.py --json` по каждому `.ko`, печатает таблицу «модуль: OK/RISK/FAIL
(имп. / kCFI / эксп. / depends)» и строку `ИТОГ: N/N OK`; полный вывод идёт в лог через `tee`.
Единственные warning — штатные modpost «Module.symvers is missing» (как во всех волнах).

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b05-misc-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

12/12 OK (10/10 подпачек 1–2 + `mcupm`, `mdp_drv_mt6789` подпачки 3; разбор RISK `mdp_drv_mt6789`
до правки — `/mnt/ssd/kernel-src/b05-misc-build/verify/mdp-risk-analysis.md`).
`vermagic` у всех собранных — локальный `6.12.30-4k-g6e872b4863d6` (как у всех волн).

## Проверка на телефоне (26.12, ~09:52, слот `_a`, 2.27, userdebug)

Прошито 26.12: `vendor_boot_a` = `797208c42224751d992a3ff97206dd0dd8c814a81fad091193f4b65999a60200`
из bootloader; `vendor_dlkm_a` = `3de0c204e3fc39f48d08faecf4006b51dc3fec0cb5de46ae36a43683bf743216`
(46 084 096 Б) из fastbootd с `resize-logical-partition vendor_dlkm_a 46084096` (раздел вырос
44 523 520 → 46 084 096; образы и скрипты — `/mnt/ssd/kernel-src/b05-misc-image/`).
Бэкап/откат B04 — `/mnt/hdd/emerald-backups/kit-20261226/` (`vendor_boot_a-b04-base.img`
`c684a11e…`, `vendor_dlkm_a-b04-base.img` `29fb5608…`, `SHASUMS.txt`, `README.txt`; откат —
`vendor_boot_a` из bootloader, `vendor_dlkm_a` из fastbootd с resize обратно 44523520).

- `boot_completed=1`, `Enforcing`, `userdebug`, `adb root`; **12/12 `Live`**, **12/12 initcall
  `returned 0`** (`hqsys_pcba`, `hqsysfs`, `irq_dbg`, `log_store`, `iorap2`, `lm3643`,
  `load_track`, `main2af`, `main3af`, `mainaf`, `mcupm`, `mdp_drv_mt6789`).
- sha256 8 `.ko` в `/vendor_dlkm/lib/modules` совпали со сборкой (`sha256sum -c` OK);
  ramdisk-модули Live, sha `vendor_boot_a` на устройстве = sha образа.
- Узлы: `/dev/{iorap_dev,mcupm,mtk_mdp,mdp_sync,MAINAF,MAIN2AF,MAIN3AF,flashlight}`,
  `/sys/class/huaqin/interface/{hw_info,misc}` (hqsysfs/hqsys_pcba), `/sys/class/flashlight_core`,
  классы `actuatordrv_main*_af`; `mdp` — probe `1f000000.mdp` defer → `mdpsys_config` 0
  (`set dma mask bit:35`, ветка SMMU-off), `MDP driver probe end`; `mcupm` — `/dev/mcupm`
  (misc 10:108), holder `fhctl` (строки «no node for reserved memory» — как в стоке B04).
- dmesg: без kCFI/Oops/BUG/hung task (5 WARNING/5 Call trace — как на B04); FATAL 0, ANR 0;
  AVC 105 (B04 98, те же классы); dropbox новых записей нет; thermal 0, батарея 100 %.
  Регрессов нет. Логи — `~/projects/emerald-build/logs/phone/2026-12-26-0952-b05-misc-test/`
  (`summary.txt` и полные `dmesg.txt`, `logcat.txt`, `module-sha-dlkm.txt`, `partitions.txt`).
- `status.tsv`: все 12 модулей → `tested`; отчёт —
  `~/projects/emerald-buildnotes/reports/task-B05-mtk-misc-wave.md`.

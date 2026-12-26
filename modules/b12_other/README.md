# b12_other — волна B12 (группа other): подпачка 1 из 3 (5 из 12 модулей) — собрана и сверена

Новая волна для batch B12 (группа `other`, 12 модулей). Каталог отдельный от старой
волны camera/platform/display: `modules/b12` занят ею и не тронут, новая волна —
`modules/b12_other`. Стенд — `/mnt/ssd/kernel-src/b12-other-build/` (`mods/`,
`stripped/`, `verify/`), лог `build-20261226.log`.

**Состав подпачки 1 (5 модулей):** **vendor_dlkm** — `libarc4` (`libarc4.ko`, dep —),
`binder_prio` (`binder_prio.ko`, dep —), `mi_wmark` (`mi_wmark.ko`, dep —);
**vendor_ramdisk** — `i2c_mt65xx` (`i2c-mt65xx.ko`, dep `pinctrl-mtk-common-v2_debug`),
`mediatek_cpufreq_hw` (`mediatek-cpufreq-hw.ko`, dep —).

**Статус: подпачка 1 из 3 (5 из 12 модулей волны B12) собрана и сверена — 5/5 OK
(`BUILD_OK`, `ИТОГ: 5/5 OK`), `.ko` разложены в дереве (`vendor_dlkm` 3,
`vendor_ramdisk` 2).** Ожидают подпачки 2–3 и сборка волнового образа; на телефон не
шито, коммитов нет.

## Состав (подпачка 1)

Источники — tanzanite 6.12: `Xiaomi_Kernel_OpenSource/lib/crypto/arc4.c` и
`MTK_kernel_device_modules/drivers/{staging/binder_prio,staging/mi_wmark,i2c/busses,cpufreq}`.
Сток для сверки — `stock-dlkm/lib/modules/{libarc4,binder_prio,mi_wmark}.ko` и
`stock-vramdisk/{i2c-mt65xx,mediatek-cpufreq-hw}.ko`.

| Модуль | Раздел | stripped .ko | размер | sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|---|
| `libarc4` | vendor_dlkm | `libarc4.ko` | 11208 | `b49382b909de787c09bfb4d615c5d85fca4800c9243dae8cd1a076405152af13` | OK: 1/1, 2/2 (0), 2/2, — |
| `binder_prio` | vendor_dlkm | `binder_prio.ko` | 19664 | `a11c7dff6e84136b4489811a382416f6c4c1be49a0e492b85333c8bc4d293497` | OK: 13/13, 7/7 (0), 0/0, — |
| `mi_wmark` | vendor_dlkm | `mi_wmark.ko` | 17048 | `0700fea1128169a49f63236d8437dc9e14213d6f6778c29723dfd8b97382628c` | OK: 14/14, 6/6 (0), 0/0, — |
| `i2c_mt65xx` | vendor_ramdisk | `i2c-mt65xx.ko` | 80840 | `7434da1440696d2a54b0cd0e7cc5121b101ec30143955c8eaf3d919173aab30a` | OK: 64/64, 33/33 (0; 1 opcode-only `dma_map_single_attrs`), 4/4, `pinctrl-mtk-common-v2_debug` |
| `mediatek_cpufreq_hw` | vendor_ramdisk | `mediatek-cpufreq-hw.ko` | 46264 | `1f0e0f8139f257c82d1e4dac9e25aa6689f4b08700c30481b01f2e3bcdaf8d00` | OK: 48/48, 24/25 (0; 1 только в стоке `ioremap_fdvfs_reg`), 4/4, — |

**5/5 OK**: импорты 100 % (CRC равны стоку), kCFI real-diff 0, экспорты совпадают,
`depends` и modinfo совпадают со стоком. `patch_exports_to_stock.py`: 0 CRC у `libarc4`,
`binder_prio`, `mi_wmark`, `mediatek_cpufreq_hw`; 4 CRC у `i2c-mt65xx`
(`mtk_i2c_clock_disable_ex`, `mtk_i2c_clock_enable_ex`, `scp_wake_release`,
`scp_wake_request`). `patch_depends_to_stock.py`: порядок совпал у всех 5.

## Файлы, mk и флаги

- `build.sh` — 5 модулей, `B=/mnt/ssd/kernel-src/b12-other-build`, лог
  `build-$(date +%Y%m%d).log`, strip в `stripped/`, `patch_exports_to_stock.py`
  (`modules/tools`) + `patch_depends_to_stock.py`, `verify_mod.py` + таблица,
  «ИТОГ: N/N OK», `BUILD_OK`; `export B12=$HERE`, `MTK_PLATFORM=mt6789`.
- `common.mk` — копия из `b11_core` с `include $(B12)/mgk_defs.mk`.
- `mgk_defs.mk` — копия `b11_core` (конфиг 2.27).
- `patch_depends_to_stock.py` — копия `b11_core`.
- `mk/{libarc4,binder_prio,mi_wmark,i2c_mt65xx,mediatek_cpufreq_hw}.mk`:
  - **`libarc4`** — 1 объект `arc4.o` (`libarc4-y := arc4.o`); `-I$(src)`;
    `CONFIG_CRYPTO_LIB_ARC4=m` в out/.config, CONFIG-веток в коде нет; экспорты 2
    (`arc4_setkey`, `arc4_crypt`), импортов нет. Источник байт-в-байт совпадает с
    `common/lib/crypto/arc4.c`.
  - **`binder_prio`** — 1 объект `binder_prio.o`; `-I$(src) -I$(srctree)`;
    **локально `-DCONFIG_BINDER_PRIO_MIDDLE=1`** (tanzanite.config: `CONFIG_BINDER_PRIO=m`,
    `CONFIG_BINDER_PRIO_MIDDLE=y`; в коде ветка добавляет 2 записи `lunch_name_tid`).
    Импорты 13 (3 tracepoint `android_vh_binder_*`, `tracepoint_probe_{register,unregister}`,
    `sched_setscheduler_nocheck`, строки), экспортов 0.
  - **`mi_wmark`** — 1 объект `mi_wmark.o`; `-I$(src)` (локальный `mi_wmark.h`);
    CONFIG-веток в коде нет (`CONFIG_MI_WMARK=m` в tanzanite.config); символы стока
    (`extra_free_kbytes*`, `min_free_kbytes_`, `watermark_scale_factor_`, `pages_low`,
    `vm_total_pages_`, `mi_wmark_{init,exit}`) совпадают.
  - **`i2c_mt65xx`** — 1 объект `i2c-mt65xx.o`; `-I$(src)
    -I$(srctree)/drivers/i2c/busses -I$(DMP)/drivers/i2c/busses`;
    `CONFIG_DEVICE_MODULES_I2C_MT65XX=1` в mgk_defs, `CONFIG_PM_SLEEP=y` из out/.config;
    `CONFIG_FPGA_EARLY_PORTING`/`CONFIG_MTK_SENTRY_MODE` не заданы. Стоковый путь указывает
    на `MTK_kernel_device_modules`; экспорты 4, depends `pinctrl-mtk-common-v2_debug`
    (`gpio_dump_regs_range` из `stock.symvers.all`).
  - **`mediatek_cpufreq_hw`** — `obj-m := mediatek-cpufreq-hw.o`, 2 объекта
    `mediatek-cpufreq-hw_{main,fdvfs}.o`; `-I$(src)`; `CONFIG_TRACE_MMIO_ACCESS=y` из
    out/.config (импорты `log_*_mmio`); `CONFIG_MTK_IRQ_MONITOR_DEBUG` не задан;
    `CONFIG_MEDIATEK_CPUFREQ_DEBUG_LITE=1` в mgk_defs. Имя модуля с дефисом
    (`mediatek-cpufreq-hw`, modinfo `name=mediatek_cpufreq_hw`), экспорты 4.
- `src/...` — снимки tanzanite 6.12 (8 файлов): XOS `lib/crypto/arc4.c`; `MTK`-модули
  `drivers/staging/binder_prio/binder_prio.c`,
  `drivers/staging/mi_wmark/{mi_wmark.c,mi_wmark.h}`,
  `drivers/i2c/busses/i2c-mt65xx.c`,
  `drivers/cpufreq/{mediatek-cpufreq-hw_main.c,mediatek-cpufreq-hw_fdvfs.c,mediatek-cpufreq-hw_fdvfs.h}`.
  Без `.o/.cmd/.ko` и Kbuild/BUILD/Kconfig.

## Грабли и риски

- **`binder_prio` — таблица `task_name[]` исправлена на стоковую 305 (риск снят).**
  В снимке tanzanite было 26 полных имён (`com.android.chrome`, `com.instagram.android`,
  `nt.tmgp.pubgmhd`, …) без `.globallauncher`; сверка по `rela.rodata` стокового `.ko`
  дала 24 суффикса в стоковом порядке: `com.miui.home`, `ndroid.systemui`,
  `surfaceflinger`, `.globallauncher`, `.android.chrome`, `facebook.katana`,
  `dts.freefiremax`, `stagram.android`, `m.facebook.lite`, `.videoplayer.ad`,
  `droid.apps.maps`, `m.facebook.orca`, `lix.mediaclient`, `yit.videoplayer`,
  `android.vending`, `napchat.android`, `m.spotify.music`, `egram.messenger`,
  `com.truecaller`, `om.whatsapp.w4b`, `com.whatsapp`, `o.android.imoim`,
  `android.youtube`, `twitter.android`. `task_name[]` в `binder_prio.c` заменена на этот
  список (24 суффикса, сток 305); остальная логика не менялась. Модуль пересобран и
  сверен: 13/13, 7/7 (0), 0/0, — OK; `.ko` 19664 Б, sha256
  `a11c7dff6e84136b4489811a382416f6c4c1be49a0e492b85333c8bc4d293497`.
- **`libarc4`** — вермаг стока `-4k` (GKI-модуль), у остальных `-perf`; verify_mod это
  не мешает.
- **`i2c_mt65xx`** — depends в стоке `pinctrl-mtk-common-v2_debug`; 4 CRC экспорта
  (`mtk_i2c_clock_{enable,disable}_ex`, `scp_wake_{request,release}`) пропатчены; kCFI
  1 opcode-only (`dma_map_single_attrs`, real-diff 0).
- **`mediatek_cpufreq_hw`** — имя модуля с дефисом; kCFI 24/25: 1 функция только в стоке
  (`ioremap_fdvfs_reg`), real-diff 0.
- **`status.tsv`** в дереве `emerald-kernel` не найден — не изменялся.
- Каталог `modules/b12` занят старой волной camera/platform/display — не трогать,
  новая волна живёт в `modules/b12_other`.

## Сборка и проверка

Стенд `/mnt/ssd/kernel-src/b12-other-build/` (`mods/`, `stripped/`, `verify/*.json`),
лог `build-20261226.log` (запись `=== 2026-12-26 14:18:55 b12_other sub1 build`,
`BUILD_OK`, `ИТОГ: 5/5 OK`). Запуск в защищённом юните `emerald-kernel-mod`
(`OOMScoreAdjust=800`, `MemoryHigh=11G`):

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b12_other/build.sh
```

`verify_mod.py` 5/5 OK; json — `verify/*.json`. Подготовка, маппинг и обоснование
флагов — `/mnt/ssd/kernel-src/b12-other-build/prep-sub1.md`.

## Следующий шаг

Подпачки 2–3 волны B12 (`other`, оставшиеся 7 модулей: `emi`, `emi_mpu`, `fshaptic_o`,
`haptic`, `mcDrvModule`, `mitee`, … — уточнить по `status.tsv` и prep), затем сборка
волнового образа и прошивка/проверка на телефоне.

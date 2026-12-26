# b11_core — волна B11 (core-kernel): подпачка 1 (5 из 12 модулей) — собрана и сверена (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12 (`MTK_kernel_device_modules`
и `Xiaomi_Kernel_OpenSource`). **Подпачка 1 (5 модулей):** **vendor_ramdisk** — `zsmalloc`
(`zsmalloc.ko`, dep —), `zram` (`zram.ko`, dep `zsmalloc`); **vendor_dlkm** — `cfg80211`
(`cfg80211.ko`, dep `rfkill`), `rfkill` (`rfkill.ko`, dep —), `arm_dsu_pmu`
(`arm_dsu_pmu.ko`, dep —). `arm_dsu_pmu` в стоке лежит в обоих разделах (обе копии
байт-в-байт идентичны), поэтому `.ko` собирается/проверяется один раз и при установке
кладётся в оба раздела. Стоковые `.ko` для сверки — `stock-vramdisk` и
`stock-dlkm/lib/modules`. Каталог `b11_core` — отдельный от старой волны camera/wlan
(`modules/b11`, стенд `/mnt/ssd/kernel-src/b11-build/`); стенд этой подпачки —
`/mnt/ssd/kernel-src/b11-core-build/` (`mods/`, `stripped/`, `verify/`).

**Статус: подпачка 1 из 12 модулей волны B11 — собрана (`BUILD_OK`, `ИТОГ: 5/5 OK`),
сверена (`verify_mod.py` 5/5 OK), лежит только в `modules/b11_core/` (untracked, не
закоммичена, в дерево/образ и на оборудование не ставится). Ожидает остальных подпачек
(2–3) и волнового образа/телефона.**

## Состав (подпачка 1)

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `zsmalloc` | vendor_ramdisk | `MTK_kernel_device_modules/mm/zsmalloc.c` (== XOS/common) | 52672 / `fb4c58a82e7d6bde139630eca22260c014c574c279b95d5a5410bc211b592512` | OK: 53/53, 28/28 (0), 12/12, — |
| `zram` | vendor_ramdisk | `MTK_kernel_device_modules/drivers/misc/mediatek/zram/{zram_drv,zcomp}.c` | 91256 / `fead9d0f8f7849c19d137202a63ecc0da60021542b858ff6ad132e7ed78f16fb` | OK: 111/111, 64/65 (0, +1 лок.), 0/0, `zsmalloc` |
| `cfg80211` | vendor_dlkm | XOS `net/wireless/` (20 объектов: 17 базовых + `of.o` + `shipped-certs.o`) | 1737296 / `5eee612570bde5932f347897860fe1102661a5001e28b0e7f1193c8aa04c5d20` | OK: 196/196, 1713/1714 (0, 12 opcode-only, 1 stock-only), 162/162, `rfkill` |
| `rfkill` | vendor_dlkm | XOS `net/rfkill/core.c` (только `core.o`) | 56496 / `07a3fa2fecc42fbbd6c8a13c0c462d6a61f173320b11aab7060bb7f892cd5a0c` | OK: 57/57, 44/44 (0), 15/15, — |
| `arm_dsu_pmu` | vendor_dlkm + vendor_ramdisk | XOS `drivers/perf/arm_dsu_pmu.c` | 31088 / `54f8b2f42a8c2e7618ca010e2ed15bffa83c8e4e9a8f4c4eb7b52f15219b76c2` | OK: 35/35, 21/21 (0), 0/0, — |

**5/5 OK**: импорты 100 % (CRC равны стоку), kCFI real-diff 0, экспорты совпадают,
`depends` и modinfo совпадают со стоком. `patch_exports_to_stock.py`: 0 CRC у `zsmalloc`,
`zram`, `arm_dsu_pmu`; у `cfg80211` — 126 CRC, у `rfkill` — 1 CRC (`rfkill_alloc`).
`patch_depends_to_stock.py`: порядок совпал у всех 5. У `zram` kCFI 64/65 — 1 локальная
функция built (`zram_add`), real-diff 0. У `cfg80211` kCFI 1713/1714 — 1 функция только в
стоке (`nl80211_get_ap_channel`), 12 opcode-only отличий хэшей (real-diff 0).

## Файлы

- `build.sh` — 5 модулей, `B=/mnt/ssd/kernel-src/b11-core-build`, лог
  `build-$(date +%Y%m%d).log`, strip в `stripped/`, `patch_exports_to_stock.py` +
  `patch_depends_to_stock.py`, `verify_mod.py` + таблица, «ИТОГ: N/N OK», `BUILD_OK`;
  `export B11=$HERE`, `MTK_PLATFORM=mt6789`.
- `common.mk` — из b10_misc (`include $(B11)/mgk_defs.mk`).
- `mgk_defs.mk` — копия b10_misc (конфиг 2.27).
- `mk/{zsmalloc,zram,cfg80211,rfkill,arm_dsu_pmu}.mk`.
- `src/...` — снимки tanzanite 6.12: `MTK_kernel_device_modules/mm/zsmalloc.c`,
  `MTK_kernel_device_modules/drivers/misc/mediatek/zram/` (4 файла), XOS
  `net/wireless/` (29 `.c`, 8 `.h`, `certs/{sforshee,wens}.hex`), XOS `net/rfkill/`
  (`core.c`, `rfkill.h`), XOS `drivers/perf/arm_dsu_pmu.c`. Без `.o/.cmd/.ko` и Kbuild.
- `patch_depends_to_stock.py` — копия из b10_misc.

## Отличия конфигурации и грабли

- **`zsmalloc`.** 1 объект `zsmalloc.c`; include `-I$(src) -I$(srctree)/mm` (BUILD.bazel);
  `CONFIG_ZSMALLOC=1` уже в mgk_defs, `ZSMALLOC_CHAIN_SIZE=8`, `COMPACTION=1` из
  `out/.config`; `ZSMALLOC_STAT`/`ZPOOL` не заданы (в стоке нет zpool/stat-веток, нет
  zpool-импортов). В стоке `__traceiter_android_vh_zs_shrinker_{adjust,bypass}` и 12
  экспортов `zs_*`. Файл байт-в-байт совпадает с `Xiaomi_Kernel_OpenSource/mm/zsmalloc.c`
  и `common/mm/zsmalloc.c`.
- **`zram`.** 2 объекта `zcomp.o zram_drv.o` (Makefile/BUILD донора), include `-I$(src)`;
  `CONFIG_ZRAM_WRITEBACK=1` уже в mgk_defs, `CONFIG_ZRAM_DEF_COMP="lzo-rle"` из
  `out/.config`; **локально `-DCONFIG_MIUI_ZRAM_MEMORY_TRACKING=1`** — в mgk_defs и
  `out/.config` его нет, а в стоке есть `pages_life_show`, `bd_stat_show`,
  `origin_pages_max_show`, `idle_stat_show`, `wb_pages_max_show`, `avg_size_show`,
  `low_compress_ratio`. `CONFIG_ZRAM_MEMORY_TRACKING`/`ZRAM_MULTI_COMP` не заданы (в
  стоке нет `block_state`/`read_block_state`). 0 экспортов, depends `zsmalloc`.
- **`cfg80211`.** 20 объектов по `net/wireless/Makefile`: 17 базовых (`core`, `sysfs`,
  `radiotap`, `util`, `reg`, `scan`, `nl80211`, `mlme`, `ibss`, `sme`, `chan`, `ethtool`,
  `mesh`, `ap`, `trace`, `ocb`, `pmsr`) + `of.o` (`CONFIG_OF=y`) + `shipped-certs.o`
  (`CONFIG_CFG80211_USE_KERNEL_REGDB_KEYS`). Свой mk **без `common.mk`** (как `mac80211` в
  b11), чтобы MTK include-пути не перехватили локальные `core.h`/`trace.h`;
  `<net/cfg80211.h>` из `$(srctree)/include`; `-I$(src)` и
  `CFLAGS_trace.o := -I$(src)`; правило генерации `shipped-certs.c` из `certs/*.hex`.
  Локально: `CONFIG_CFG80211=1`, `CONFIG_NL80211_TESTMODE=1`,
  `CONFIG_CFG80211_REQUIRE_SIGNED_REGDB=1`, `CONFIG_CFG80211_USE_KERNEL_REGDB_KEYS=1`,
  `CONFIG_CFG80211_CRDA_SUPPORT=1`, `CONFIG_CFG80211_DEFAULT_PS=1`. Не заданы (в стоке
  нет): `CFG80211_DEBUGFS` (нет `cfg80211_debugfs_rdev_add`/`wiphy_locked_debugfs_*`),
  `CFG80211_WEXT` (нет `wext_*`), `EXTRA_REGDB_KEYDIR`, `REG_CELLULAR_HINTS`.
  Стоковые импорты `verify_pkcs7_signature`/`x509_load_certificate_list`/`keyring_alloc` →
  `REQUIRE_SIGNED_REGDB`; экспорт `wiphy_read_of_freq_limits` → `of.o`. 162 экспорта,
  depends `rfkill`.
- **`rfkill`.** 1 объект `core.o` (`rfkill-y := core.o`, без `input.o`); include `-I$(src)`;
  `CONFIG_RFKILL_LEDS=1` из `out/.config` (в стоке `led_trigger_*`), `CONFIG_RFKILL_INPUT`
  не задан (в стоке нет `master_switch_mode`/`input.c`). 15 экспортов `rfkill_*`, depends —.
- **`arm_dsu_pmu`.** 1 объект `arm_dsu_pmu.c`; include `-I$(src)`; `CONFIG_ARM_DSU_PMU=1`
  в mgk_defs, `CONFIG_PERF_EVENTS=1` из `out/.config`, `CONFIG_ACPI` не задан (в стоке нет
  `acpi_*`). Стоковые копии в `stock-vramdisk` и `stock-dlkm` идентичны (`37b8e1cd…`),
  поэтому в `build.sh` `stock_dir` берёт ramdisk, а модуль собирается/проверяется один раз
  против `stock-vramdisk/arm_dsu_pmu.ko`. При установке — в оба раздела.
- `common.mk` — из b10_misc с `include $(B11)/mgk_defs.mk`; `mgk_defs.mk` — копия b10_misc
  (конфиг 2.27); `patch_depends_to_stock.py` — копия из b10_misc.
- **Статус-файл (не менялся):** в `status.tsv` у `cfg80211`, `rfkill`, `zsmalloc` неверные
  `source_path` (какие-то `drivers/net/wireless/ath/...` и `XOS/mm/zsmalloc.c`); фактические
  источники — XOS `net/wireless`, XOS `net/rfkill`, `MTK_kernel_device_modules/mm/zsmalloc.c`.

## Сборка и проверка

Стенд `/mnt/ssd/kernel-src/b11-core-build/` (`mods/`, `stripped/`, `verify/*.json`), лог
`build-20261226.log` (`BUILD_OK`, `ИТОГ: 5/5 OK`), юнит `emerald-kernel-mod` (13,3 с, пик
555,6 МБ, `MemoryHigh=11G`). Запуск:

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b11_core/build.sh
```

`verify_mod.py` 5/5 OK; `strip` в `stripped/`; `patch_exports_to_stock.py` (0 CRC у 3,
126 CRC у `cfg80211`, 1 CRC у `rfkill`); `patch_depends_to_stock.py` (порядок совпал у всех).
Подготовка и обоснование флагов — `/mnt/ssd/kernel-src/b11-core-build/prep-sub1.md`.

## Следующий шаг

Подпачки 2–3 (остальные 7 модулей волны B11), затем волновой образ и проверка на телефоне.
До этого модули никуда не ставятся.

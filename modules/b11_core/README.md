# b11_core — волна B11 (core-kernel): подпачки 1–2 (10 из 12 модулей) собраны и сверены (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12 (`MTK_kernel_device_modules`
и `Xiaomi_Kernel_OpenSource`). **Подпачка 1 (5 модулей):** **vendor_ramdisk** — `zsmalloc`
(`zsmalloc.ko`, dep —), `zram` (`zram.ko`, dep `zsmalloc`); **vendor_dlkm** — `cfg80211`
(`cfg80211.ko`, dep `rfkill`), `rfkill` (`rfkill.ko`, dep —), `arm_dsu_pmu`
(`arm_dsu_pmu.ko`, dep —). `arm_dsu_pmu` в стоке лежит в обоих разделах (обе копии
байт-в-байт идентичны), поэтому `.ko` собирается/проверяется один раз и при установке
кладётся в оба раздела. **Подпачка 2 (5 модулей, собрана и сверена):**
**vendor_ramdisk** — `8250_mtk` (`8250_mtk.ko`, dep `mtk-uart-apdma,irq-dbg`), `sec`
(`sec.ko`, dep —, также vendor_dlkm); **vendor_dlkm** — `pmsr` (`pmsr.ko`, dep
`tinysys-scmi`), `sec` (стоковые копии в обоих разделах байт-в-байт идентичны), `uload_ind`
(`uload_ind.ko`, dep `load_track`), `vdec_fmt` (`vdec-fmt.ko`, dep
`mtk-smi-dbg,mtk-cmdq-drv-ext,iommu_debug,mtk-icc-core`). Стоковые `.ko` для сверки —
`stock-vramdisk` и `stock-dlkm/lib/modules`. Каталог `b11_core` — отдельный от старой волны
camera/wlan (`modules/b11`, стенд `/mnt/ssd/kernel-src/b11-build/`); стенд этой подпачки —
`/mnt/ssd/kernel-src/b11-core-build/` (`mods/`, `stripped/`, `verify/`).

**Статус: подпачки 1+2 из 12 модулей волны B11 — собраны (`BUILD_OK`, `ИТОГ: 10/10 OK`),
сверены (`verify_mod.py` 10/10 OK). Остались модули подпачки 3: `vip_engine`,
`widevine_driver` (2 из 12). Всё лежит только в `modules/b11_core/` (не закоммичено,
в дерево/образ и на оборудование не ставится). Ожидает подпачку 3 и волновой образ/телефон.**

Раскладка при установке (волновой образ): **vendor_ramdisk** —
`{zsmalloc,zram,arm_dsu_pmu,8250_mtk,sec}.ko`; **vendor_dlkm** —
`{cfg80211,rfkill,arm_dsu_pmu,sec,pmsr,uload_ind,vdec-fmt}.ko`.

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

## Состав (подпачка 2, собрана и сверена)

| Модуль | Раздел | Источник (tanzanite 6.12) | stripped .ko / размер / sha256 | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `8250_mtk` | vendor_ramdisk | `MTK_kernel_device_modules/drivers/tty/serial/8250/{8250_mtk.c,8250_mtk.h}` | `8250_mtk.ko` / 132664 / `744e45b270c72380a27781eec028af4530df3fba694b95a782b4c2c6fe59f02f` | OK: 102/102, 81/81 (0), 47/47, `mtk-uart-apdma,irq-dbg` |
| `pmsr` | vendor_dlkm | `MTK_kernel_device_modules/drivers/misc/mediatek/pmsr/{pmsr.c,pmsr.h}` (верхний `pmsr.c`, не v2/v3/v4 и не `net/wireless/pmsr.c`) | `pmsr.ko` / 25744 / `3ae69bb631baa877591709beeda6c37b269fc1d4d6fc326b7f545b995d483aa7` | OK: 18/18, 7/7 (0), 0/0, `tinysys-scmi` |
| `sec` | vendor_dlkm + vendor_ramdisk | `MTK_kernel_device_modules/drivers/misc/mediatek/masp/asfv3/sec/*.c` (6) + `asfv3/inc/*.h` (10) | `sec.ko` / 49224 / `ce85905829175f4e1b8487cfecda593ba5ed48b76de11fbd017ef076a831924c` | OK: 40/40, 47/47 (0), 25/25, — |
| `uload_ind` | vendor_dlkm | `MTK_kernel_device_modules/drivers/misc/mediatek/performance/uload_ind/uload_ind.c` | `uload_ind.ko` / 48368 / `0ba1e1c61c191137b47def563b9a6d85379f0ebd1d9eeb38e9cf9e3aa4285e83` | OK: 39/39, 38/38 (0), 0/0, `load_track` |
| `vdec_fmt` | vendor_dlkm | `MTK_kernel_device_modules/drivers/misc/mediatek/vdec_fmt/{vdec_fmt_driver,vdec_fmt_pm,vdec_fmt_dmabuf,vdec_fmt_sync}.c` + 4 `.h` | `vdec-fmt.ko` / 110480 / `c12905929286baa7412b609ea5b8d3762580a544835a0492a0936847ec09b0c2` | OK: 120/120, 47/48 (0; 1 только в стоке `fmt_dump_addr_reg`), 0/0, `mtk-smi-dbg,mtk-cmdq-drv-ext,iommu_debug,mtk-icc-core` |

**5/5 OK**: импорты 100 % (CRC равны стоку), kCFI real-diff 0, экспорты совпадают,
`depends` и modinfo совпадают со стоком. `patch_exports_to_stock.py`: у `8250_mtk` — 11 CRC
(`mtk8250_*`), у `pmsr`, `sec`, `uload_ind`, `vdec_fmt` — 0 CRC. `patch_depends_to_stock.py`:
порядок совпал у всех 5. У `vdec-fmt` kCFI 47/48 — 1 функция только в стоке
(`fmt_dump_addr_reg`), real-diff 0; opcode-only отличий нет. `sec` — один `.ko` на два
раздела (стоковые копии `stock-vramdisk/sec.ko` и `stock-dlkm/lib/modules/sec.ko` идентичны).

## Файлы

- `build.sh` — 10 модулей (подпачки 1+2), `B=/mnt/ssd/kernel-src/b11-core-build`, лог
  `build-$(date +%Y%m%d).log`, strip в `stripped/`, `patch_exports_to_stock.py` +
  `patch_depends_to_stock.py`, `verify_mod.py` + таблица, «ИТОГ: N/N OK», `BUILD_OK`;
  `export B11=$HERE`, `MTK_PLATFORM=mt6789`.
- `common.mk` — из b10_misc (`include $(B11)/mgk_defs.mk`).
- `mgk_defs.mk` — копия b10_misc (конфиг 2.27).
- `mk/{zsmalloc,zram,cfg80211,rfkill,arm_dsu_pmu}.mk` (подпачка 1) и
  `mk/{8250_mtk,pmsr,sec,uload_ind,vdec_fmt}.mk` (подпачка 2).
- `src/...` — снимки tanzanite 6.12: `MTK_kernel_device_modules/mm/zsmalloc.c`,
  `MTK_kernel_device_modules/drivers/misc/mediatek/zram/` (4 файла), XOS
  `net/wireless/` (29 `.c`, 8 `.h`, `certs/{sforshee,wens}.hex`), XOS `net/rfkill/`
  (`core.c`, `rfkill.h`), XOS `drivers/perf/arm_dsu_pmu.c`; подпачка 2 —
  `MTK_kernel_device_modules/drivers/tty/serial/8250/` (2 файла),
  `MTK_kernel_device_modules/drivers/misc/mediatek/pmsr/` (2 файла),
  `MTK_kernel_device_modules/drivers/misc/mediatek/masp/asfv3/{sec,inc}/` (16 файлов),
  `MTK_kernel_device_modules/drivers/misc/mediatek/performance/uload_ind/` (1 файл),
  `MTK_kernel_device_modules/drivers/misc/mediatek/vdec_fmt/` (8 файлов). Без `.o/.cmd/.ko`
  и Kbuild.
- `patch_depends_to_stock.py` — копия из b10_misc.

## Отличия конфигурации и грабли (подпачка 1)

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
`build-20261226.log` (одна сборка 10 модулей, запись `=== 2026-12-26 13:48:41`,
`BUILD_OK`, `ИТОГ: 10/10 OK`). Юнит `emerald-kernel-mod`
(`MemoryHigh=11G`, `OOMScoreAdjust=800`). Запуск:

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b11_core/build.sh
```

`verify_mod.py` 10/10 OK (подпачка 1: 5/5; подпачка 2: 5/5). `strip` в `stripped/` —
10 `.ko`: `{zsmalloc,zram,cfg80211,rfkill,arm_dsu_pmu,8250_mtk,pmsr,sec,uload_ind,vdec-fmt}.ko`.
`patch_exports_to_stock.py`: 126 CRC у `cfg80211`, 1 CRC у `rfkill` (`rfkill_alloc`),
11 CRC у `8250_mtk` (`mtk8250_*`), 0 CRC у остальных 7. `patch_depends_to_stock.py`: порядок
совпал у всех 10. Подготовка и обоснование флагов —
`/mnt/ssd/kernel-src/b11-core-build/prep-sub1.md` и `prep-sub2.md`; json — `verify/*.json`.

## Подпачка 2: флаги, обоснование и грабли

- **`8250_mtk`.** В стоковом `8250_mtk.ko` строка
  `../kernel_device_modules-6.12/drivers/tty/serial/8250/8250_mtk.c` → источник из
  `MTK_kernel_device_modules` (не XOS: в XOS нет `8250_mtk.h` и MTK-веток uarthub/apdma).
  1 объект `8250_mtk.c`; `-I$(src) -I$(srctree)/drivers/tty/serial/8250
  -I$(DMP)/drivers/tty/serial/8250`; `CONFIG_DEVICE_MODULES_SERIAL_8250_MT6577=1`,
  `CONFIG_MTK_UARTHUB=1`, `CONFIG_MTK_IRQ_DBG=1` (mgk_defs), `CONFIG_SERIAL_8250_DMA=1`
  (out/.config), `CONFIG_FPGA_EARLY_PORTING` не задан. Импорты `mtk_uart_*`
  (mtk-uart-apdma) и `mt_irq_dump_status` (irq-dbg) → depends `mtk-uart-apdma,irq-dbg`;
  экспорты `uarthub_drv_callbacks_*` и `mtk8250_*` → `CONFIG_MTK_UARTHUB=1`. Относительные
  include `../../../dma/mediatek/mtk-uart-apdma.h` и
  `../../../misc/mediatek/uarthub/common/uarthub_drv_export.h` разрешились через
  `-I$(DMP)/drivers/tty/serial/8250`; `8250.h`/`../serial_base.h` — из
  `$(srctree)/drivers/tty/serial/8250`. Грабли (не сработали): если include не найдётся —
  скопировать `mtk-uart-apdma.h` и `uarthub_drv_export.h` в снимок с сохранением
  относительных путей. 102/102 имп., 81/81 kCFI, 47/47 эксп., 11 CRC-патчей экспорта.
- **`pmsr`.** В стоке нет строк путей, но набор строк/символов (`ch%d: off`,
  `ch%d: signal %u id %u montype %u (%s)`, `pause %d`, `fake %d`, `output`,
  `speed_mode %d (0: low, 1: high)`, `pmsr_droot`, `pmsr_timer`, `pmsr_scmi_data`) точно
  совпадает с верхним `drivers/misc/mediatek/pmsr/pmsr.c` (не v2/v3/v4 и не
  `net/wireless/pmsr.c`). 1 объект `pmsr.c`; `-I$(src) -I$(DMP)/drivers/misc/mediatek/tinysys_scmi`;
  `CONFIG_MTK_PMSR=1`, `CONFIG_MTK_TINYSYS_SCMI=1` (mgk_defs), `SSPM_V2` не задан (только
  SSPM_V3) → SCMI-ветка (`get_scmi_tinysys_info`, `scmi_tinysys_common_set`), depends
  `tinysys-scmi`. 18/18 имп., 7/7 kCFI, 0/0 эксп.
- **`sec`.** Стоковые `stock-vramdisk/sec.ko` и `stock-dlkm/lib/modules/sec.ko` байт-в-байт
  идентичны (50360 Б, sha256 `e806d7c4…`), поэтому `.ko` один, собирается/проверяется один
  раз против `stock-vramdisk/sec.ko`, при установке — в оба раздела. 6 объектов по
  `Makefile.sec`/`BUILD.bazel`: `sec/sec_ao.o sec/sec_boot_core.o sec/sec_lib.o sec/sec_mod.o
  sec/sec_mod_core.o sec/sec_osal.o`; `-I$(src) -I$(src)/inc`;
  `CONFIG_MTK_SECURITY_SW_SUPPORT=1` (mgk_defs), `CONFIG_SET_FS` не задан (в стоке нет
  `set_fs`-импортов). 40/40 имп., 47/47 kCFI, 25/25 эксп., depends —.
- **`uload_ind`.** Стоковая строка
  `../kernel_device_modules-6.12/drivers/misc/mediatek/performance/uload_ind/uload_ind.c`;
  1 объект `uload_ind.c`; `-I$(src)`; `CONFIG_MTK_LOAD_TRACKER=1` в mgk_defs,
  `CONFIG_CPU_FREQ=y` из out/.config, `CONFIG_MTK_LOAD_TRACKER_DEBUG` не задан; заголовки из
  `performance/include` (уже в common.mk). Импорты
  `reg_loading_tracking_sp`/`unreg_loading_tracking_sp` → depends `load_track`. 39/39 имп.,
  38/38 kCFI, 0/0 эксп.
- **`vdec_fmt`.** Стоковый файл — `stock-dlkm/vdec-fmt.ko` (имя модуля `vdec_fmt`, имя
  файла с дефисом), строки `vdec_fmt_driver.c`/`vdec_fmt_sync.c`; символы `fmt_dmabuf_*`
  (`vdec_fmt_dmabuf.c`), `fmt_clock_on/off`/`fmt_init_pm` (`vdec_fmt_pm.c`),
  `fmt_sync_*` (`vdec_fmt_sync.c`), `vdec_fmt_*` (`vdec_fmt_driver.c`) → все 4 объекта
  Makefile/BUILD.bazel; `obj-m := vdec-fmt.o`. `-I$(src)`; `CONFIG_MTK_VDEC_FMT=1` в
  mgk_defs, `CONFIG_COMPAT=y` из out/.config, `MTK_VDEC_FMT_DVT_VERIFICATION` не задан;
  include-пути уже в common.mk. depends
  `mtk-smi-dbg,mtk-cmdq-drv-ext,iommu_debug,mtk-icc-core` (импорты `mtk_smi_dbg_hang_detect`,
  `cmdq_*`/`cmdq_util_*`, `mtk_iommu_register_fault_callback`, `mtk_icc_set_bw`/`of_mtk_icc_get`).
  120/120 имп., 47/48 kCFI (1 только в стоке `fmt_dump_addr_reg`, real-diff 0), 0/0 эксп.

## Следующий шаг

Подпачка 3 — оставшиеся 2 модуля волны B11 (12 из 12): `vip_engine`, `widevine_driver`.
Затем волновой образ и проверка на телефоне. До этого модули никуда не ставятся.

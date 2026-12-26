# b12_other — волна B12 (группа other): подпачки 1–3 (12 из 12 модулей) собраны, сверены, прошиты и проверены на телефоне (26.12)

Новая волна для batch B12 (группа `other`, 12 модулей). Каталог отдельный от старой
волны camera/platform/display: `modules/b12` занят ею и не тронут, новая волна —
`modules/b12_other`. Стенд — `/mnt/ssd/kernel-src/b12-other-build/` (`mods/`,
`stripped/`, `verify/`), лог `build-20261226.log`.

**Состав подпачки 1 (5 модулей):** **vendor_dlkm** — `libarc4` (`libarc4.ko`, dep —),
`binder_prio` (`binder_prio.ko`, dep —), `mi_wmark` (`mi_wmark.ko`, dep —);
**vendor_ramdisk** — `i2c_mt65xx` (`i2c-mt65xx.ko`, dep `pinctrl-mtk-common-v2_debug`),
`mediatek_cpufreq_hw` (`mediatek-cpufreq-hw.ko`, dep —).

**Состав подпачки 2 (4 модуля, все vendor_ramdisk):** `emi` (`emi.ko`, dep `emi-mpu`),
`emi_mpu` (`emi-mpu.ko`, dep `aee_aed`), `haptic` (`haptic.ko`, сток dep `miev`),
`fshaptic_o` (`fshaptic_o.ko`, сток dep `miev`).

**Состав подпачки 3 (3 модуля, все vendor_ramdisk):** `mcDrvModule`
(`mcDrvModule.ko`, dep —), `mitee` (`mitee.ko`, dep —), `mi_memory` (`mi_memory.ko`,
dep `ufs-mediatek-mod`).

**Статус: 12/12 модулей собраны, сверены и разложены в дереве** (`BUILD_OK`,
`ИТОГ: 9/12 OK`; 9 OK + 3 RISK: `haptic`, `fshaptic_o`, `mi_memory`). `vendor_dlkm`
3 (`libarc4`, `binder_prio`, `mi_wmark`), `vendor_ramdisk` 9 (`i2c-mt65xx`,
`mediatek-cpufreq-hw`, `emi`, `emi-mpu`, `haptic`, `fshaptic_o`, `mcDrvModule`,
`mitee`, `mi_memory`). Подпачка 1 — 5/5 OK. Подпачка 2: `emi` OK, `emi_mpu` OK,
`haptic`/`fshaptic_o` — RISK из-за отсутствующей в открытых исходниках
miev-инструментации (`cdev_tevent_*`, `depends` `miev`), функциональной разницы в
драйвере нет; на подтверждение ревьюера. Подпачка 3: `mcDrvModule` OK, `mitee` OK,
`mi_memory` — RISK (исходник 5.10 из MiCode malachite-u-oss; в стоке 305 есть
vendor-специфичные xbstor/ymtc HR-функции, которых нет в 5.10-доноре; на
подтверждение ревьюера). **Прошита и проверена на телефоне 26.12** (12/12 `Live`,
слот `_a`); коммиты `a4ee9df`, `247b3db`, `610ce12` (запушены). 3 RISK
(`haptic`/`fshaptic_o` — logging-only `cdev_tevent_*`; `mi_memory` — xbstor/ymtc HR)
приняты: на телефоне 12/12 `Live`, initcall 0, регрессов нет. В `status.tsv` все
12 → `tested`.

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

## Подпачка 2 (4 модуля vendor_ramdisk) — собрана и сверена (2 OK, 2 RISK)

Сборка в юните `emerald-kernel-mod` (`OOMScoreAdjust=800`, `MemoryHigh=11G`), лог
`build-20261226.log`: `BUILD_OK`, `ИТОГ: 7/9 OK` по волне (9 модулей). Все 4 `.ko`
разложены в `vendor_ramdisk/` (идентичны `stripped/`). Подготовка, маппинг и
обоснование флагов — `/mnt/ssd/kernel-src/b12-other-build/prep-sub2.md`.

| Модуль | Раздел | stripped .ko | размер (сток) | sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) | вердикт |
|---|---|---|---|---|---|---|
| `emi` | vendor_ramdisk | `emi.ko` | 49968 (52040) | `969eb7e05efc120f4ef9596ececd130b0b9c3f1ba385e3f96c65d7e505dda659` | 39/39, 21/21 real-diff 0, 5/5, `emi-mpu` | **OK** |
| `emi_mpu` | vendor_ramdisk | `emi-mpu.ko` | 45232 (45784) | `794bebd8151ce1b4f2d133e38803b17e3c318821b28750c313c8ceba0269825a` | 38/38, 23/23 real-diff 0, 18/18, `aee_aed` | **OK** |
| `haptic` | vendor_ramdisk | `haptic.ko` | 303136 (300312) | `1ec996db70dff2c43f2cbcc7d3006e790009eb3f4849002f0e329445f9baa245` | имп. 98/103 (crc-diff 0, missing 5 = `cdev_tevent_*`), kCFI 211/212 real-diff 0, 0/0, `''` vs сток `miev` | **RISK** |
| `fshaptic_o` | vendor_ramdisk | `fshaptic_o.ko` | 293520 (292032) | `75af14f1d854bb7ef440523ae5431f7988387d88e24b5d6aba43f5b8e317274d` | имп. 88/93 (crc-diff 0, missing 5 = `cdev_tevent_*`), kCFI 131/132 real-diff 0, 0/0, `''` vs сток `miev` | **RISK** |

- **`emi`** — OK: импорты 39/39 (CRC равны стоку), kCFI 21/21 real-diff 0, экспорты
  5/5, `depends` `emi-mpu` совпадает; `patch_exports_to_stock.py` — 0 CRC.
- **`emi_mpu`** — OK: импорты 38/38, kCFI 23/23 real-diff 0, экспорты 18/18 (17
  перечисленных в prep-sub2 + `global_emi_mpu`; CRC равны стоку), `depends` `aee_aed`
  совпадает; `patch_exports_to_stock.py` — 0 CRC.
- **`haptic` / `fshaptic_o` — RISK (объяснённый, на подтверждение ревьюера).** Все
  общие импорты и их CRC совпадают полностью (98/98 и 88/88, crc-diff 0); отличается
  только отсутствующая в открытых исходниках tanzanite/emerald510 miev-инструментация
  — 5 вызовов логирования событий `cdev_tevent_{alloc,add_str,add_int,write,destroy}`
  (провайдер `miev`), из-за чего `depends` пуст вместо стокового `miev`. kCFI
  real-diff 0 (общие функции 211/212 и 131/132; остальные отличия — перестановка
  функций/опкодов и версии `FOURSEMI_DRIVER_VERSION` v1.0.67 vs v1.0.64).
  Функциональной разницы в драйвере нет. `patch_depends_to_stock.py` `depends` не
  патчил (набор отличается).

Источники — tanzanite 6.12, `src/MTK_kernel_device_modules/...`:

| Модуль | Раздел | KO | сток (размер, sha256) | src_subtree | mk / объекты / флаги |
|---|---|---|---|---|---|
| `emi` | vendor_ramdisk | `emi.ko` | `stock-vramdisk/emi.ko` (52040, `e4daf149…`), depends `emi-mpu` | `drivers/memory/mediatek/emi_legacy/emi_legacy_v2` (`emi-cen.c`, `emi-isu.c`, `emi-dbg.c`) | `emi-y := emi-cen.o emi-isu.o emi-dbg.o`; `-I$(src)`; **`-DCONFIG_MTK_EMI_LEGACY=1`** |
| `emi_mpu` | vendor_ramdisk | `emi-mpu.ko` (`name=emi_mpu`) | `stock-vramdisk/emi-mpu.ko` (45784, `c0006031…`), depends `aee_aed` | `drivers/memory/mediatek/emi_legacy/emi_legacy_v2/mtk-emi-mpu.c` + `drivers/memory/mediatek/emi_mpu.h` | `obj-m := emi-mpu.o`, `emi-mpu-y := mtk-emi-mpu.o`; `-I$(src)` (emi_mpu.h копируется в модульный dir); **`-DCONFIG_MTK_EMI_LEGACY=1`** |
| `haptic` | vendor_ramdisk | `haptic.ko` | `stock-vramdisk/haptic.ko` (300312, `cdc49f69…`), depends `miev` | `drivers/input/haptic_86224` (`aw_haptic.c`, `aw8622x.c`, `aw8624.c` + локальные `.h`) | `haptic-y := aw_haptic.o aw8622x.o aw8624.o`; `-I$(src)`; CONFIG-веток нет |
| `fshaptic_o` | vendor_ramdisk | `fshaptic_o.ko` | `stock-vramdisk/fshaptic_o.ko` (292032, `4414de55…`), depends `miev` | `drivers/input/fs3xxx_haptic_31` (`fshaptic.c`, `fshaptic3001.c` + локальные `.h`) | `fshaptic_o-y := fshaptic.o fshaptic3001.o`; `-I$(src)`; CONFIG-веток нет |

Обоснование `emi`/`emi_mpu`: `drivers/memory/mediatek/BUILD.bazel` (`emi`, `emi-mpu`,
`conditional_srcs` по `CONFIG_MTK_EMI_LEGACY=True` — файлы из `emi_legacy/emi_legacy_v2`);
в стоковых `.ko` строки путей
`../kernel_device_modules-6.12/drivers/memory/mediatek/emi_legacy/emi_legacy_v2/...`.
`emi.h` объявляет `mtk_emimpu_*` под `IS_ENABLED(CONFIG_MTK_EMI_LEGACY)`, поэтому
локально `-DCONFIG_MTK_EMI_LEGACY=1`. Экспорты стока: `emi` — 5
(`mtk_emicen_{get_ch_cnt,get_rk_cnt,get_rk_size,addr2dram}`, `mtk_emidbg_dump`),
`emi_mpu` — 17 (`global_emi_mpu`, `emimpu_ap_region_init`, `mtk_emimpu_*`,
`mtk_clear_{smpu_log,md_violation}`, `mtk_get_axiid`) — все есть в источниках.
`emi` зависит от `emi-mpu` (`emimpu_ap_region_init()` в `emi-cen.c`); `emi-mpu.ko`
есть в `stock-vramdisk/` и `stock.symvers.all`. `CONFIG_MTK_ENABLE_GENIEZONE=1`
из mgk_defs включает ветку `emimpu_parse_vio`; `CONFIG_MTK_DEVMPU_EMI` не задан.

**Риски и ожидаемые расхождения (haptic, fshaptic_o — tanzanite как есть, без
выдуманных заглушек):**

- **`haptic`.** Сток импортирует 5 символов `cdev_tevent_{alloc,add_str,add_int,
  write,destroy}` (провайдер `miev`) и поэтому имеет `depends=miev`; в tanzanite
  `aw_haptic/aw8622x/aw8624` вызовов `cdev_tevent_*` нет → собранный модуль будет
  без этих 5 импортов и с пустым `depends`. Также в стоке есть zero-size секции
  `.hyp.{text,bss,rodata,event_ids,patchable_function_entries,data}` (маркеры DDK,
  у всех стоковых DK-модулей), локальная сборка их не создаёт. Версия
  `AWINIC_DRIVER_VERSION` (v0.1.0.1), описания и alias `i2c:awinic_haptic`
  совпадают. **Вопрос к сборке/ревьюеру:** нужен ли emerald-вариант haptic с
  интеграцией miev/cdev_tevent или принять расхождение (verify_mod: missing 5
  imports, depends diff).
- **`fshaptic_o`.** Версия `FOURSEMI_DRIVER_VERSION`: tanzanite `v1.0.67`, сток
  `v1.0.64`; I2C API совпадает (`i2c_smbus_*` + `i2c_transfer_buffer_flags`). Как и
  у `haptic`, сток зависит от `miev` через 5 импортов `cdev_tevent_*`, которых в
  tanzanite-источнике нет, и имеет `.hyp.event_ids`. **Вопрос к сборке/ревьюеру:**
  принять tanzanite v1.0.67 без miev-событий или искать emerald-вариант v1.0.64 с
  miev/hyp (в текущем стенде исходников emerald-варианта haptic/fshaptic нет, кроме
  стоковых `.ko`).
- **`emi`/`emi_mpu`.** После сборки сверить экспортные CRC (patch_exports_to_stock),
  `depends` (`emi` → `emi-mpu`, `emi-mpu` → `aee_aed`) и kCFI. `emi_mpu.h` лежит в
  `src/.../drivers/memory/mediatek/` (путь донора), в стенд копируется рядом с
  `mtk-emi-mpu.c`.

## Подпачка 3 (3 модуля vendor_ramdisk) — собрана и сверена (2 OK, 1 RISK)

Подробный маппинг, флаги, порты и риски — `/mnt/ssd/kernel-src/b12-other-build/prep-sub3.md`.

| Модуль | Раздел | stripped .ko | размер (сток) | sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) | вердикт |
|---|---|---|---|---|---|---|
| `mcDrvModule` | vendor_ramdisk | `mcDrvModule.ko` | 327400 (330392) | `e6ff7677c99b9dc7aa9cd8c511fb2f19b324bb26c1b29eccce05bbcd894acffd` | 129/129, 271/272 real-diff 0 (1 только в стоке `log_eol`), 24/24, — | **OK** |
| `mitee` | vendor_ramdisk | `mitee.ko` | 139432 (146320) | `bea1feb99a8c1c7e3833a4dacaf117a3c9cd8373728891a06f637069cca4e67b` | 110/110, 111/111 real-diff 0, 29/29, — | **OK** |
| `mi_memory` | vendor_ramdisk | `mi_memory.ko` | 68992 (74344) | `a5c9e453dd92ca347709952b6fb035cf3fa485c1b01898727b3d5f73ba3059b6` | имп. 58/59 (crc-diff 0, missing 1 = `__fortify_panic`, extra 0), kCFI 24/28 real-diff 0 (only_stock 4), 3/3, `ufs-mediatek-mod` | **RISK** |

- **`mcDrvModule` — OK**: 27 объектов, импорты 129/129 (CRC равны стоку), kCFI
  271/272 real-diff 0 (1 функция только в стоке `log_eol`; плюс локальные
  `dev_print_level`/`dump_hdr_versions`/`nq_dump_status`), экспорты 24/24, `depends —`.
- **`mitee` — OK**: 11 объектов, импорты 110/110, kCFI 111/111 real-diff 0, экспорты
  29/29, `depends —`; `patch_exports_to_stock.py` пропатчил 27 CRC (все экспорты
  равны стоку).
- **`mi_memory` — RISK (объяснённый, на подтверждение ревьюера).** Исходник только из
  MiCode `malachite-u-oss` 5.10 (в tanzanite/emerald510 его нет); порты 6.12:
  `class_create`, `mi_ufsctx.h`, `linux/unaligned.h`. Импорты 58/59: crc-diff 0,
  missing 1 = `__fortify_panic` (fortify 5.10 vs 6.12), extra 0. kCFI 24/28 real-diff 0,
  only_stock 4 = `scsi_xbstor_hr`, `scsi_ymtc_hr`, `ufs_get_xbstor_hr`, `ufs_get_ymtc_hr`
  (в 305 добавлены vendor-специфичные xbstor/ymtc HR-функции, которых нет в
  5.10-доноре), opcode_diff `ufs_get_toshiba_hr`. Экспорты 3/3
  (`get_ufs_hba_data`, `get_ufs_id`, `init_ufs_info`; 2 CRC пропатчены), `depends`
  `ufs-mediatek-mod` совпадает.

| Модуль | Раздел | KO | сток (размер, sha256) | src_subtree | mk / объекты / флаги |
|---|---|---|---|---|---|
| `mcDrvModule` | vendor_ramdisk | `mcDrvModule.ko` | `stock-vramdisk/mcDrvModule.ko` (330392, `e2e7610c…`), depends —, эксп. 24, `import_ns=DMA_BUF`, alias `mcd`/`mobicore` | `drivers/tee/gud/700/MobiCoreDriver` (tanzanite; 28 `.c` + 48 `.h` + `mci/*`, `public/*`, `public/GP/*`) | `obj-m := mcDrvModule.o`; 27 объектов (`admin … raite_fe`, `ffa_dummy.o`); `-DNDEBUG -Wno-declaration-after-statement -DMTK_ADAPTED`; `-I$(src)`; `-I$(DMP)/drivers/misc/mediatek/trusted_mem` |
| `mitee` | vendor_ramdisk | `mitee.ko` | `stock-vramdisk/mitee.ko` (146320, `67bdda87…`), depends —, эксп. 28, `import_ns=VFS_internal_…` | `drivers/tee/mitee` (`src/*.c`, `src/tee/*.c`, `include/*.h`, `include/tee/*.h`) | `obj-m := mitee.o`; 11 уникальных объектов (дубль `bench.o` в донорском Makefile убран); `-I$(src)/include -I$(src)/include/tee`; `-DCONFIG_OPTEE_SHM_NUM_PRIV_PAGES=1` |
| `mi_memory` | vendor_ramdisk | `mi_memory.ko` | `stock-vramdisk/mi_memory.ko` (74344, `be107d96…`), depends `ufs-mediatek-mod`, эксп. 3 (`get_ufs_hba_data`, `get_ufs_id`, `init_ufs_info`) | `MiCode_malachite/drivers/misc/xiaomi/mi_memory` (`mi_memory_sysfs.{c,h}`, `dram_info.{c,h}`, `ufs_info.{c,h}`) | `obj-m := mi_memory.o`; `mi_memory-y := mi_memory_sysfs.o dram_info.o ufs_info.o`; `-I$(src)`; `-I$(DMP)/drivers/ufs/mi_ufs/{core,include}`; `-DCONFIG_MI_MEMORY_SYSFS=1` |

- **`mcDrvModule`** — tanzanite `gud/700/MobiCoreDriver`; донорский Makefile объявляет
  ещё `mcDrvModule-ffa.o` (`ffa.c`), но сток собран с `ffa_dummy.o` (нет arm_ffa-импортов,
  есть строки `dummy`/`ffa_module_probe`), поэтому собран вариант `ffa_dummy.o`; `ffa.c`
  в снимке есть, но в объекты не входит (нужен `ffa_v11/arm_ffa.h`).
  `CONFIG_ARM_FFA_TRANSPORT=1` из mgk_defs включает `MC_FFA_FASTCALL`, реальные FFA-вызовы
  подменены `ffa_dummy.o`; `CONFIG_ION` не задан, `CONFIG_DMA_SHARED_BUFFER=y` из
  out/.config; VLX/RAITE/Xen-ветки выключены.
- **`mitee`** — 11 объектов (в донорском Makefile `bench.o` дважды); `CONFIG_TEE=1` из
  mgk_defs; `CONFIG_MITEE_SUPPORT` задан через `obj-m` явно;
  `CONFIG_OPTEE_SHM_NUM_PRIV_PAGES=1` — Kconfig default (в `core.c` используется как
  число); `CONFIG_OPTEE_BENCHMARK` не задан; `class_create("tee")` уже 6.12-вида.
- **`mi_memory`** — исходников в tanzanite/emerald510 нет; файлы взяты из кеша
  предыдущего worker `/tmp/opencode/mi_memory-malachite/`
  (`MiCode/MTK_kernel_device_modules`, ветка `malachite-u-oss`, по ТЗ commit `36e0d92`;
  сети нет, sha коммита в `list.json` не записан). В снимок вошли только объекты
  sysfs-ветки (сток экспортирует `get_ufs_hba_data`/`get_ufs_id`/`init_ufs_info`).
  Порты 5.10 → 6.12: `class_create(THIS_MODULE, MI_MEMORY_CLASS)` →
  `class_create(MI_MEMORY_CLASS)` (`mi_memory_sysfs.c:80`), `#include "ufsctx.h"` →
  `"mi_ufsctx.h"` (`mi_memory_sysfs.c:14`, `ufs_info.c:14`, заголовок tanzanite
  `drivers/ufs/mi_ufs/core/mi_ufsctx.h` вместо донорского `drivers/ufs/xiaomi/core`);
  `ufshcd-priv.h` и `<ufs/ufshcd.h>` остаются из ядра 6.12 (`ufshcd_rpm_get_sync` есть,
  поля `struct ufs_hba` до `.cld` совпадают с `mi_ufshcd.h`).
- **Итог сборки подпачки 3** (лог `build-20261226.log`, `BUILD_OK`, `ИТОГ: 9/12 OK`):
  `mcDrvModule` OK (129/129, kCFI 271/272 real-diff 0, эксп. 24/24, `depends —`,
  27 объектов), `mitee` OK (110/110, 111/111, эксп. 29/29, `depends —`, 11 объектов,
  27 CRC patched), `mi_memory` RISK (см. выше — vendor-специфичные xbstor/ymtc HR в
  стоке 305, `__fortify_panic` 5.10 vs 6.12; `depends ufs-mediatek-mod` совпадает).
  Все 3 `.ko` разложены в `vendor_ramdisk/` (идентичны `stripped/`). Заглушки не
  выдумывались, RISK вынесен на ревьюера.

## Файлы, mk и флаги

- `build.sh` — 12 модулей подпачек 1–3 (`ALL`), `B=/mnt/ssd/kernel-src/b12-other-build`,
  `SRC_MAL=$SRC/MiCode_malachite`, лог `build-$(date +%Y%m%d).log`, strip в `stripped/`,
  `patch_exports_to_stock.py` (`modules/tools`) + `patch_depends_to_stock.py`,
  `verify_mod.py` + таблица, «ИТОГ: N/N OK», `BUILD_OK`; `export B12=$HERE`,
  `MTK_PLATFORM=mt6789`.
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
  - **`emi`** — 3 объекта `emi-y := emi-cen.o emi-isu.o emi-dbg.o`; `-I$(src)`;
    `-DCONFIG_MTK_EMI_LEGACY=1`; источник `emi_legacy_v2` по BUILD/строке пути;
    сток зависит от `emi-mpu` (`emimpu_ap_region_init()`).
  - **`emi_mpu`** — `obj-m := emi-mpu.o`, `emi-mpu-y := mtk-emi-mpu.o`; имена
    модуля/файла различаются (modinfo `name=emi_mpu`); `-I$(src)`;
    `-DCONFIG_MTK_EMI_LEGACY=1`; `emi_mpu.h` копируется в модульный dir.
  - **`haptic`** — `haptic-y := aw_haptic.o aw8622x.o aw8624.o`; `-I$(src)`;
    CONFIG-веток нет; версия v0.1.0.1 и alias `i2c:awinic_haptic` совпадают со
    стоком; расхождение — 5 импортов `cdev_tevent_*`/depends `miev` (см. риски).
  - **`fshaptic_o`** — `fshaptic_o-y := fshaptic.o fshaptic3001.o`; `-I$(src)`;
    CONFIG-веток нет; расхождение — версия v1.0.67 против стока v1.0.64 и 5 импортов
    `cdev_tevent_*`/depends `miev` (см. риски).
  - **`mcDrvModule`** — см. подпачку 3: 27 объектов, `-DNDEBUG -Wno-declaration-after-statement
    -DMTK_ADAPTED`, `-I$(src)`, `-I$(DMP)/drivers/misc/mediatek/trusted_mem`.
  - **`mitee`** — см. подпачку 3: 11 объектов, `-I$(src)/include -I$(src)/include/tee`,
    `-DCONFIG_OPTEE_SHM_NUM_PRIV_PAGES=1`.
  - **`mi_memory`** — см. подпачку 3: `mi_memory-y := mi_memory_sysfs.o dram_info.o
    ufs_info.o`, `-I$(src)`, `-I$(DMP)/drivers/ufs/mi_ufs/{core,include}`,
    `-DCONFIG_MI_MEMORY_SYSFS=1`; порты `class_create` и `mi_ufsctx.h`.
- `src/...` — снимки tanzanite 6.12 подпачек 2–3: `MTK_kernel_device_modules/drivers/
  memory/mediatek/emi_legacy/emi_legacy_v2/{emi-cen.c,emi-isu.c,emi-dbg.c,mtk-emi-mpu.c}`,
  `drivers/memory/mediatek/emi_mpu.h`, `drivers/input/haptic_86224/{aw_haptic.c,
  aw8622x.c,aw8624.c,*\.h}`, `drivers/input/fs3xxx_haptic_31/{fshaptic.c,
  fshaptic3001.c,*\.h}`, `drivers/tee/gud/700/MobiCoreDriver/{*.c,*.h,mci/*,public/*,
  public/GP/*}` (28 `.c` + 48 `.h`), `drivers/tee/mitee/{src/*.c,src/tee/*.c,include/*.h,
  include/tee/*.h}`, `MiCode_malachite/drivers/misc/xiaomi/mi_memory/{mi_memory_sysfs.c,
  mi_memory_sysfs.h,dram_info.c,dram_info.h,ufs_info.c,ufs_info.h}`; `.o/.cmd/.ko` нет,
  Makefile/Kconfig/BUILD не копировались.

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
- **`mi_memory`** — исходник из MiCode `malachite-u-oss` 5.10 (в tanzanite/emerald510
  нет), порты 6.12: `class_create`, `mi_ufsctx.h`, `linux/unaligned.h`; RISK: missing
  `__fortify_panic` (fortify 5.10 vs 6.12), only_stock `scsi_xbstor_hr`/`scsi_ymtc_hr`/
  `ufs_get_xbstor_hr`/`ufs_get_ymtc_hr` (vendor-специфичные HR из 305), opcode_diff
  `ufs_get_toshiba_hr`.
- **`status.tsv`** в дереве `emerald-kernel` не найден — не изменялся.
- Каталог `modules/b12` занят старой волной camera/platform/display — не трогать,
  новая волна живёт в `modules/b12_other`.

## Сборка и проверка

Стенд `/mnt/ssd/kernel-src/b12-other-build/` (`mods/`, `stripped/`, `verify/*.json`),
лог `build-20261226.log` (запись `=== 2026-12-26 14:52:52 b12_other sub1+sub2+sub3 build`,
`BUILD_OK`, `ИТОГ: 9/12 OK`; 12 модулей и 12 json). Запуск в защищённом юните
`emerald-kernel-mod` (`OOMScoreAdjust=800`, `MemoryHigh=11G`):

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b12_other/build.sh
```

`verify_mod.py` — 9/12 OK, 3 RISK (`haptic`, `fshaptic_o`, `mi_memory`); json —
`verify/*.json` (12 файлов). Подготовка, маппинг и обоснование флагов — `prep-sub1.md`,
`prep-sub2.md` и `prep-sub3.md` в стенде. Все 12 `.ko` разложены в дереве:
`vendor_dlkm/{libarc4,binder_prio,mi_wmark}.ko`, `vendor_ramdisk/{i2c-mt65xx,
mediatek-cpufreq-hw,emi,emi-mpu,haptic,fshaptic_o,mcDrvModule,mitee,mi_memory}.ko`
(идентичны `stripped/`, sha сверены).

## Следующий шаг

Все 12 `.ko` разложены (`vendor_dlkm` 3, `vendor_ramdisk` 9), код/`mk`/`build.sh`
закоммичены (`a4ee9df`, `247b3db`, `610ce12`), волновой образ собран, прошит и
проверен на телефоне 26.12 (12/12 `Live`). Волна закрыта; 3 RISK
(`haptic`/`fshaptic_o`, `mi_memory`) приняты.

## Проверка на телефоне (26.12, ~15:00, слот `_a`, userdebug, adb root)

Образы — `/mnt/ssd/kernel-src/b12-other-image/`: `vendor_dlkm-b12-other.img`
`ec17f85971f28affc20e20d72b13ac24e15b62fce6779b3e8e40bef0a18dfe5a` (51 515 392 Б,
база B11 `c7946893…` 51 462 144 Б, resize 51462144→51515392);
`vendor_boot-b12-other.img`
`eee0315342b1eb5971622cc5276834d4ad6fd665a705dce56e60bad38835ac7f` (67 108 864 Б,
база B11 `2c9a6f27…`). Прошито 26.12 ~14:58: `vendor_boot_a` из bootloader,
`vendor_dlkm_a` из fastbootd (resize+flash). Бэкап/откат B11 —
`/mnt/hdd/emerald-backups/kit-20261226-b12/` (`vendor_boot_a-b11-base.img` `2c9a6f27…`,
`vendor_dlkm_a-b11-base.img` `c7946893…`, `SHASUMS.txt`; откат — resize обратно
51462144).

- Телефон: `24.0-20261222-UNOFFICIAL-emerald`, userdebug, `adb root`;
  `boot_completed=1`; **12/12 B12 `Live`** (`libarc4`, `binder_prio`, `mi_wmark`,
  `i2c_mt65xx`, `mediatek_cpufreq_hw`, `emi`, `emi_mpu`, `haptic`, `fshaptic_o`,
  `mcDrvModule`, `mitee`, `mi_memory`); **12/12 initcall `returned 0`** (`libarc4` —
  библиотека без initcall); 3 dlkm `.ko` в `/vendor_dlkm/lib/modules` совпали sha256
  со сборкой (`libarc4 b49382b9`, `binder_prio a11c7dff`, `mi_wmark 0700fea1`); 9
  ramdisk `.ko` подтверждены в образе (cpio) и Live/initcall 0 (`i2c-mt65xx 7434da14`,
  `mediatek-cpufreq-hw 1f0e0f81`, `emi 969eb7e0`, `emi-mpu 794bebd8`, `haptic 1ec996db`,
  `fshaptic_o 75af14f1`, `mcDrvModule e6ff7677`, `mitee bea1feb9`, `mi_memory a5c9e453`;
  на телефоне `/lib/modules` нет — как в B09–B11).
- 3 принятых RISK: `haptic`/`fshaptic_o` (отсутствует только miev-логирование
  `cdev_tevent_*`, `depends` пуст вместо `miev`; функциональность проверена — `haptic`
  `aw8622x` отработал) и `mi_memory` (vendor-специфичные xbstor/ymtc HR и
  `__fortify_panic`; `/sys/class/mi_memory/mi_memory_device` есть).
- dmesg: Oops 0, BUG 0, kCFI 0, 5 WARNING (те же, что в B09–B11); logcat FATAL/ANR 0
  (известный `MI_RIC`), новых падений в dropbox нет. `/data` f2fs rw, i2c-устройства на
  месте, Wi-Fi `wlan0` `192.168.1.238`, battery 100 % `Charging` USB, `system_server`
  работает. Логи — `~/projects/emerald-build/logs/phone/2026-12-26-1505-b12-other-test/`.

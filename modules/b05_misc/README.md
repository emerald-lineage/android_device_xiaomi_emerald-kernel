# b05_misc — волна B05 (mtk-misc): подпачка 1, 5 модулей из исходников (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules aca9354`): `hqsys_pcba`, `hqsysfs`, `irq-dbg` (vendor_ramdisk),
`iorap2`, `lm3643` (vendor_dlkm). Стоковые `.ko` для сверки — `stock-vramdisk` и
`stock-dlkm/lib/modules`. Каталог назван `b05_misc`, а стенд —
`/mnt/ssd/kernel-src/b05-misc-build/`: `modules/b05/`, `b05-build/`, `b05-image/` заняты
прошлой волной B05 (PMIC/regulators/thermal-sensors, 25.12).

Остальные 7 модулей batch B05 (`load_track`, `log_store`, `main2af`, `main3af`, `mainaf`,
`mcupm`, `mdp_drv_mt6789`) идут следующими подпачками.

## Состав

| Модуль | Раздел | Источник (tanzanite DMP) | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `hqsys_pcba` | vendor_ramdisk | `drivers/misc/hqsysfs/hqsys_pcba.c` | 20256 / `daffcfdb81b4296fd46a29ce17b81419cbf2a2b2531ef38106e2c6e2860f5509` | OK: 11/11, 5/5 (0), 2/2, — |
| `hqsysfs` | vendor_ramdisk | `drivers/misc/hqsysfs/hqsysfs.c` | 25976 / `8f0cd3335312312fb19c1155923272854dc655af1eba81090e5daa7653b73af8` | OK: 16/16, 12/12 (0), 4/4, `hqsys_pcba` |
| `irq-dbg` | vendor_ramdisk | `drivers/misc/mediatek/sda/irq-dbg.c` | 20496 / `1f5f673e460da918e6be164a5a3dfaf840d10100b70bfa760e84dc1432c9234a` | OK: 16/16, 4/4 (0), 1/1, — |
| `iorap2` | vendor_dlkm | `drivers/misc/xiaomi/iorap2/` (8 `.c`) | 112176 / `e306f9d0feaca36079cf999fac50c3041c37b16b878511abe3dcc4b867f7e7a8` | OK: 119/119, 46/46 (0), 0/0, — |
| `lm3643` | vendor_dlkm | `drivers/misc/mediatek/flashlight/v4l2/lm3643.c` | 37704 / `31f756fdbaccb066138f483fd0901a90b34f88a73d49b004dcd78fbe57a9acb8` | OK: 34/34, 21/21 (0), 0/0, `flashlight` |

**5/5 OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(CRC пропатчены `patch_exports_to_stock.py`: `hqsys_pcba` 1 — `get_pcba_msg`,
`hqsysfs` 1 — `register_kboj_under_hqsysfs`; остальные 0), `depends` и modinfo
(`name`, `depends`, `license`, `description`, `author`) совпадают со стоком.

## Отличия конфигурации и грабли

- **Источник.** Всё из tanzanite `MTK_kernel_device_modules` (`aca9354`), в снимке `src/` —
  поддеревья `drivers/misc/hqsysfs`, `drivers/misc/xiaomi/iorap2`, `drivers/misc/mediatek/sda`,
  `drivers/misc/mediatek/flashlight/v4l2` и `include/linux/hqsysfs.h`; `build.sh` копирует их
  в shadow-стенд и кладёт `mk/<модуль>.mk` как Makefile. Исходники не правились.
- **`hqsys_pcba`, `hqsysfs`.** `<linux/hqsysfs.h>` берётся из `$DMP/include`
  (`NOSTDINC_FLAGS="-nostdinc -I$DMP/include"`), локальные заголовки — `-I$(src)`.
  `hqsysfs` зависит от `hqsys_pcba` и импортирует `get_pcba_msg` (экспорт `hqsys_pcba`).
  В `hqsys_pcba.h` есть глобальный `pcba_str[]`, но модули раздельные.
- **`iorap2`.** Композит из 8 объектов по Makefile (`launch_boost*`, `pte_hot_preread`).
  `pte_hot_preread.c` включает `<mm/swap.h>` — нужен `-I$(srctree)`, а не `-I$(srctree)/mm`
  (первая сборка упала на `'mm/swap.h' file not found`).
- **`irq-dbg`.** `obj-m := irq-dbg.o` → файл `irq-dbg.ko`, modinfo `name: irq_dbg`.
  Собирается без `CONFIG_MTK_IRQ_DBG_LEGACY` (в `mgk_defs.mk` только `CONFIG_MTK_IRQ_DBG=1`;
  импорты совпали со стоковой non-legacy веткой). Include `sched/sched.h` и
  `workqueue_internal.h` — `-I$(srctree)/kernel` из `common.mk`, плюс `sda/include`.
- **`lm3643`.** `CONFIG_MTK_FLASHLIGHT=1` и `CONFIG_MTK_FLASHLIGHT_THERMAL=1` оставлены
  (`flashlight_dev_register_by_device_id`, структура кулера); `PT`, `PT_STRICT`, `DLPT`, `PPB`
  сняты (`-U`), как у `flashlight`: иначе в код попадают `flashlight_pt_is_low` и
  `flashlight_kicker_pbm_by_device_id`, которых в стоковых импортах нет.
  `CONFIG_MTK_FLASHLIGHT_SUBPMIC=1` задан явно; `-I$(DMP)/drivers/misc/mediatek/flashlight`
  для `flashlight-core.h`. `depends: flashlight` как в стоке.
- `common.mk` — копия B04 + `-I$(DMP)/drivers/misc/mediatek/sda/include`;
  `mgk_defs.mk` — побайтово из B04 (конфиг 2.27).

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b05_misc/build.sh
```

Юнит `emerald-kernel-mod` (~6 с, пик 199 МБ), clang r547379, `out/.config` 2.27 (6.12.30),
`stock.symvers.all`. Стенд — `/mnt/ssd/kernel-src/b05-misc-build/` (`mods/`, `stripped/`),
выходы — `b05-misc-build/stripped/*.ko`, лог — `/mnt/ssd/kernel-src/b05-misc-build.log`.
Единственные warning — штатные modpost «Module.symvers is missing» (как во всех волнах).

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b05-misc-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

5/5 OK. `vermagic` у всех собранных — локальный `6.12.30-4k-g6e872b4863d6` (как у всех волн).

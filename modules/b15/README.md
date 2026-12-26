# b15 — волна B15 (группа other), 3 подпачки (12 модулей): подпачка 1 собрана и сверена (4/4 OK), не прошита

Статус: **B15 в работе — подпачка 1 (4 модуля) собрана и сверена 26.12.2026
17:01 (`4/4 OK`, `BUILD_OK`), на телефон не прошита; подпачки 2–3 пока
`source` (план ниже).**
Подпачка 1 (4/4 OK): `pinctrl_mtk_v2`, `pinctrl_mt6789`,
`pinctrl_mtk_common_v2_debug`, `reset_ti_syscon` — все `vendor_ramdisk`.
Подготовка — `/mnt/ssd/kernel-src/b15-build/prep-sub1.md`, сборка/сверка — лог
`build-20261226.log`; `.ko` сохранены в `sub1-ko/` (и лежат в `stripped/`),
json — `verify/`. Исходники — снимок tanzanite 6.12 в
`src/MTK_kernel_device_modules/...` (раскладка как в b14).
Волна B15 (batch B15, 12 модулей, группа `other`): `pinctrl_mt6789`,
`pinctrl_mtk_common_v2_debug`, `pinctrl_mtk_v2`, `reboot_mode`,
`reset_ti_syscon`, `rpmb`, `rpmb_mtk`, `rtc_mt6397`, `sec_rng`,
`snd_soc_fs1815`, `spi_mt65xx`, `syscon_reboot_mode`. Стенд —
`/mnt/ssd/kernel-src/b15-build/` (`mods/`, `stripped/`, `verify/`, `sub1-ko/`).

**Состав подпачки 1 (4 модуля, собрана 26.12.2026 17:01):** все
`vendor_ramdisk` — `pinctrl_mtk_v2` (`pinctrl-mtk-v2.ko`, dep —),
`pinctrl_mt6789` (`pinctrl-mt6789.ko`, dep `pinctrl-mtk-v2`),
`pinctrl_mtk_common_v2_debug` (`pinctrl-mtk-common-v2_debug.ko`, dep
`pinctrl-mtk-v2`), `reset_ti_syscon` (`reset-ti-syscon.ko`, dep —).

## Состав волны (план 3 подпачек)

- **Подпачка 1 (4 модуля, 4/4 OK, собрана 26.12.2026 17:01)** —
  `pinctrl_mtk_v2`, `pinctrl_mt6789`, `pinctrl_mtk_common_v2_debug`,
  `reset_ti_syscon` (все `vendor_ramdisk`).
- **Подпачка 2 (4 модуля, план — `source`)** — `reboot_mode`
  (`vendor_dlkm+vendor_ramdisk`, dep —), `syscon_reboot_mode`
  (`vendor_dlkm+vendor_ramdisk`, dep `reboot-mode`), `rtc_mt6397`
  (`vendor_ramdisk`, dep —), `sec_rng` (`vendor_ramdisk`, dep —).
- **Подпачка 3 (4 модуля, план — `source`)** — `rpmb` (`vendor_ramdisk`,
  dep —), `rpmb_mtk` (`vendor_ramdisk`, dep `mcDrvModule,ufs-mediatek-mod,rpmb`),
  `spi_mt65xx` (`vendor_ramdisk`, dep `irq-dbg`), `snd_soc_fs1815`
  (`vendor_dlkm`, dep —; источник emerald510, `build-file`).

## Подпачка 1: результаты

Сборка в юните `emerald-kernel-mod` (`OOMScoreAdjust=800`, `MemoryHigh=11G`),
лог `build-20261226.log` (запуск `=== 2026-12-26 17:01:04 b15 sub1 build`,
`ИТОГ: 4/4 OK`, `BUILD_OK`), `run-sub1.log`: unit success, 5.993 с, CPU 7.614 с,
пик памяти 337.2 МБ (swap 0). 4 json в `verify/`; `.ko` — в `sub1-ko/`.

| Модуль | Раздел | stripped .ko | размер (сток) | sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|---|
| `pinctrl_mtk_v2` | vendor_ramdisk | `pinctrl-mtk-v2.ko` | 110128 (112216) | `616a1bf109613da01eee310c23728239d4fa0527de3683134e12bf3951950579` | OK: 64/64, 102/102 real-diff 0 (1 opcode_diff `irq_domain_add_linear`), 39/39, — |
| `pinctrl_mt6789` | vendor_ramdisk | `pinctrl-mt6789.ko` | 108424 (108536) | `6573b4ce4860442e109e54722b93e6c90e86816e9fb4cd74778c8a7d933262ee` | OK: 8/8, 1/1 real-diff 0, 0/0, `pinctrl-mtk-v2` |
| `pinctrl_mtk_common_v2_debug` | vendor_ramdisk | `pinctrl-mtk-common-v2_debug.ko` | 28920 (29304) | `add6334fbc4ceb0a9ef66ab215ab28ebbe344ffb12ff308c3037827204b1df69` | OK: 29/29, 10/10 real-diff 0 (1 opcode_diff `mtk_gpio_find_mtk_pinctrl_dev`), 3/3, `pinctrl-mtk-v2` |
| `reset_ti_syscon` | vendor_ramdisk | `reset-ti-syscon.ko` | 17216 (17408) | `fbe381e8d0e0d58d4f3846a3bec5aba476139e8015ee2999dfb6c7c3b4c60913` | OK: 13/13, 7/7 real-diff 0, 0/0, — |

**4/4 OK:** импорты 100 % (CRC равны стоку), kCFI real-diff 0, экспорты
совпадают (39/39, 0/0, 3/3, 0/0), `depends` и modinfo совпадают со стоком.
`patch_exports_to_stock.py`: 37 CRC у `pinctrl-mtk-v2`, 0 у остальных 3.
`patch_depends_to_stock.py`: порядок совпал у всех 4 (у `pinctrl-mt6789` и
`pinctrl-mtk-common-v2_debug` — `pinctrl-mtk-v2`). В дерево `.ko` пока не
раскладывались, на телефон не прошивались.

Флаги/маппинг (подробно — `prep-sub1.md`): `pinctrl_mtk_v2` — 3 объекта
(`mtk-eint.o pinctrl-mtk-common-v2.o pinctrl-paris.o`),
`-DCONFIG_DEVICE_MODULES_EINT_MTK=1`, `-I$(src)
-I$(srctree)/drivers/pinctrl/mediatek`, `CONFIG_DEBUG_FS=y` (out/.config);
`pinctrl_mt6789` — 1 объект, те же `-D`/`-I`, `CONFIG_PINCTRL_MT6789=1`
(mgk_defs); `pinctrl_mtk_common_v2_debug` — 1 объект, те же `-D`/`-I`,
`CONFIG_PROC_FS=y` (out/.config); `reset_ti_syscon` — `-I$(src)`,
`CONFIG_DEVICE_MODULES_RESET_TI_SYSCON=1` (mgk_defs), взят MTK-вариант
`reset-ti-syscon.c` (`status.tsv` указывает `Xiaomi_Kernel_OpenSource/...` —
расхождение, `status.tsv` не правился).

## Статус в status.tsv

`/mnt/ssd/kernel-src/mod-kit/status.tsv` при сборке не изменялся; 4 модуля
подпачки 1 отмечены `verified`. Всего: 367 `tested`, 4 `verified`, 5 `built`,
12 `source`, 10 `closed`.

## Дальше

Подпачки 2–3 (8 модулей) — сборка/сверка по образцу B14, затем раскладка в
дерево, ревью `commit`/`install`, тестовые образы `b15-image/`, прошивка и
проверка на телефоне.

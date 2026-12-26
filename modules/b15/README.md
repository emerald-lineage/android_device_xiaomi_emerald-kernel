# b15 — волна B15 (группа other), 3 подпачки (12 модулей): подпачки 1–2 собраны и сверены (8/8 OK), не прошиты

Статус: **B15 в работе — подпачки 1–2 (8 модулей) собраны и сверены 26.12.2026
(17:01 и 17:10, `4/4 OK` + `4/4 OK` = `8/8 OK`, `BUILD_OK`), `.ko` разложены в
дерево, на телефон не прошиты; подпачка 3 пока `source` (план ниже).**
Подпачка 1 (4/4 OK): `pinctrl_mtk_v2`, `pinctrl_mt6789`,
`pinctrl_mtk_common_v2_debug`, `reset_ti_syscon` — все `vendor_ramdisk`.
Подпачка 2 (4/4 OK): `reboot_mode`, `syscon_reboot_mode` (оба
`vendor_dlkm+vendor_ramdisk`), `rtc_mt6397`, `sec_rng` (`vendor_ramdisk`).
Подготовка — `/mnt/ssd/kernel-src/b15-build/prep-sub1.md` и `prep-sub2.md`,
сборка/сверка — лог `build-20261226.log`; `.ko` сохранены в `sub1-ko/` и
`sub2-ko/` (и лежат в `stripped/`), json — `verify/`. Исходники — снимок
tanzanite 6.12 в `src/MTK_kernel_device_modules/...` (раскладка как в b14) и
`src/Xiaomi_Kernel_OpenSource/...` (подпачка 2).
Волна B15 (batch B15, 12 модулей, группа `other`): `pinctrl_mt6789`,
`pinctrl_mtk_common_v2_debug`, `pinctrl_mtk_v2`, `reboot_mode`,
`reset_ti_syscon`, `rpmb`, `rpmb_mtk`, `rtc_mt6397`, `sec_rng`,
`snd_soc_fs1815`, `spi_mt65xx`, `syscon_reboot_mode`. Стенд —
`/mnt/ssd/kernel-src/b15-build/` (`mods/`, `stripped/`, `verify/`, `sub1-ko/`, `sub2-ko/`).

**Состав подпачки 1 (4 модуля, собрана 26.12.2026 17:01):** все
`vendor_ramdisk` — `pinctrl_mtk_v2` (`pinctrl-mtk-v2.ko`, dep —),
`pinctrl_mt6789` (`pinctrl-mt6789.ko`, dep `pinctrl-mtk-v2`),
`pinctrl_mtk_common_v2_debug` (`pinctrl-mtk-common-v2_debug.ko`, dep
`pinctrl-mtk-v2`), `reset_ti_syscon` (`reset-ti-syscon.ko`, dep —).

## Состав волны (план 3 подпачек)

- **Подпачка 1 (4 модуля, 4/4 OK, собрана 26.12.2026 17:01)** —
  `pinctrl_mtk_v2`, `pinctrl_mt6789`, `pinctrl_mtk_common_v2_debug`,
  `reset_ti_syscon` (все `vendor_ramdisk`).
- **Подпачка 2 (4 модуля, 4/4 OK, собрана 26.12.2026 17:10)** —
  `reboot_mode` (`vendor_dlkm+vendor_ramdisk`, dep —),
  `syscon_reboot_mode` (`vendor_dlkm+vendor_ramdisk`, dep `reboot-mode`),
  `rtc_mt6397` (`vendor_ramdisk`, dep —), `sec_rng` (`vendor_ramdisk`, dep —).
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
`pinctrl-mtk-common-v2_debug` — `pinctrl-mtk-v2`). `.ko` разложены в дерево:
`vendor_ramdisk/` (4 файла; sha256 совпали с `sub1-ko/`), на телефон не
прошивались, тестовые образы не делались.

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

## Подпачка 2: результаты

Сборка в юните `emerald-kernel-mod` (`OOMScoreAdjust=800`, `MemoryHigh=11G`),
лог `build-20261226.log` (запуск `=== 2026-12-26 17:10:10 b15 sub2 build`,
`ИТОГ: 4/4 OK`, `BUILD_OK`), `run-sub2.log`: unit success, 5.892 с, CPU 6.379 с,
пик памяти 87.9 МБ (swap 0). 4 json в `verify/`; `.ko` — в `sub2-ko/`.
Исправлений сборки не потребовалось — собралось с первого запуска.

| Модуль | Раздел | stripped .ko | размер (сток) | sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|---|
| `reboot_mode` | vendor_dlkm+vendor_ramdisk | `reboot-mode.ko` | 17120 (18304) | `6601b32ad8cf05db817fb4729b038e62220c321b7d99f6261076c8cb71965967` | OK: 16/16, 7/7 real-diff 0, 5/5, — |
| `syscon_reboot_mode` | vendor_dlkm+vendor_ramdisk | `syscon-reboot-mode.ko` | 14904 (15688) | `45339d6a578d51592d57dd4fc8fde427dd39645b1d984735b10a9b513e5c98e7` | OK: 9/9, 4/4 real-diff 0, 0/0, `reboot-mode` |
| `rtc_mt6397` | vendor_ramdisk | `rtc-mt6397.ko` | 54784 (54448) | `3b120975121988401302b298ec3a86ef3a7d7e9a6bcf5a58ce4a086162315b66` | OK: 61/61, 28/28 real-diff 0, 0/0, — |
| `sec_rng` | vendor_ramdisk | `sec-rng.ko` | 18568 (18744) | `af1b23260b73e7c1ffa27f0309498833c9a018e46f833d0e1230eb7039d76ffe` | OK: 19/19, 6/6 real-diff 0, 0/0, — |

**4/4 OK:** импорты 100 % (CRC равны стоку), kCFI real-diff 0, экспорты
совпадают (5/5, 0/0, 0/0, 0/0), `depends` и modinfo совпадают со стоком.
`patch_exports_to_stock.py`: 4 CRC у `reboot-mode` (`devm_reboot_mode_register`
`0x8d1bb2f8 → 0x17956f05`, `devm_reboot_mode_unregister` `0x4a08f195 → 0xe5818917`,
`reboot_mode_register`/`reboot_mode_unregister` `0xa82a70b6 → 0xce955f4b`),
0 у остальных 3. `patch_depends_to_stock.py`: порядок совпал у всех 4
(`syscon-reboot-mode` — `reboot-mode`).

Флаги/маппинг (подробно — `prep-sub2.md`): `reboot_mode` — 1 объект
(`reboot-mode.o`), `-I$(src)`, заголовок `<linux/reboot-mode.h>` из common
(идентичен Xiaomi), `Xiaomi_Kernel_OpenSource/drivers/power/reset/reboot-mode.c`;
`syscon_reboot_mode` — 1 объект, `-I$(src)`,
`-DCONFIG_SYSCON_REBOOT_MODE=1` (mgk_defs), `Xiaomi_Kernel_OpenSource/drivers/
power/reset/syscon-reboot-mode.c`; `rtc_mt6397` — 1 объект, `-I$(src)`,
`SUPPORT_PWR_OFF_ALARM`/`SUPPORT_EOSC_CALI` из `$(DMP)/include/linux/mfd/mt6397/rtc.h`,
`CONFIG_PM_SLEEP=y`, `CONFIG_PM=y`, `CONFIG_PROC_FS`,
`CONFIG_DEVICE_MODULES_RTC_DRV_MT6397=1` (mgk_defs), взят MTK-вариант
`rtc-mt6397.c` (`status.tsv` указывает `Xiaomi_Kernel_OpenSource/...` —
расхождение, `status.tsv` не правился); `sec_rng` — 1 объект, `-I$(src)`,
`CONFIG_ARM64=y`, `CONFIG_PROC_FS=y`, `CONFIG_HW_RANDOM_SECURE=1` (mgk_defs),
`MTK_kernel_device_modules/drivers/char/hw_random/sec-rng.c`.

Раскладка в дерево (sha256 совпали с `sub2-ko/`): `vendor_ramdisk/` — 4 файла
(`reboot-mode.ko`, `syscon-reboot-mode.ko`, `rtc-mt6397.ko`, `sec-rng.ko`);
`vendor_dlkm/` — 2 файла (`reboot-mode.ko`, `syscon-reboot-mode.ko`; стоки в
обоих разделах побайтно идентичны). На телефон не прошивались, тестовые образы
не делались.

## Статус в status.tsv

`/mnt/ssd/kernel-src/mod-kit/status.tsv` при сборке не изменялся; 8 модулей
подпачек 1–2 отмечены `verified`. Всего: 367 `tested`, 8 `verified`, 5 `built`,
8 `source`, 10 `closed`.

## Дальше

Подпачка 3 (4 модуля: `rpmb`, `rpmb_mtk`, `spi_mt65xx`, `snd_soc_fs1815`) —
сборка/сверка по образцу B14, затем раскладка в дерево, ревью
`commit`/`install`, тестовые образы `b15-image/`, прошивка и проверка на
телефоне.

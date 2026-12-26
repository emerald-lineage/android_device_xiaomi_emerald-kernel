# b15 — волна B15 (группа other), 3 подпачки (12 модулей): 12/12 `tested` (собраны, сверены, прошиты и проверены на телефоне)

Статус: **B15 — 12/12 `tested` (собраны и сверены 26.12.2026, прошиты и
проверены на телефоне 26.12.2026 17:42–17:45; PASS, регрессий нет).**
Подпачки 1–3 (12 модулей) собраны 26.12.2026
(17:01, 17:10 и 17:26; подпачка 3 пересобрана 17:34 после включения
`-DFTS_TS_ADD`; `4/4 OK` + `4/4 OK` + `3/4 OK` (+1 RISK, принят) =
`11/12 OK`), `.ko` разложены в дерево (`vendor_ramdisk/` 11 файлов,
`vendor_dlkm/` 3 файла), прошиты (`b15-image/`) и проверены на телефоне
(12/12 `Live`, 12/12 sha256 MATCH).**
Подпачка 1 (4/4 OK): `pinctrl_mtk_v2`, `pinctrl_mt6789`,
`pinctrl_mtk_common_v2_debug`, `reset_ti_syscon` — все `vendor_ramdisk`.
Подпачка 2 (4/4 OK): `reboot_mode`, `syscon_reboot_mode` (оба
`vendor_dlkm+vendor_ramdisk`), `rtc_mt6397`, `sec_rng` (`vendor_ramdisk`).
Подпачка 3 (3/4 OK + 1 RISK): `rpmb` (`OK`), `rpmb_mtk` (`OK`),
`spi_mt65xx` (`RISK`: имп. 74/76, missing 2 `desc_to_gpio`,
`devm_gpio_request`, crc-diff 0, extra 0 — сток собран с двумя legacy
gpiolib вызовами, у нас gpiod consumer API; `-DFTS_TS_ADD` включён, probe
проходит; принят к ревьюеру),
`snd_soc_fs1815` (`OK`, адаптация под 6.12 и правка prototype в `fsm_i2c.c`).
Подготовка — `/mnt/ssd/kernel-src/b15-build/prep-sub1.md`, `prep-sub2.md` и
`prep-sub3.md`, сборка/сверка — лог `build-20261226.log`; `.ko` сохранены в
`sub1-ko/`, `sub2-ko/` и `sub3-ko/` (и лежат в `stripped/`), json — `verify/`.
Исходники — снимок tanzanite 6.12 в `src/MTK_kernel_device_modules/...`,
`src/Xiaomi_Kernel_OpenSource/...` (подпачка 2) и
`src/emerald510/kernel/sound/soc/codecs/fs1815/` (подпачка 3).
Волна B15 (batch B15, 12 модулей, группа `other`): `pinctrl_mt6789`,
`pinctrl_mtk_common_v2_debug`, `pinctrl_mtk_v2`, `reboot_mode`,
`reset_ti_syscon`, `rpmb`, `rpmb_mtk`, `rtc_mt6397`, `sec_rng`,
`snd_soc_fs1815`, `spi_mt65xx`, `syscon_reboot_mode`. Стенд —
`/mnt/ssd/kernel-src/b15-build/` (`mods/`, `stripped/`, `verify/`, `sub1-ko/`, `sub2-ko/`, `sub3-ko/`).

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
- **Подпачка 3 (4 модуля, 3/4 OK + 1 RISK, собрана 17:26, пересобрана 17:34 с `-DFTS_TS_ADD`)** —
  `rpmb` (`vendor_ramdisk`, dep —, OK), `rpmb_mtk` (`vendor_ramdisk`, dep
  `mcDrvModule,ufs-mediatek-mod,rpmb`, OK), `spi_mt65xx` (`vendor_ramdisk`, dep
  `irq-dbg`, RISK по импортам, принят к ревьюеру), `snd_soc_fs1815`
  (`vendor_dlkm`, dep —, OK; источник emerald510, адаптирован под 6.12).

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

## Подпачка 3: результаты

Сборка в юните `emerald-kernel-mod` (`OOMScoreAdjust=800`, `MemoryHigh=11G`),
лог `build-20261226.log` (пересборка после включения `-DFTS_TS_ADD`: запуск
`=== 2026-12-26 17:34:35 b15 sub3 build`, 17:26 — первый прогон; `ИТОГ: 3/4 OK`,
`BUILD_OK`; у `spi_mt65xx` вердикт `RISK`), `run-sub3.log`: unit success,
6.017 с, CPU 8.059 с, пик памяти 200.8 МБ (swap 0). 4 json в
`verify/`; `.ko` — в `sub3-ko/`. Первый прогон 26.12 упал на `snd_soc_fs1815`
(`fsm_i2c.c:32:20`/`:37:22`, `-Werror,-Wstrict-prototypes`), исправлено
`fsm_mutex_lock/unlock` → `(void)` (подробно — `prep-sub3.md`).

| Модуль | Раздел | stripped .ko | размер (сток) | sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|---|
| `rpmb` | vendor_ramdisk | `rpmb.ko` | 28104 (28592) | `5f81bb704d26bf3deafe43452ae3873bda210c5af6d50540ebc8cdfe9d678dc8` | OK: 25/25, 18/18 real-diff 0, 12/12, — |
| `rpmb_mtk` | vendor_ramdisk | `rpmb-mtk.ko` | 89696 (92488) | `d86871e45538166829e7ba96e8adf23d05fa60cff2e8936a70313fd2af9820cc` | OK: 74/74, 25/26 real-diff 0, 2/2, `mcDrvModule,ufs-mediatek-mod,rpmb` |
| `spi_mt65xx` | vendor_ramdisk | `spi-mt65xx.ko` | 69584 (71016) | `23a0bf11e82488f3b37cb917eaf7a1468c48b8948f1889dcf75fdc778ad3d9e9` | **RISK:** имп. 74/76 (crc-diff 0, missing 2 `desc_to_gpio`, `devm_gpio_request`, extra 0), kCFI 35/35 real-diff 0, эксп. 3/3, `irq-dbg` |
| `snd_soc_fs1815` | vendor_dlkm | `snd-soc-fs1815.ko` | 97304 (107080) | `76203f39c386f55f0bc1ef250d5f8c064b1c004896c5ee7322407324fd0cf035` | OK: 59/59, 111/111 real-diff 0, 8/8, — |

**3/4 OK + 1 RISK.** `rpmb`, `rpmb_mtk`, `snd_soc_fs1815` — импорты 100 %
(CRC равны стоку), kCFI real-diff 0, экспорты совпадают, `depends` и modinfo
совпадают со стоком. `patch_exports_to_stock.py`: 11 CRC у `rpmb`, 1
(`mmc_rpmb_register`) у `rpmb-mtk`, 3 у `spi-mt65xx`, 4 у `snd-soc-fs1815`.
`patch_depends_to_stock.py`: у `rpmb_mtk` порядок переставлен
`ufs-mediatek-mod,rpmb,mcDrvModule` → `mcDrvModule,ufs-mediatek-mod,rpmb`
(совпал со стоком), у остальных 3 порядок совпал (`spi-mt65xx` — `irq-dbg`).

**Пересборка `spi_mt65xx` (17:34):** в `mk/spi_mt65xx.mk` добавлен
`-DFTS_TS_ADD`. Причина: в DT emerald `/soc/spi1@11010000` имеет
`mediatek,pad-select = <0 1>`, `cs-gpios` нет; без FTS_TS_ADD
`ctrl->num_chipselect = mdata->pad_num` не выполняется (строки 1869-1871),
`num_chipselect` = 0 → probe возвращает `-EINVAL` на `pad_num != num_chipselect`
(1973-1977); проверка `!cs_gpiods && num_chipselect > 1` — под
`#ifndef FTS_TS_ADD` (1980-1985). Теперь `num_chipselect = pad_num`, probe
проходит. Остальные 3 `.ko` не изменились (sha256 те же).

**RISK `spi_mt65xx`:** в стоке 2 лишних импорта (`desc_to_gpio`,
`devm_gpio_request`), которых нет в нашем `.ko` (crc-diff 0, extra 0; kCFI
35/35 real-diff 0, эксп. 3/3). Объяснение: сток собран с двумя legacy
gpiolib вызовами (`cs_gpios`), в исходнике tanzanite этих символов нет ни в
MTK-, ни в XOS-варианте; наш модуль использует gpiod consumer API
(`cs_gpiods`). Лишние импорты стока в нашем `.ko` не нужны, их отсутствие
поведение не меняет. RISK принят для ревьюера; подтверждение — на аудите.

**`snd_soc_fs1815`:** имя `.ko` — `snd-soc-fs1815.ko` (как в стоке),
раздел `vendor_dlkm`; снимок emerald510 (`v4.0.9-a`), адаптирован под 6.12 и
исправлен prototype в `fsm_i2c.c` (`fsm_mutex_lock/unlock` → `(void)`),
подробно — `prep-sub3.md`. `.ko` подпачки 3 разложены в дерево:
`vendor_ramdisk/` 3 файла (`rpmb.ko`, `rpmb-mtk.ko`, `spi-mt65xx.ko`) +
`vendor_dlkm/` 1 файл (`snd-soc-fs1815.ko`); всего в дереве по B15 — 11
ramdisk и 3 dlkm.

## Прошивка и проверка на телефоне (26.12.2026, PASS)

Образы `/mnt/ssd/kernel-src/b15-image/` (база — установленный B14, снят с
телефона; `README.txt`, `notes.md`, `images.sha256`, `build.log`, `flash.log`):
- `vendor_boot-b15.img` — `8460f1491f11032ea2d56cd665ce25c7a3e8e74fa00704049097b09f7e52ac56`
  (67 108 864 Б; 11 ramdisk-модулей: `pinctrl-mtk-v2`, `pinctrl-mt6789`,
  `pinctrl-mtk-common-v2_debug`, `reset-ti-syscon`, `reboot-mode`,
  `syscon-reboot-mode`, `rtc-mt6397`, `sec-rng`, `rpmb`, `rpmb-mtk`,
  `spi-mt65xx`).
- `vendor_dlkm-b15.img` — `cba7ef4ff23d822c9b27022814e2848dc2e09312ccdbd3ffbbf454bd95c0842e`
  (53 395 456 Б; 3 dlkm-модуля: `reboot-mode`, `syscon-reboot-mode`,
  `snd-soc-fs1815`). Партиция 53 260 288 → **53 395 456**, resize
  `fastboot resize-logical-partition vendor_dlkm_a 53395456`.
- Бэкап/откат B14 — `/mnt/hdd/emerald-backups/kit-20261226-b15/`
  (`vendor_boot_a-b14-base.img` `9e77eb0f…`, `vendor_dlkm_a-b14-base.img`
  `aa9c422d…`, `SHASUMS.txt`; откат + resize обратно 53 260 288).
- Прошивка 26.12 ~17:41, слот `_a`: `vendor_boot_a` из bootloader
  (`fastboot flash vendor_boot_a`), `vendor_dlkm_a` из fastbootd (resize +
  `fastboot flash vendor_dlkm_a`); boot 17:42. Проверка — 17:44–17:45, build
  2.27, userdebug, adb root.

Проверка (`~/projects/emerald-build/logs/phone/2026-12-26-1745-b15-test/`,
`summary.txt`):
- **12/12 `Live`**, **12/12 sha256 MATCH**: 3 dlkm `.ko` на
  `/vendor_dlkm/lib/modules/*.ko` против `b15-build/all-ko` — 3/3; 11 ramdisk
  `.ko` — из `vendor_boot_a` (read-only dd, sha `8460f149…`) — 11/11.
- **initcall:** 10/12 `returned 0` (`rpmb`, `sec_rng`, `pinctrl_mt6789`,
  `pinctrl_mtk_common_v2_debug`, `rtc_mt6397`, `spi_mt65xx`, `rpmb_mtk`,
  `reset_ti_syscon`, `syscon_reboot_mode`, `snd_soc_fs1815`); `pinctrl_mtk_v2`
  (библиотека, refcnt 27) и `reboot_mode` (библиотека, refcnt 1, holder
  `syscon_reboot_mode`) — без initcall, загружены/Live; ошибок dmesg 0.
- dmesg: Oops=0, BUG=0, kCFI=0, panic=0, hung task=0, WARNING=5 / Call
  trace=5 — тот же набор, что B13/B14; новых ошибок от B15 нет. logcat:
  FATAL EXCEPTION=0, ANR=0; dropbox: новых падений/ANR нет; crashbuf: `MI_RIC`
  SIGABRT — pre-existing (как в B14).
- **Регрессии:** 48/48 prev-модулей `Live` (B14/B13/B12/B11 — по 12/12).
- Функционально: **SPI (RISK `spi_mt65xx`)** — `spi_mt65xx` Live (refcnt 1,
  holder `xiaomi_spi_tee`), 6 `spi_master` `spi0..spi5` probe `returned 0`,
  ошибок `pad_num does not match`/`cs_gpiods`/`spi.*fail` = 0; **touch (FTS на
  spi1)** — `[FTS_TS] probe success` (V4.1 20230424, SPI-2 BUS), fw upgrade OK,
  `input4/input5` (`fts_ts`/`fts_ts,pen`, `/dev/input/event3,event4`), dumpsys
  input видит TOUCH_SCREEN/TOUCH_MT и Raw Touch Axis; **rpmb/rpmb_mtk** —
  initcall 0/0, `[rpmb] rpmb_init start/end`, `/dev/rpmb0`,
  `/sys/class/rpmb`, refcnt `rpmb`=2, `rpmb_mtk`=1, TEEService rpmb state
  0x16; **pinctrl** — `pinctrl_mt6789` probe 0 (10005000.pinctrl, eint 160
  pins), `pinctrl_mtk_common_v2_debug` initcall 0, `pinctrl_mtk_v2` Live
  refcnt 27, `reset_ti_syscon` initcall 0 refcnt 4; **rtc** — `mt6397-rtc`
  зарегистрирован как `rtc0` (`/dev/rtc0`, `since_epoch` идёт); **audio** —
  `snd_soc_fs1815` initcall 0 (21 мс), card0 `mt6789-mt6366`; **reboot** —
  `syscon_reboot_mode` initcall 0, probe `10007000.watchdog:reboot-mode`
  `returned 0`; **sec_rng** — initcall 0, probe `hwrng` 0, `/dev/hw_random`,
  `rng_current=hwrng`.
- Базовое: `/data` f2fs rw, `wlan0` UP, battery 100 %, 3 камеры
  (`/dev/video0/1/2`), `system_server`/`surfaceflinger` OK, zram/swap активен,
  thermal status 0. Итог: **B15 PASS, 12/12 `tested`**.

RISK `spi_mt65xx` (2 лишних импорта стока `desc_to_gpio`/`devm_gpio_request`,
crc-diff 0, extra 0 — поведение не меняет, у нас gpiod API) и `-DFTS_TS_ADD`
**приняты**: на телефоне spi0..spi5 probe OK, FTS-тач работает;
подтверждение — на аудите.

## Статус в status.tsv

`/mnt/ssd/kernel-src/mod-kit/status.tsv`: все 12 модулей B15 — `tested`.
Всего: **379 `tested`, 0 `verified`, 5 `built`, 4 `source`, 10 `closed`**.

## Дальше

B15 закрыта (12/12 `tested`). Следующий — batch **B16** (4 модуля, группа
`other`, все `source`): `system_heap`, `teeperf`, `timer_mediatek`,
`xiaomi_spi_tee`; затем 5 `built` с batch `-` (`gt9916`, Mali trio,
`mtk_peak_power_budget` — ждут волны/телефона). Каталог `modules/b16` и
стенд `b16-build` ещё не созданы.

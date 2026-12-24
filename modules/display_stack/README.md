# display_stack — display-стек 6.12 из исходников tanzanite (P2, B130)

Замена закрытых модулей display-стека emerald 305 сборкой из открытых исходников
tanzanite-w-oss (`MTK_kernel_device_modules aca9354`, `Xiaomi_Kernel_OpenSource 69291b3`),
единым комплектом: 9 модулей + 8 панелей в `vendor_ramdisk/`, 2 модуля в `vendor_dlkm/`.

## Что здесь

- `src/` — снимок использованных исходников tanzanite (пути сохранены относительно
  `MTK_kernel_device_modules/` и `Xiaomi_Kernel_OpenSource/`): `drivers/gpu/drm/mediatek/mediatek_v2`
  (v1: `mediatek_drm_v1` + `mi_disp/*`, родительские заголовки, `mtk_panel_ext.c`, `mtk_disp_notify.c`,
  `mtk_disp_sec.c`), `drivers/leds`, `drivers/pwm`, `drivers/clk/mediatek`, `drivers/misc/mediatek/sda`,
  `drivers/thermal/mediatek`, `drivers/gpu/drm/panel` (6 альтернативных панелей + `include/`),
  `Xiaomi_Kernel_OpenSource/drivers/gpu/drm/display`. Панели `n6-41/42` — в `modules/panel_n6/`
  (собираются тем же ABI, без compat-заголовков).
- `patches/mtk_debug.c.patch` — `EXPORT_SYMBOL(mtk_ddic_dsi_send_cmd)` в `v1/mtk_debug.c`
  (в tanzanite экспорт убран, а панели n6 его вызывают; в стоке 305 экспорт был).
- `patches/mtk_dsi.c.patch` — в VFP-ветке `mtk_dsi_timing_change` (переключение 60↔90↔120) возвращена
  команда DDIC из `dyn_fps.dfps_cmd_table` (у n6-42 `0x6c`, у n6-41 `0x2f`; режим 60/90/120) через VM-команду
  (`mipi_dsi_dcs_write_gce`, функция `mtk_dsi_send_switch_cmd_vdo`), затем `cmdq_pkt_clear_event` +
  `cmdq_pkt_wait_no_clear(EVENT_DSI_SOF)` до `mtk_dsi_porch_setting(VFP)` (синхронизация со SOF, как в
  tanzanite-ветке; без неё при переключении мелькали светлые полосы): в tanzanite вызов только под
  `CONFIG_BUILD_TARGET_TANZANITE`, а `_dyn` в работающем VDO команду не передаёт. Данные команд
  (`dfps_cmd_table`) — из панели n6, портированной с 5.10; порядок и вызов — из ядра 6.12 (tanzanite).
  B133 (WIP, не прошито): там же в VFP-ветке на переключении с участием 120 Гц повторно шлётся
  текущая яркость (`set_backlight_cmdq` с уровнем `mtk_get_cur_backlight()`), чтобы компенсация DBV
  панели n6-42 включалась/снималась вместе с `0x6c`; см. `modules/panel_n6/README.md`.
  Причина бага B132: панель на 120 Гц работала с чужим режимом DDIC (темнее, бандинг, сильнее у
  минимума яркости). Первый вариант (`c3bc2339…`, `b4975c96…`) использовал `_dyn` и не помог. Образ
  `503fa30c…` (без wait SOF) прошит 24.12: 120 Гц на низкой яркости — норма, но при переключении 60↔120
  на мгновение появлялись светлые горизонтальные полосы. Образ с clear+wait SOF —
  `vendor_boot-display.img` `66105e90a8870f80bfe8dc9b76566602b7677c2e6f07cd6c4fd4bcf6275b1da3`
  (проверка 24.12).
- `common.mk`, `mgk_defs.mk`, `gen_defs.py`, `symvers.py`, `build.sh`, `build_all.sh`,
  `build_panels.sh` — стенд сборки (`/mnt/ssd/kernel-src/display-stack`): shadow-ферма симлинков
  поверх клона tanzanite, отдельный `display.symvers`, сборка в юните `emerald-kernel-mod`
  (`MemoryHigh=11G`, `OOMScoreAdjust=800`, `Nice=10`), clang r547379, `out/.config` = конфиг 2.27.
  `tools/make_vb.py`, `tools/make_dlkm.py` — сборка тестовых образов (cpio + AVB / EROFS `patch-images.py`).

## Особенности сборки/ABI (сток 305 vs tanzanite)

- `NOSTDINC_FLAGS="-nostdinc -I$DMP/include"` — иначе GKI-заголовки перекрывают DMP
  (`soc/mediatek/smi.h`, `mtk_sip_svc.h`, `dt-bindings/memory/mtk-memory-port.h`).
- Конфиг device-модулей = `arch/arm64/configs/mgk_64_k612_defconfig` tanzanite минус
  `CONFIG_MTK_MMINFRA{,_VCP}` и `CONFIG_MTK_TINYSYS_VCP_SUPPORT` (в стоке 305 таких модулей/символов
  нет), плюс `CONFIG_LEDS_MTK_MODULE`, `CONFIG_INTERCONNECT_MTK_EXTENSION`; `CONFIG_MI_DISP_PANEL_COUNT`
  выключен (в стоке нет этих экспортов).
- `display.symvers` = `stock305/stock.symvers.all` без экспортов 12 модулей стека + экспорты наших
  (сборка: листья → `mediatek_drm_v1` → `leds-mtk-*`/`mtk_disp_sec`).
- Сверка: у всех 11 модулей стека и 8 панелей **0** несовпадающих импортов (внутри стека — по нашим
  новым CRC, снаружи — сток). Импорты `mediatek_drm_v1`: сток 624 / наш 624 (только
  `jiffies_to_msecs` из-за panel_count и нет `noop_llseek`). kCFI: у всех модулей 0 diffs, кроме core
  (39: 37 — пред-entry `b/bl/ret` из-за `.text.unlikely` clang20, 2 — typeid `mtk_ddic_dsi_send_cmd` и
  статической `mtk_oddmr_parse_table_pq`, обе вызываются напрямую).
- Изменённые экспорты относительно стока: `mtk_panel_ext` 7/9 (ABI tanzanite: `mtk_panel_params`
  0x10388, `MAX_TX_CMD_NUM=40`), `mediatek_drm_v1` 17 (1 нет — `mi_disp_set_fod_queue_work`,
  5 новых — `mi_disp_panel_ddic_send_cmd`, `mi_disp_printk_utc`, `mi_dsi_panel_count_*`,
  `mi_get_primary_dsi_display`), `drm_display_helper` 104/162; остальные 7 модулей — 0 изменений.
  Эти CRC импортируют только 8 панелей (пересобраны) и `mtk_disp_sec` (пересобран); прочие стоковые
  потребители (`ft3683g`, `gt9916`, `ged`, `mtk_fpsgo_v3`, `ccci_md_all`, `thermal_interface`,
  `main_chg`, `mi_thermal_message`, `mtk_cm_mgr_legacy_v1`, wifi/wmt, `xiaomi_spi_tee`, `leds-mtk`,
  `drm_dma_helper`) импортируют неизменные CRC.

## Модули (stripped, в `vendor_ramdisk/` и `vendor_dlkm/`)

| Файл | Размер | sha256 |
|---|---|---|
| backlight_cooling.ko | 17312 | `6bc2bfb28ce3ffcb237fc08ff2197f6879877c9cd72c8d9fa1a5e363faa07cb6` |
| clk-mt6789-disp_dsc.ko | 14416 | `7461949ab3e2f0f154ce16da295f0be3b9f2036a9b05d648b7d9a7d2e8de862b` |
| dbgtop-drm.ko | 21200 | `57af4d606a4a7bcab013cfea0e75ad3c2b17a8429fe56b3b75c5145757801f50` |
| drm_display_helper.ko | 280368 | `afd345773935ff3635d7961535cacffa346fd228abbf9688c581e25831426b67` |
| leds-mtk-disp.ko | 20928 | `13bed868153305dd1887a845f97a3ad16d929214132264b056e1c348c4dcad40` |
| leds-mtk-pwm.ko | 18272 | `fc5b0a82ad8c6178b68819e48443c5b54eecba686964f768e7ad56e92f6fcd4f` |
| mediatek_drm_v1.ko | 7137424 | `ba45cb9c6323c1f11f783755e39b02b1869fae4a87f284d5e18e6b32329d4c14` |
| mtk_disp_notify.ko | 17784 | `1f50926e17c27ac195276911655b223dd9477d9b810a8096e69d3c7076a29e56` |
| mtk_disp_sec.ko | 42144 | `f76ec061cf0cf12cb4247d930297858c5617aae5edbe50d1b061595dbb06a4dc` |
| mtk_panel_ext.ko | 18912 | `f4110d1a129c862aee9b66947c0365f6dd2a6b55f85909bd205ecfa76d26f7ab` |
| pwm-mtk-disp.ko | 31152 | `6cfb3dd46e791d6e4705a777137184cdc4ed1e3f23312c2d13a206360f2b72b4` |
| thermal_interface.ko | 155368 | `083a789f85cd4fd8c8ca33ea21b3fba27c7c31eddd890a7c8a21d920c803e4e1` |

`thermal_interface.ko` — фикс шума отсутствующих зон (исходник и проверка: `modules/thermal_interface/README.md`), в `vendor_dlkm`.
| panel-n6-41-02-0b-dsc-vdo.ko | 290904 | `fb8fc3b156615967f9d369d540dce41843aa995e71bb5cf7b1fdcf89da024e44` |
| panel-n6-42-0d-0a-dsc-vdo.ko | 274832 | `b3925845adbd7d65c16c7a6b7bb5566c436298d91fb754bf5df7c6684c0f7de1` |
| panel-alpha-jdi-nt36672e-cphy-vdo.ko | 349408 | `1989444ac19766613c26ed43363562f992a6acd3c5cc357219254f0c949ae439` |
| panel-alpha-jdi-nt36672e-vdo-120hz-hfp.ko | 631872 | `36ad08a6fffc0c954c9ebdb022e7b073137eff6093ce809c64869f4a8fd9fe64` |
| panel-nt37801-cmd-fhd-10bit.ko | 247416 | `be12b05f8accdf1446d4e08bbc1c24c7b2e37f7214b1cf9e088fab568c74c967` |
| panel-samsung-s68fc01-vdo-aod.ko | 109984 | `926f9124771e2c1c2363754847dd5b73d09a975a76b5721d862947462927176e` |
| panel-tianma-r66451-cmd-120hz.ko | 251952 | `b907a8de6f461e571ce5b22691c56c7881e824426aa97b83b50c166e3d4ac877` |
| panel-truly-td4330-cmd.ko | 112248 | `7c211210480d5e6eaf6adb24d48d472870425554dbb9ea184269f1eba0572cfd` |

`met_backlight_api` уже собран из tanzanite в составе `modules/gpu_stack/` (G1), импортов из
display-стека у него нет.

## Проверка на телефоне (24.12, 2.27, слот `_a`)

Прошиты тестовые `vendor_boot-display.img` (`74b0fc7b…`) и `vendor_dlkm-display.img` (`43b0eac5…`)
поверх 2.27 (nometis vendor_dlkm); ревью `install` — RISK (ABI tanzanite), принят `USER-OK`.
Загрузка OK: `sys.boot_completed=1`, экран 1080×2400 ON, 120/90/60 Гц, яркость/авто работают, все
модули стека загружены (`mediatek_drm_v1` coresize 3796992 = нашему; видны новые экспорты), панель
`n6_42` активна; Oops/panic/kCFI/новых AVC нет; logcat без FATAL/ANR (только стоковый MI_RIC).
Новое в dmesg: WARNING `devm_gpiod_put` при resume от `panel_n6_42 lcm_panel_init` — тот же код в
исходнике tanzanite `panel-o6-42`, на работу не влияет. Логи:
`~/projects/emerald-buildnotes/logs/phone/2026-12-24-2025-display-stack/`.
Откат: `/mnt/hdd/emerald-backups/display-stack-20261224/`.

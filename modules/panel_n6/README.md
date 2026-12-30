# panel-n6-41/n6-42 source build for emerald 6.12 (B129)

`vendor_ramdisk/panel-n6-41-02-0b-dsc-vdo.ko` and `panel-n6-42-0d-0a-dsc-vdo.ko` are now built from
source (instead of binary-patching the stock 305 modules, which was `modules/panel_lhbm/`, B109/B115).
Both fixes are in the source:

- **B109:** `lcm_setbacklight_cmdq()` no longer overwrites `last_bl_level` with 0 on screen-off, so
  FOD wake takes the last non-zero brightness;
- **B137 (n6-42, вместо B115/B134):** выше `normal_max_bl` (326) снова используются стоковые
  таблицы 305 `lhbm_enter_1200nit_max` / `_200nit_max` / `_g500nit_max` (`0x63=0x3ff`, без `0x51`
  и без хвоста `0xf0 aa 10` + `0xd0 84 35`), но перед ними `0x51` пишется отдельной DSI-командой
  (`lhbm_write_backlight`): на пробуждении из doze LHBM может опередить `set_backlight`, а без
  `0x51` область отпечатка тёмная (B115, `GF_ERROR_PREPROCESS_FAILED`). Ниже/равно 326 —
  обычная таблица `0x51=0x0147` + `0x63=cost_alpha_set[bl]` (как в стоке). B115 (ветка всегда с
  `0x51=0x0147` + alpha=0) и B134 (`0x51=bl_level` в таблице + `0x63=0x3ff`, с хвостом `d0 84 35`)
  откачены: B115/B136 давали затемнение 9–14 %, B134/B136 — `errno=1011` на `bl_level>326`
  (порог подтверждён 30.12: 322 → 9/9, >326 → 0/11).

## Source and ABI

| File | Source |
|---|---|
| `panel-n6-41-02-0b-dsc-vdo.c`, `panel-n6-42-0d-0a-dsc-vdo.c` | [MiCode/Xiaomi_Kernel_OpenSource](https://github.com/MiCode/Xiaomi_Kernel_OpenSource) `emerald_r-u-oss` `b183d9c`, `drivers/gpu/drm/panel/` (GPL-2.0), adapted to 6.12: `mediatek_v2/v1/...` include paths, `mtk_ddic_dsi_send_cmd()` 2 args, `-Wno-frame-larger-than`, B109/B115 in source |
| `compat/mediatek_v2/` | three tanzanite headers overridden for the **stock 305 display stack ABI** (see `compat/README.md`): `mtk_panel_ext.h`, `v1/mtk_dsi.h`, `v1/mi_disp/mi_dsi_panel.h` |

Stock 305 ABI facts used by `compat/` (checked against the stock `.ko` symbols, relocations and disasm):

- `struct mtk_panel_params`: `0x10338` (tanzanite `0x10388`) — `dynamic_fps_params` has 4 fields
  (`data_rate_khz`, no 4 counts), `mtk_panel_dsc_ext_pps_cfg` has no `*_count` fields (40 B), and
  `bl_sync_enable`/`aod_delay_enable` are at the very end of the struct;
- `struct mtk_panel_funcs`: `0x3d8` (tanzanite `0x3f0`) — no `get_sn_info`/`set_gray_by_temperature`
  and one field less before `panel_set_gir_on`; tail order `panel_fod_lhbm_init`, `doze_suspend`,
  `fod_state_check`, `set_lhbm_fod`, `esd_restore_backlight`, `backlight_for_calibration`,
  `set_only_aod_backlight`; `panel_elvss_control` at `0x2b8` is implemented (the stock core calls this
  slot without a NULL check; n6-41 sends `0x53 20`, n6-42 sends `0x53 28` when `en`);
- `struct mtk_ddic_dsi_msg` uses `MAX_TX_CMD_NUM=20` (size `0x2a8`; tanzanite has 40);
- `struct mtk_dsi`/`mi_cfg` offsets: `panel` `0x10d0`, `local_hbm_enabled` `0x15cf`, `lhbm_en`
  `0x15d0`, `lhbm_ui_ready_delay_frame` `0x15e4`, `..._aod` `0x15e8`, `display_type` `0x16a8`;
- data aligned with stock 305 6.12: DSC `range_min_qp`/`range_max_qp` tables and n6-42 ESD check
  (`0x0a/1/0x9c`).

## Build and checks

Stand used (outside the repo): `/mnt/ssd/kernel-src/n6panel/` — `M/drivers/gpu/drm/panel/` with
these `.c`, `Makefile`, `include ->` tanzanite `drivers/gpu/drm/panel/include`, and
`M/drivers/gpu/drm/mediatek/mediatek_v2` as a symlink farm on tanzanite `mediatek_v2` with the three
files from `compat/mediatek_v2/` copied in; `build10.log`. Build only in the memory-protected user
unit (`emerald-kernel-mod`), same kernel out tree as `soc_temp_lvts`:

    systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
      -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
      /mnt/ssd/kernel-src/n6panel/build.sh
    llvm-strip --strip-debug panel-n6-*.ko

Before loading, compare with the stock modules from `vendor_ramdisk` history:
`../soc_temp_lvts/ko_versions.py` and `cfi_hashes.py` (imports 50/50 CRC equal, kCFI 36/36 common
functions hash diffs 0, `panel_elvss_control` `0x1b83c534`, `init_module` `0x6fbb3035`); the `.data`
section (`ext_params` `0x10338`) is byte-for-byte equal to stock for n6-41; for n6-42 the
`lhbm_enter_*_max` tables are back since B137 (byte-for-byte as stock 305; `0x51` is sent beforehand
by `lhbm_write_backlight`).

Built modules (stripped, in `vendor_ramdisk/`):
```
1031e106e69fa7ef255541989397b910c481ff59664b617e92c1fa762c1d671d  panel-n6-41-02-0b-dsc-vdo.ko  (294 104 B)
85bb95febc454fc82faf15218e46eb1f69ed859337f50978caa0ade991907268  panel-n6-42-0d-0a-dsc-vdo.ko  (278 032 B)
```
B134 (29.12, test_122_2): `panel-n6-42-0d-0a-dsc-vdo.ko` `c65d6656fd6c826a756278f12dc3f2de0988577489cb553896cb48474554a722`
(378 904 B, `llvm-strip --strip-debug`; imports 50/50 и kCFI 36/36 без изменений, __versions совпадают
с модулем test_122_2). B137 (30.12, тестовый
`vendor_boot-fod-b137.img`): `panel-n6-42-0d-0a-dsc-vdo.ko`
`1e30586ccf74dc766753ebc2bfbc54f21409e00322f5ffdffd0e2cb44e3aa495` (383 488 B; imports 50/50 и
kCFI общих 36/36 совпадают с B134, добавлена 1 прямая функция `lhbm_write_backlight`, __versions
совпадают с B134/122_6).

## Phone test (24.12, 2.27 test vendor_boot)

Flashed in `vendor_boot_a` from bootloader, booted `_a`: both modules `init_module returned 0`,
`lcm_probe+`, `lcm_setbacklight_cmdq`, `panel_fod_lhbm_init enter`; display 1080x2400, 120/90/60 Hz,
brightness works; no new AVC/FATAL/Oops/WARNING; manual FOD screen-off test (brightness >326 and <326)
OK. Logs: `~/projects/emerald-buildnotes/logs/phone/2026-12-24-1935-panel-n6/`; report
`reports/task-B129-panel-n6-compat.md`.

## P2 (B130): сборка против ABI tanzanite (без compat)

С P2 (display-стек 6.12 из tanzanite, `modules/display_stack/`) ядро `mediatek_drm_v1`/`mtk_panel_ext`
собрано из tanzanite против его родного ABI (`mtk_panel_params` 0x10388, `MAX_TX_CMD_NUM=40`), поэтому
`vendor_ramdisk/panel-n6-41/42` пересобраны из этих же `.c` **без** compat-заголовков (обычный
`build_panels.sh` из `modules/display_stack`: shadow-дерево tanzanite, `-I .../mediatek_v2/v1` до
родительских). `compat/` остаётся для сборки против стокового ядра 305 и как справка по отличиям ABI.
Новые sha256: n6-41 `254b3022…` (291 640 Б), n6-42 `4e317d5b…` (275 504 Б); см. `modules/display_stack/README.md`.

## devm_gpiod_put WARNING (24.12)

The stock/tanzanite panel code called `devm_gpiod_put(ctx->dev, ctx->reset_gpio)` in `lcm_panel_init()`,
in `panel_ext_reset()`, in `panel_power_down()` and right after the probe's `devm_gpiod_get()` — the
same managed descriptor was released several times, so every resume logged a `devm_gpiod_put`
WARNING from `gpiolib-devres.c` and later calls used an already released descriptor. Now the reset
GPIO is requested once in probe (`devm_gpiod_get`) and kept for the driver lifetime; the init/reset/
power-down paths only call `gpiod_set_value()`. Both n6-41 and n6-42 are fixed. Rebuilt against the P2
(tanzanite) ABI: n6-41 `fb8fc3b1…` (290 904 B), n6-42 `b3925845…` (274 832 B); imports 50/50, kCFI 0 diffs.

## 120 Гц немного темнее 60 Гц — калибровка n6-42 (B133, WIP, НЕ прошито)

Замер вебкой (белый экран, фиксированная экспозиция, яркость 50 %/DBV 2047, по 3 пары 60↔120):
на 120 Гц камера даёт 175,9–176,1 против 176,8–177,3 на 60 — **120 темнее на ~0,5–0,75 % luma**
(≈0,6 %, на глаз «чуть»). Разница была и на стоке/других сборках (пользователь), т.е. свойство
DDIC панели, не ошибка драйвера; `0x51` при этом шлётся одинаковый (2047).

Правка (собрана в стенде, **в `vendor_ramdisk/` и `stripped/` не выкладывалась, тестовый
`vendor_boot` не делался и не прошивался**):
- `panel-n6-42-0d-0a-dsc-vdo.c`, `lcm_setbacklight_cmdq()`: при `ctx->dynamic_fps == 120` (для `0x51`
  не при 0) уровень DBV масштабируется `(level * 1007 + 500) / 1000`, клампится в 0xFFF.
  `last_bl_level`/`last_non_zero_bl_level` хранят исходный уровень HAL (не масштабированный);
- `mediatek_drm_v1` (`mtk_dsi.c`, см. `modules/display_stack/patches/mtk_dsi.c.patch`): в VFP-ветке
  `mtk_dsi_vdo_timing_change` при переключении, затрагивающем 120 (60/90/120 ↔ 120), после
  `mtk_dsi_send_switch_cmd_vdo()` повторно шлётся текущая яркость через
  `ext->funcs->set_backlight_cmdq` (уровень из `mtk_get_cur_backlight()`), чтобы компенсация
  включалась/снималась вместе со сменой `0x6c`. AOD (30 fps) и 60↔90 не трогаются. Только n6-42
  масштабирует; у остальных панелей повторный `0x51` с тем же уровнем.

Собрано в юните `emerald-kernel-mod` (только изменённые `mtk_dsi.o` + `panel-n6-42.o`, ~4 с):
`mods/mediatek_drm_v1/.../v1/mediatek_drm_v1.ko` и `panels/M/.../panel-n6-42-0d-0a-dsc-vdo.ko`
в стенде `/mnt/ssd/kernel-src/display-stack` (без strip). Старые stripped-модули B132
(`mediatek_drm_v1.ko` `ba45cb9c…`, `panel-n6-42` `b3925845…`) в `stripped/` не тронуты; копия —
`/tmp/opencode/stripped-b132/`. На телефоне по-прежнему B132 (`vendor_boot_a` `66105e90…`).

Дальше (когда решим): собрать stripped, сделать `tools/make_vb.py` тестовый `vendor_boot`, ревьювер
`install`, прошить, проверить замером вебкой/на глаз; коэффициент `1.007` подобран по замеру и может
потребовать подстройки (на другом экземпляре n6-42 разница может отличаться; n6-41 не компенсируется).

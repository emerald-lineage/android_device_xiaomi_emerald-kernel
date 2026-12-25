# b02_rest — B02 (остаток): 6 модулей из исходников (25.12)

Шесть модулей пачки B02 вне зарядки (зарядка — `modules/charging_hq/`): `audio_ipi`,
`clk-mt6789-audiosys`, `mt6358-accdet`, `ts_scp_common`, `tui-common`, `xiaomi`. Исходники —
tanzanite `MTK_kernel_device_modules` (`aca9354`, 6.12), без изменений кода; наши только `Kbuild`
(в каждом каталоге), два локальных заголовка `clk-audiosys/clk-{mtk,gate}.h` (копии из
`drivers/clk/mediatek/`) и `xiaomi/xiaomi_touch.h`.

**Важно (исправлено 25.12):** `xiaomi.ko` должен собираться с заголовком под ABI стока 305
(`Touch_Mode_NUM=42`, `touch_dfs_test` в конце структуры, `sizeof(struct xiaomi_touch_interface)` =
3568 Б) — тем же, что в `modules/touch/FT3683G/xiaomi_touch.h`, а не с tanzanite-шным
(`Touch_Mode_NUM=20`). Иначе `xiaomi.ko` читает `setModeValue` по чужому смещению (NULL),
`xiaomi_touch_dev_ioctl` с mode 10 не доходит до `fts_set_cur_value`, и отпечаток/FOD не работает
(проверено на телефоне 25.12). С правильным заголовком экспортный CRC
`xiaomitouch_register_modedata` совпадает со стоком сам (у tanzanite-сборки он отличался и
патчился).

| Каталог | Модуль | Куда в дереве | Источник в tanzanite |
|---|---|---|---|
| `audio_ipi/` | `audio_ipi.ko` | `vendor_dlkm/` | `drivers/misc/mediatek/audio_ipi/` (без `common/audio_ipi_auto.c`) |
| `clk-audiosys/` | `clk-mt6789-audiosys.ko` | `vendor_ramdisk/` | `drivers/clk/mediatek/clk-mt6789-audiosys.c` |
| `mt6358-accdet/` | `mt6358-accdet.ko` | `vendor_dlkm/` | `sound/soc/codecs/mt6358-accdet.c` |
| `ts_scp_common/` | `ts_scp_common.ko` | `vendor_dlkm/` | `drivers/input/touchscreen/ts_scp/` |
| `tui_common/` | `tui-common.ko` | `vendor_dlkm/` | `drivers/input/touchscreen/tui_common/` |
| `xiaomi/` | `xiaomi.ko` | `vendor_dlkm/` + `vendor_ramdisk/` (recovery-копия) | `drivers/input/touchscreen/xiaomi/` + локальный `xiaomi_touch.h` (ABI 305) |

`vendor_ramdisk/*.ko` запаковываются сборкой (`BOARD_VENDOR_RAMDISK_KERNEL_MODULES`,
wildcard в `BoardConfig.mk`); `vendor_dlkm/{audio_ipi,mt6358-accdet,ts_scp_common,tui-common,xiaomi}.ko`
заменяет `patch-images.py` в `vendor_dlkm.patched.img` (sha256 — там же и в `images-patched.sha256`).

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b02_rest/build.sh
```

`build.sh` гоняет `make -C /mnt/ssd/kernel-src/out ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld
M=<каталог> DMP=<tanzanite MTK_kernel_device_modules> MTK_PLATFORM=mt6789
KBUILD_EXTRA_SYMBOLS=/mnt/ssd/kernel-src/stock305/stock.symvers.all modules -j4` (clang r547379),
затем `modules/tools/patch_exports_to_stock.py` (CRC экспортов к стоку: `xiaomi` 2 (`get_xiaomi_touch_class`,
`get_xiaomi_touch_dev`), `mt6358-accdet` 1) и `llvm-strip --strip-debug`. `OUT`, `DMP`, `SYMVERS`,
`STOCK_RAMDISK`, `STOCK_DLKM` переопределяются переменными окружения.

Флаги — в `Kbuild` каждого модуля:

- `audio_ipi`: `-DCONFIG_MTK_AUDIODSP_SUPPORT=1 -DCONFIG_MTK_TINYSYS_SCP_SUPPORT=1
  -DCONFIG_SND_SOC_MTK_AUTO_AUDIO_DSP=0 -DCONFIG_MTK_SCP_AUDIO=0`; `audio_ipi_auto.c` исключён
  (`CONFIG_DEVICE_MODULES_VHOST_ADSP` не включался, у стока его символов нет); force-include
  `$(DMP)/include/linux/soc/mediatek/mtk_sip_svc.h` (в GKI-заголовке нет `MTK_SIP_TINYSYS_SCP_CONTROL`).
- `clk-audiosys`: `-DCONFIG_COMMON_CLK_MT6789_AUDIOSYS=1`, локальные `clk-gate.h`/`clk-mtk.h`.
- `mt6358-accdet`: `-DCONFIG_SWITCH=1`.
- `ts_scp_common`: `-DCONFIG_MTK_TINYSYS_SCP_SUPPORT=1 -DCONFIG_MTK_SENSORHUB=1
  -DCONFIG_MTK_TINYSYS_SCP_CM4_SUPPORT=0`.
- `xiaomi`: `-DCONFIG_MIEV=1`, локальный `xiaomi_touch.h` = копия `modules/touch/FT3683G/xiaomi_touch.h`.

## Сверка (verify_mod.py против стока 305)

| Модуль | Размер | sha256 | verify_mod |
|---|---|---|---|
| `audio_ipi.ko` | 208296 | `de27503943190f4564712e987bb0a50c2ef8749cb94bb18218c5990adf094bb2` | OK (69/69 импортов, 10/10 экспортов) |
| `clk-mt6789-audiosys.ko` | 18272 | `616a7bc7644417aef323549e1c0c376018d42a3fe7e4a928200584a8d89d6302` | OK (7/7) |
| `mt6358-accdet.ko` | 88120 | `3af8d12f1d44b60e7ffd97d9bd7e268a8099174a2869bacb4a1abcc06a10ddf0` | OK (71/71, 4/4 экспортов) |
| `ts_scp_common.ko` | 76752 | `ce6aa47ad8cfd194ed041fc98c2e4e222a0f016bb15cbec3f4d7a23c667f4f03` | OK (65/65, 6/6 экспортов) |
| `tui-common.ko` | 15120 | `316f72cf356749996f557215c62ab1ebaeeb067bfc63827ce325f976436fd0ee` | OK (2/2, 3/3 экспортов) |
| `xiaomi.ko` | 78112 | `f43afb98fe88418d4bd1cbbe8a2e97ba8b3e9a1e35cc9088525a9f81ac6937ab` | OK (50/50, 14/14 экспортов) |

## Тест на телефоне (25.12, 2.27, слот `_a`)

Первая сборка B02 (25.12 ~08:44, образы `vendor_boot-b02.img` `73cbf627…`, `vendor_dlkm-b02.img`
`007e89b1…`) загрузилась, модули Live, но отпечаток не работал: `xiaomi.ko` был собран с
tanzanite-заголовком (`e059d143…`), `setModeValue` читался как NULL, режим FOD 10 не доходил до
`ft3683g`. Откатано на до-B02 образы (`cf6af600…` / `793a4b71…`), причина разобрана в
`logs/phone/2026-12-25-0924-fp-b02/`.

Исправленные образы (`/mnt/ssd/kernel-src/b02-fix/image/`): `vendor_boot-b02fix.img`
`ad32d53cfb49f49844342d585a2c449cd6bc62e740f2ef0e21ea5de937054dfe` (база `cf6af600…`, заменены
`clk-mt6789-audiosys.ko` и recovery-копия `xiaomi.ko`) и `vendor_dlkm-b02fix.img`
`c361cde771265cfb6677ef62bc64786a76141966bf538631e30cd80ef45ddf1c` (база `793a4b71…`, заменены 5
модулей). Прошиты 25.12 ~09:41 (`vendor_boot_a` из bootloader, `vendor_dlkm_a` через fastbootd,
ресайз 24 506 368 Б), ревью `install` OK. Загрузка 2.27 `_a`: все 7 модулей Live, sha в `/vendor_dlkm`
совпали, `dmesg` — `xiaomi_touch_dev_ioctl: mode:10` → `fts_set_cur_value: Mode:FOD fod_status = 1`,
kCFI/Oops/Unknown symbol нет, FATAL/ANR 0, dropbox пуст, батарея `Full`/`Good`, audio HAL и `audioserver`
работают, AVC обычные (камера и т.п.). Пользователь подтвердил: отпечаток и FOD (экран/выключенный),
дабл-тап, динамик, LTE работают. Логи — `logs/phone/2026-12-25-0950-b02-fix/` и
`2026-12-25-0951-b02-fix-check/`. Откат — `/mnt/hdd/emerald-backups/b02-20261225/` (`cf6af600…` /
`793a4b71…`).

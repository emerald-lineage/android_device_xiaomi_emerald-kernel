# b08 — волна B08: 12 модулей USB/UFS из исходников (25.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules aca9354`). Семь модулей идут в `vendor_dlkm/` (через
`device/xiaomi/emerald/patch-images.py`), пять — в `vendor_ramdisk/` (пакуются сборкой).
Стоковые `.ko` для сверки — `stock-dlkm/lib/modules` и `stock-vramdisk`.

## Состав

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI (op) / эксп. / depends) |
|---|---|---|---|---|
| `c2k_usb` | vendor_dlkm | `drivers/misc/mediatek/usb/c2k_usb` (`f_rawbulk.c`, `rawbulk.c`, `rawbulk_transfer.c`) | 102368 / `dca8a125fdf91cffe9d997b83a7e2adac48fd64e23df27dcca3269c157238506` | OK: 62/62, 42/42 (0), 17/17, `ccci_md_all` |
| `c2k_usb_f_via_atc` | vendor_dlkm | `.../usb/c2k_usb/f_via_atc.c` | 12656 / `198e0861fceb9c2f7dd87304e057c51e1cc2806e3e3568555f7134f5faea3d87` | OK: 5/5, 4/4 (0), 0/0, `c2k_usb` |
| `c2k_usb_f_via_ets` | vendor_dlkm | `.../usb/c2k_usb/f_via_ets.c` | 12656 / `034dddc8ca12f3dfcae70c3763b795e37bbe84461143a47b33f317913fdb2305` | OK: 5/5, 4/4 (0), 0/0, `c2k_usb` |
| `c2k_usb_f_via_modem` | vendor_dlkm | `.../usb/c2k_usb/f_via_modem.c` | 12664 / `9a75dd6ac8525bef925106a2d6d31ce1c860fc5a24d40680c6a9424edd2a689e` | OK: 5/5, 4/4 (0), 0/0, `c2k_usb` |
| `mtk_u_ether` | vendor_dlkm | `.../usb/usb_rndis/u_ether.c` | 69840 / `85a027bd63311d91c6324ecbf3e8e4d5f09b1412ec0576e49caa9c003972204e` | OK: 65/65, 35/34 (0), 20/20, `rps_perf` |
| `mtk_usb_f_rndis` | vendor_dlkm | `.../usb/usb_rndis/{f_rndis, rndis}.c` | 74496 / `ed3d64e7406ed052ceef9a9ec09009ae87ba3514b0e02bdef2988bfe8670ad1a` | OK: 76/76, 50/51 (0), 16/16, `mtk_u_ether` |
| `musb_boost` | vendor_dlkm | `.../usb/usb_boost/{musb_boost_common, usb_boost_plat}.c` | 64408 / `1781a29bd30e5a6c0680bcd36e872a7d7acd85e4a0ea7ebd9c4a39c7200b6c93` | OK: 46/46, 47/49 (1), 0/0, `musb_hdrc,mtk-dvfsrc,mtk-dvfsrc-helper` |
| `musb_hdrc` | vendor_ramdisk | `.../usb/usb20/` (14 файлов: core/virthub/host/gadget/ep0/trace/hsdma/usb20_host, `musb_dr`, `mtk_qmu`, `musb_qmu`, `musb_debugfs`) | 689352 / `fa4b5a7d0ad4c522fe10ab85c47a810101eb4153fa79499f9be4dc8958c0e434` | OK: 203/203, 363/364 (4), 85/85, `phy-generic,aee_aed` |
| `musb_main` | vendor_ramdisk | `.../usb/usb20/musb_main/musb.c` | 14992 / `00319d502428ebe53a6c61347e3bdceb1572603bab539516b1b1f7057c3fad89` | OK: 13/13, 5/5 (0), 0/0, `musb_hdrc` |
| `phy-mtk-ufs` | vendor_ramdisk | `drivers/phy/mediatek/phy-mtk-ufs.c` (MTK DMP, не GKI) | 20648 / `39ee5b7787265059087093d4b3f2c7f84711d0ea1ea3cd1c0d23fda82366757e` | OK: 24/24, 11/11 (0), 0/0, — |
| `ufs-mediatek-dbg` | vendor_ramdisk | `drivers/ufs/ufs-mediatek-dbg.c` | 80736 / `2c057254ec6c026bd8ca76074aa2fb82ac1c63cfe59b2ac5adffbc255eb05c0e` | OK: 64/64, 41/41 (0), 15/15, `aee_aed,irq-dbg,mrdump` |
| `ufs-mediatek-mod` | vendor_ramdisk | `drivers/ufs/` (MTK UFS + `mi_ufs` core/cld/ffu + btag/rpmb + ise-dummy) | 7207240 / `e59b336a8a71124e481f7f1cfc72a31bede7575f988bb135e1819c68e3f93075` | **RISK**: 368/369 (лишний импорт `strncpy`), 728/730 common real-diff 0 (op 13), 17/17, depends порядком (`miev` последним) |

«имп.» — импорты, все CRC равны стоку; в скобках — kCFI-отличия только по opcode
(real-diff 0). Экспортные CRC пропатчены `modules/tools/patch_exports_to_stock.py`
(`c2k_usb` 6, `mtk_u_ether` 17, `mtk_usb_f_rndis` 15, `musb_hdrc` 36,
`ufs-mediatek-dbg` 10, `ufs-mediatek-mod` 16; у остальных 0).

**`ufs-mediatek-mod` RISK (причина, не блокер):** в стоке 305 этот модуль собран из
другой ревизии того же исходника Xiaomi: в tanzanite-версии `ufsffu.c` другой список
встроенных FFU-прошивок (добавлен `HN8T062EHKX039`, другой набор записей XBSTOR и
SAMSUNG; все FFU-id стока в модуле тоже есть — охват шире стока), из-за чего
(1) лишний импорт `strncpy` (в стоковом модуле этот путь не импортирует `strncpy`;
`strncpy` экспортирован ядром, CRC 0x11ce17c6, резолвится); (2) `depends`
отличается только порядком (`miev` в конце); (3) опциональные локальные функции
(`ufsdbg_set_err_state`, `trigger_uevent`, `ufshcd_temp_exception_event_handler`,
`ufshcd_wb_force_disable`, `get_fw_update_checklist`) и 13 opcode-diff kCFI;
(4) `.rodata` больше на ~3,9 МиБ из-за встроенных FFU-образов прошивок (9 образов
против меньшего набора стока). Все общие импорты/экспорты совпадают по CRC, kCFI
real-diff 0.

## Исходники и особенности

`src/` — снимок исходников tanzanite с путями; `mk/` — Makefile на модуль; `build.sh`
собирает shadow-копию в `/mnt/ssd/kernel-src/b08-build` (`make -C out ...`,
`KBUILD_EXTRA_SYMBOLS=stock305/stock.symvers.all`, clang r547379), патчит CRC и кладёт
stripped `.ko` в `b08-build/stripped/`.

- **`phy-mtk-ufs`:** собран из **MTK-версии** `MTK_kernel_device_modules/drivers/phy/mediatek/phy-mtk-ufs.c`
  (GKI-версия из `Xiaomi_Kernel_OpenSource` даёт 6 missing импортов: нет `arm_ffa`/SIP
  путей и `pm_runtime`); нужен `-I$(DMP)/drivers/ufs` (для `ufs-mediatek.h`/`ufs-mediatek-sip.h`).
- **`musb_hdrc`:** в `mgk_defs.mk` есть `CONFIG_TCPC_CLASS=1`, но стоковый `musb_hdrc`
  собран **без** него → в `mk/musb_hdrc.mk` добавлен `-UCONFIG_TCPC_CLASS` (иначе лишний
  импорт `tcpc_dev_get_by_name` и `depends tcpc_class`). `CONFIG_MTK_MUSB_DUAL_ROLE`,
  `MTK_MUSB_QMU_SUPPORT` — только макросы компилятора, поэтому `musb_dr.o`, `mtk_qmu.o`,
  `musb_qmu.o` перечислены в Makefile явно; `musb_debugfs.o` — по `CONFIG_PROC_FS` из out config.
- **`musb_boost`:** `musb_boost_common.c` подключает `musb_core.h` → добавлен
  `-I$(DMP)/drivers/misc/mediatek/usb/usb20`.
- **`c2k_usb_f_via_{atc,ets,modem}`:** имя модуля ≠ имени файла (`f_via_*.c`) →
  `c2k_usb_f_via_X-y := f_via_X.o`; `mtk_u_ether-y := u_ether.o`, `musb_main-y := musb.o`.
- **UFS-конфиг (`mgk_defs.mk`):** добавлены `CONFIG_SCSI_UFS_XIAOMI=1`,
  `CONFIG_MI_ERROR_STATE=1`, `CONFIG_UFS_WB=1`, `CONFIG_SCSI_UFS_XIAOMI_FFU=1`,
  `CONFIG_SCSI_UFS_XIAOMI_CLD=1`, `CONFIG_MIEV=1` (из `tanzanite.config`).
  `CONFIG_MTK_UFS_DEBUG_BUILD` **не** включается: он только в `userdebug.config`
  тандзанита, стоковые модули собраны без него (иначе 7 missing символов и лишние экспорты).
  `CONFIG_MTK_BLOCK_IO_TRACER`, `CONFIG_MTK_RPMB`, `CONFIG_SCSI_UFS_CRYPTO`,
  `CONFIG_SCSI_UFS_BSG`, `CONFIG_DEBUG_FS`, `CONFIG_SCSI_UFSHCD_PLATFORM` — из out config
  и `mgk_defs`; объекты в `mk/ufs_mediatek_mod.mk` перечислены явно (условные make-переменные
  от `-D` не работают).
- **Порядок include:** в `common.mk` есть `-I$(srctree)/drivers/mmc/core` (B07), а
  `ufsffu.c` делает `#include <sd.h>` — в `mk/ufs_mediatek_mod.mk` добавлен
  `ccflags-y := -I$(srctree)/drivers/scsi` **до** `common.mk`, иначе берётся `drivers/mmc/core/sd.h`.
- **`mi_ufs_trace.h`:** путь `TRACE_INCLUDE_PATH ../../../kernel_device_modules-6.12/...`
  требует симлинка `/mnt/ssd/kernel-src/kernel_device_modules-6.12 -> tanzanite/MTK_kernel_device_modules`
  (создаёт `build.sh`, если его нет).

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b08/build.sh
```

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b08-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

11 OK + 1 RISK (`ufs-mediatek-mod`, причина выше). Тестовые образы, проверка на телефоне —
`~/projects/emerald-buildnotes/reports/task-B08-usb-ufs-wave.md`.

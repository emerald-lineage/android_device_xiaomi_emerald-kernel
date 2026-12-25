# charging_hq — зарядка hq_chg / MTK charging (волна C, 25.12)

Все 27 модулей группы `charging` (8 class/common + `main_chg` + 12 B01 + 6 B02) собраны из
открытых исходников, сверены со стоком 305 и **прошиты/проверены** на телефоне 25.12
(`vendor_boot-chg27.img` `cf6af6009994e227…`). Исходники и готовые `.ko` — здесь; сборка —
`build.sh` в юните `emerald-kernel-mod` (`OOMScoreAdjust=800`, `MemoryHigh=11G`, `Nice=10`).
Отчёт — `~/projects/emerald-buildnotes/reports/task-C-charging-wave.md`.

## Что где

| Каталог | Что |
|---|---|
| `wave/` | 8 class/common: 7 модулей из `emerald510` 5.10 (`hq_adapter_class`, `hq_charger_class`, `hq_cp_class`, `hq_fg_class`, `hq_led_class`, `hq_voter`, `xm_adapter_class`) + `hq_notify` из tanzanite 6.12 (6.12-версия экспортирует `hq_charger_notifier_call_chain`/`hq_fg_notifier_*`) |
| `b01/hq_chg/` | адаптированное дерево 5.10 `hq_chg` для 12 B01: `fuelgauge` (`bq28z610`), `charger_policy` (`hq_cp_policy`, `hq_pd_adapter`, `hq_qc_policy`, `xm_pd_adapter`, `xm_chg_dfs`), `nu_charger` (`nu2115`, `subpmic_base`, `subpmic_nu`), `sc_charger` (`sc8541_charger`, `soft_bc12`, `subpmic`, `subpmic_charger`, `subpmic_cid`, `subpmic_chargerpump`); `charger_class`/`common` — заголовки и копии wave-модулей |
| `b01/mtk_chg_type_det/`, `b01/mtk_battery_manager/`, `b01/mt6358_battery/` | 3 модуля из tanzanite 6.12 (MTK charging/battery) |
| `main_chg/hq_chg/` | `charger_policy` из `emerald510` 5.10, портированный под сток 305: `hq_notify`-нотификаторы, `product_name` sysfs (из tanzanite), `rsoc`; убраны alarmtimer/`rust_det`/`cc_toggle`/`hrtime_otg`/`set_cc_drp`/`kernel_power_off` |
| `tools/make_vb.py` | сборка тестового `vendor_boot` с этими 27 модулями из базы `66105e90…` |
| `vendor_ramdisk/*.ko` (в `emerald-kernel/`) | 27 stripped `.ko` — их запаковывает `BoardConfig.mk` (`BOARD_VENDOR_RAMDISK_KERNEL_MODULES`), поэтому `patch-images.py` для них не нужен |

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/charging_hq/build.sh
```

`build.sh` гоняет `make -C /mnt/ssd/kernel-src/out ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld
M=<каталог> KBUILD_EXTRA_SYMBOLS=<symvers> modules -j4` (clang r547379), затем
`modules/tools/patch_exports_to_stock.py` (CRC экспортов к стоку) и `llvm-strip --strip-debug`.
`DMP` (tanzanite `MTK_kernel_device_modules`, заголовки 6.12), `OUT`, `STOCK`, `SYMVERS`,
`CHG_SYMVERS` можно переопределить переменными окружения. Флаги Kbuild — в каждом `Kbuild`
(`CONFIG_TCPC_CLASS=1`, `CONFIG_USB_POWER_DELIVERY=1`, `CONFIG_USB_MTK_HDRC=1`, `CONFIG_MIEV=1`,
`CONFIG_HUAQIN_CP_POLICY_MODULE=1`, `CONFIG_XIAOMI_SMART_CHG=1`, `CONFIG_XM_FG_I2C_ERR=1`,
`CONFIG_PD_BATTERY_SECRET=1`, `CONFIG_XM_CHG_ANIMATION=1`; у `mt6358_battery` —
`CONFIG_PMIC_LBAT_SERVICE=1`).

## Адаптации 5.10 → 6.12 / сток 305

- `platform_driver.remove`/`i2c_driver.remove` → `void`, `i2c` probe без `id_table` и `.probe`
  вместо `.probe_new`, `GPIOF_DIR_IN`→`GPIOF_IN`, `time_init`→`fg_time_init`, `static int pre_rm`,
  `get_current_state`→`pd_get_current_state`;
- `hq_cp_notifier_call_chain` добавлен в `nu2115`/`sc8541`/`subpmic_charger`/`subpmic_nu6601`,
  `hq_charger_notifier_call_chain` — в `subpmic_charger`/`nu`; убраны `get_pps_status`/`pd_get_temp`
  (в стоке `.get_temp = NULL`), `tcpc_dev_get_by_name`/`tcpci_set_continuous_time`; добавлены
  `plug_in_hiz_work` и `pr_info("subpmic now_vindpm = %d\n")`;
- `mtk_battery_manager`: блоки `gm->charger`/`charger_set_otg` под `CONFIG_HUAQIN_CHARGER_CLASS`
  (без define); `xm_chg_dfs`: `charger_get_chg_status()`, `bms_get_property(AUTHENTIC/CHIP_OK)`;
- `mt6358_battery`: убраны auth-вызовы (`fgauge_get_profile_id`/`fgauge_get_cycle_count` → 0,
  `RSOC_show` без `gm->rsoc`); позже для совпадения со стоком: `-DCONFIG_PMIC_LBAT_SERVICE=1`
  (даёт `lbat_user_register`/`lbat_user_set_debounce`), убраны `sys_init_work`
  (`init_timer_key`/`delayed_work_timer_fn`/`queue_delayed_work_on`) и вызовы
  `hq_fg_notifier_call_chain`.

## Сверка (verify_mod.py против стокового 305)

26/27 — **OK** (импорты 100 % CRC, kCFI 0 реальных отличий, экспортные CRC и `depends` = сток).
`hq_cp_policy` — **RISK** только порядком `depends` в `.modinfo` (набор модулей тот же; порядок
загрузки берётся из стокового `modules.dep`, на рантайм не влияет).

## Модули (stripped, `vendor_ramdisk/`)

| Файл | Размер | sha256 |
|---|---|---|
| hq_adapter_class.ko | 25952 | `38ee483b95c2916b86616750834a0973b28442c4c35e504b1464c029d1e68e1f` |
| hq_charger_class.ko | 40928 | `c94d70f961b51fe3c9c554ef91e225f7b38b786b3d545500451270cca1bbb3b8` |
| hq_cp_class.ko | 24560 | `8c77e37a9871556f9cab4d0b01741adad55a13ea64c4ebbe1cb93b875d5b9230` |
| hq_fg_class.ko | 20480 | `2ec4c713c813510e0d0eb9e973bc799f6efdde42560484d61497f23029f66f91` |
| hq_led_class.ko | 20656 | `63d9143efbc5310b32b723b336439abb95996d552f7c97f13dc04b7297814893` |
| hq_notify.ko | 19232 | `415d3401636b434eed0ea4ae78ad8a38c221ec4ed16bec0a559d2c670e83f716` |
| hq_voter.ko | 36808 | `7b517dd0f4c9368a9f12441e7f0bd1f19c79c5135503224ee25df0cfa2930f7a` |
| xm_adapter_class.ko | 38584 | `0db7aac6283323f90c0c5dbc0897128166c73bee3c427d907abefb1fce159f3e` |
| bq28z610.ko | 97248 | `eb7cda88ee00a3bc42ce762775a4d8348db8f0334e83235eceaf8cdbc2b3febb` |
| hq_cp_policy.ko | 47776 | `52c481adce2b8635b925bf9de263ec298a04ed69f74375a87d8ce6ca645f071b` |
| hq_pd_adapter.ko | 23880 | `dc018bfc7a3388cf6750aad12fd6fde03be5e26c8207223b37c5872ee7705572` |
| hq_qc_policy.ko | 33704 | `e6c171340a03edb854ea6a5a3ce9c1c5c42febfa938e6fb11c42200e868b7ee7` |
| main_chg.ko | 165008 | `fd3200bd159ef8a374e99b9f7f01d1b6093d679dd5a7b2e4cec2777527482ccd` |
| mt6358_battery.ko | 637808 | `6d49649da822a7049f3baf2f1295717fa5dc0de399279aa84bc22ca21315ef2d` |
| mtk_battery_manager.ko | 75816 | `1cdc36aca4b6cdaa7c4e2b4c7aab50f224902c5a8d2d7f59f54f44045b37262f` |
| mtk_chg_type_det.ko | 24680 | `7ce677312fe86c558aa704bf553e28595d5de2eab26ec7c2495439ddc8f991cf` |
| nu2115.ko | 68256 | `e62dfb7f1d44946167ccbf6ee7b15671861627ebf28f8f0abb0fe7f7745646c5` |
| sc8541_charger.ko | 44736 | `86d22653ca167f11c54e707c292426798ae19a7d9b30cdc6f320a6c15322b3ac` |
| soft_bc12.ko | 22304 | `cc98fd490cfeef2e362a8d9df6008b4e87b2b078abea2632d5089fb6dd9e966b` |
| subpmic_base.ko | 28520 | `0d8a2dce04a75445f41937e5dbc6d71ef4ae40364daef47d3cc6ccd58611b683` |
| subpmic_charger.ko | 83752 | `97238830148bf46d9056292121c1e97fa7c3f7f6e6128c87e0a36ba209a81687` |
| subpmic_chargerpump.ko | 17288 | `67ea93a683fb641b2c05d36048de2d3ae82bfc421fb4a535771b8153bba91812` |
| subpmic_cid.ko | 18040 | `a0dff165970dcd7e9016cd5d40739ce51d5b1e8da1498194c6c2a4974ad06e89` |
| subpmic.ko | 28224 | `5e2515c84416ba76c5edfffa15cc162567f6295df1be00557b62a49345b5f9ba` |
| subpmic_nu.ko | 129224 | `d39c6bcfcb10caf91068d9ff29db43e00171b1201d42cee869d71e351dd68dbc` |
| xm_chg_dfs.ko | 46640 | `8ec34f501a63c4b14adb78dbd7abb06b14111b7bfa9f61b5eefb5b5e5aeeb07e` |
| xm_pd_adapter.ko | 37928 | `c10e38ac1f850a57cd8badbf4d68c8a74d9527a9321175dd68225b7f57db2d0a` |

## Тест на телефоне (25.12, 2.27)

`vendor_boot-chg27.img` (`cf6af600…`, база — установленный `66105e90…`, ревью `install` OK)
прошит в `vendor_boot_a` из bootloader. Загрузился (2.27, слот `_a`), все 27 модулей в
`/proc/modules`, dmesg без kCFI/Oops/Unknown symbol (только 4 известных стоковых WARNING и
`mtk_peak_power_budget`), AVC 93, FATAL/ANR 0, `Charging` (USB, IBAT ~300 мА, VBAT 4.42 В),
`hq_jeita`/`hq_chg_manager`/`subpmic_charger` работают. Логи —
`~/projects/emerald-buildnotes/logs/phone/2026-12-25-0810-chg27/`. Бэкап/откат —
`/mnt/hdd/emerald-backups/chg-20261225/vendor_boot-current-installed.img` (`66105e90…`).

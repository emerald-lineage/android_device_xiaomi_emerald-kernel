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

**28.12, фикс турбо-зарядки (test_122_1):** все нужные struct-влияющие define продублированы во
все собираемые `build.sh` Kbuild hq_chg (`wave/charger_class` — `XIAOMI_SMART_CHG`,
`XM_FG_I2C_ERR`, `TCPC_CLASS`, `USB_POWER_DELIVERY`; `fuelgauge`, `charger_policy`,
`nu_charger/*`, `sc_charger/*`, `main_chg` — весь набор из 8; `b01/hq_chg/charger_class` и
`common` — копии заголовков без сборки). До правки `wave/charger_class` собирался с `TCPC_CLASS/USBPD`
(фикс #1), а провайдеры `chargerpump_ops` (`nu2115`, `sc8541_charger`,
`subpmic_chargerpump`) — без `XIAOMI_SMART_CHG`/`XM_FG_I2C_ERR`: структура ops была короче на
2 указателя, `get_cp_workmode` читал мусор → Oops при включении charge pump. Тест-образ
`/mnt/ssd/kernel-src/test-122-turbo/vendor_boot-turbo2.img` (`29f9e50a…`).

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
| hq_adapter_class.ko | 26616 | `a452495b0d74bed97137d051b3dd3725305d56a71e747411acebeefffe956f97` |
| hq_charger_class.ko | 46752 | `484fb3a998b9d3e4423e6ed387cdb9cd80ba933eaf70351e9451a8b3cc986840` |
| hq_cp_class.ko | 26120 | `5ff186d7794ebb587e392d6e98416d3c298a46aff7471e43f5fa7354b602be58` |
| hq_fg_class.ko | 21448 | `42649856ea0638cd075453764c70e1fea1c1e18a6343d208f08181eca7c98916` |
| hq_led_class.ko | 21680 | `bb18bb328321dce918c2c5bc10ccdc5d1f03249d44bea8d486b695b03c3c445d` |
| hq_notify.ko | 20016 | `655c7d45c7d1ac68ec4dc587b51eba3893630657cbfe7f8459c8d2b755ab3441` |
| hq_voter.ko | 41432 | `5483616399816a2d45198a12e337c19fd2830d93e654a5a89558674d6416f76a` |
| xm_adapter_class.ko | 51656 | `ce826ab3edad11668e22a77160978e5accc049b61a4e1440cdd706142eb02265` |
| bq28z610.ko | 111984 | `3b17e2db747c4d97ea9ba56997b7b42e257f3c37c0412e1a711fa86d8c628559` |
| hq_cp_policy.ko | 68536 | `39bb633d0697c711369518bb02a5e0747c34ec6d3faea151ea8e47ac8d89313a` |
| hq_pd_adapter.ko | 32808 | `73af19f8b57ca248d04fbc1bbe08b0fbe009848d34d5b17e204265b665d2b4c0` |
| hq_qc_policy.ko | 37096 | `3c26a28d8924177c617cb7dffe692cfc0a76da22ed3bfb4a56a8a809d17b7972` |
| main_chg.ko | 203088 | `f5403f19c2012db715edab252f9ce6ca14773397c46bd368f17fa7ba59d22710` |
| mt6358_battery.ko | 693488 | `d92d88d6468a0b2734ef71dc75e3c1987f0731213da86f3bc5ccfa03452e35fc` |
| mtk_battery_manager.ko | 109000 | `3073ecee15838c3c36f03f23c95a1f903515ce2d880dae0c1c24390697b1929e` |
| mtk_chg_type_det.ko | 31144 | `b425626356de1efd912ca2fc3658cb1ac89dccacbe23bbea20cafabe11bd334f` |
| nu2115.ko | 79016 | `7877dc9d76bfeb3c335d92e70585d076d78de4aaf3ab2624c7f1e63ac422ab6d` |
| sc8541_charger.ko | 53304 | `b15d986b6fd658f4a085f029d7986337239f466c177b3681fa241fb6d3798db5` |
| soft_bc12.ko | 26304 | `44b41782741c30f2a4e2e47f57822128146ce0e62edf37cfd57def99e1d80182` |
| subpmic_base.ko | 29784 | `a6c72892b17214a067681ab9ad19f4c52b000260a46026a9d9d231eb0f6a24fd` |
| subpmic_charger.ko | 114224 | `620efadc6197d9ea8086edddcc80dba12622c4aac9df8cbe0047782df34474dd` |
| subpmic_chargerpump.ko | 20232 | `16effb3f3d72600a424afc40cb11e0929a883b9ae60a1ef65765b14d4209fc18` |
| subpmic_cid.ko | 33744 | `7720ffb0b9d609ba796a523f6f9634a42d4a57c73f42aa57490025c320cfb821` |
| subpmic.ko | 29800 | `5431494d3e6d622d3a042267207191ed274afd9b4b509968c4519f1bea2deae5` |
| subpmic_nu.ko | 142592 | `a892260fa0b0d22a5f6bf725af1254b6b18913748c266e650f1d8376709db358` |
| xm_chg_dfs.ko | 74752 | `05d74c53a0602fc37d11485a85a97ed170dd37021f7d67bb3dadd0d92eb5d3d6` |
| xm_pd_adapter.ko | 48784 | `8da69c0e7b99b1616e39074943b1890fbfe4388b439052cdedb8d5d8917a0747` |

## Тест на телефоне (25.12, 2.27)

`vendor_boot-chg27.img` (`cf6af600…`, база — установленный `66105e90…`, ревью `install` OK)
прошит в `vendor_boot_a` из bootloader. Загрузился (2.27, слот `_a`), все 27 модулей в
`/proc/modules`, dmesg без kCFI/Oops/Unknown symbol (только 4 известных стоковых WARNING и
`mtk_peak_power_budget`), AVC 93, FATAL/ANR 0, `Charging` (USB, IBAT ~300 мА, VBAT 4.42 В),
`hq_jeita`/`hq_chg_manager`/`subpmic_charger` работают. Логи —
`~/projects/emerald-buildnotes/logs/phone/2026-12-25-0810-chg27/`. Бэкап/откат —
`/mnt/hdd/emerald-backups/chg-20261225/vendor_boot-current-installed.img` (`66105e90…`).

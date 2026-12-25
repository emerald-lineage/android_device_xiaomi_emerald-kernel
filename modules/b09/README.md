# b09 — волна B09: 12 модулей IOMMU/TCPC/USB из исходников (25.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules aca9354`). Один модуль идёт в `vendor_dlkm/` (`iommu_gz`, через
`device/xiaomi/emerald/patch-images.py`), одиннадцать — в `vendor_ramdisk/` (пакуются сборкой).
Стоковые `.ko` для сверки — `stock-vramdisk` и `stock-dlkm/lib/modules`.

## Состав

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI (op) / эксп. / depends) |
|---|---|---|---|---|
| `iommu_debug` | vendor_ramdisk | `drivers/misc/mediatek/iommu/{iommu-debug,mtk-smmu-ela}.c` | 494440 / `397a88a680bb08191f1903ac2872c85dc6f86c69e888bf1619009fa5312b7f47` | OK: 51/51, 69/70 (1), 19/19, `aee_aed,mrdump` |
| `iommu_gz` | vendor_dlkm | `drivers/misc/mediatek/iommu/{iommu_gz_dummy,iommu_gz_sec,iommu_pseudo}.c` | 34992 / `fa04dc0e9f7aec949fea41e9b71f0596c080c0d98c2c66e4e36524994b41ec3f` | OK: 28/28, 18/21 (0), 5/5, `gz_tz_system` |
| `pd_dbg_info` | vendor_ramdisk | `drivers/misc/hq_typec/tcpc/pd_dbg_info.c` | 20728 / `baf6659b7457287e988af540bd6621ed91c6a43cec0adbbf2cf3fabc310657e6` | OK: 22/22, 8/8 (0), 3/3, — |
| `phy-generic` | vendor_ramdisk | `Xiaomi_Kernel_OpenSource/drivers/usb/phy/phy-generic.c` | 25368 / `0c826c0f3d65ee27447e5d6c82e3a28f848d2a0bf5f734f476f97be12148c28d` | OK: 32/32, 14/14 (0), 6/6, — |
| `rt_pd_manager` | vendor_ramdisk | `.../tcpc/rt_pd_manager.c` | 30504 / `520164ccd338c6518b4622cc455b856d87cbf0df13a2ed9458758019d116c986` | OK: 37/37, 12/12 (0), 0/0, `hq_charger_class,tcpc_class` |
| `rt-regmap` | vendor_ramdisk | `.../tcpc/rt-regmap.c` | 65520 / `4ff1374ef0cfc0a3ee447db87ca266ef09c1f46d9c68e03215dd81f44cb13c6e` | OK: 41/41, 38/41 (1), 17/17, — |
| `tcpc_ba41a` | vendor_ramdisk | `.../tcpc/tcpc_ba41a.c` (+ `rt1711_pd_reset` из стока) | 149552 / `5af6cf3add72d8c075bf4dd87ef5b2315b34aaa99b01b8ddcef0bef45320e3f5` | OK: 52/52, 47/48 (2), 4/4, `tcpc_class,pd_dbg_info` |
| `tcpc_class` | vendor_ramdisk | `.../tcpc/{tcpci_*,tcpm,pd_*}.c` (36 файлов, + `tcpci_pd_reset` из стока) | 433704 / `b263ebdc53d35c82760887281b8f9742883415254c4f614deb1ae41fbaf460cd` | OK: 84/84, 602/609 (0), 113/113, `pd_dbg_info` |
| `tcpci_late_sync` | vendor_ramdisk | `.../tcpc/tcpci_late_sync.c` | 12264 / `c286deaeca41ab49e2e3cb13ba105423552486522c189d1e97edc04b69baca93` | OK: 5/5, 2/2 (0), 0/0, `tcpc_class` |
| `tcpc_nu6601` | vendor_ramdisk | `.../tcpc/tcpc_nu6601.c` | 63944 / `b62acbe8ad0ea4eb8447081df0f7f439b3d959a91fe043c453b247d944f0c3e8` | OK: 64/64, 40/43 (1), 2/2, `tcpc_class,pd_dbg_info` |
| `tcpc_sc660x` | vendor_ramdisk | `.../tcpc/tcpc_sc660x.c` (+ `rt1711_pd_reset` и `richtek,rt1711h` из стока) | 49024 / `1bb780c9819994ce933a19c47663a22a6b03cee0e86bc15ab34df24fae5ebcca` | OK: 46/46, 40/40 (2), 0/0, `tcpc_class` |
| `usb_meta` | vendor_ramdisk | `drivers/misc/mediatek/usb/usb_meta/usb_meta.c` | 71936 / `48b602b7d16d520f2d31ff8f22752a1df13a4cf6f6d5e8b871ea47884deb1c19` | OK: 72/72, 52/52 (1), 0/0, — |

Все 12/12 **OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0 (в скобках — отличия только
по опкодам), экспортные CRC равны стоку (`patch_exports_to_stock.py`: `iommu_debug` 3, `phy-generic` 5,
`rt-regmap` 2, `tcpc_class` 110, `tcpc_nu6601` 1; остальные 0), `depends` совпадает со стоком.

## Отличия конфигурации и грабли

- **`CONFIG_DEVICE_MODULES_MTK_SMI=1`** (в `mgk_defs.mk`): без него `<soc/mediatek/smi.h>` берёт
  ветку-заглушку без `struct mtk_smi_larb_iommu` — `mtk_iommu.h` не компилируется.
- **`iommu_debug`, `iommu_gz`:** сток собран с `CONFIG_DEVICE_MODULES_ARM_SMMU_V3` выключенным
  (`-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3`), иначе `iommu_debug` тянет `mtk_smmu_tbu_data_get`/
  `mtk_smmu_rpm_get/put` (нет в стоке), а `iommu_gz` не включает `iommu_pseudo.c`. `iommu_debug`:
  `-UCONFIG_MTK_IOMMU_MISC_DBG` (сток — модуль, не `IS_BUILTIN`); исходные `#include "../../../iommu/..."`
  разрешаются симлинком `drivers/iommu -> $DMP/drivers/iommu` (создаёт `build.sh`);
  `iommu_gz` — пути `geniezone/public` (`kree/`, `tz_cross/`) и `trusted_mem`.
- **`usb_meta`:** `-UCONFIG_MTK_USB_META` (в стоке модуль, `IS_BUILTIN` выключен); include
  `u_fs.h`/`f_mass_storage.h` из `drivers/usb/gadget/function`.
- **TCPC:** `-DCONFIG_PD_DBG_INFO=1` (сток `PD_DBG_INFO=m`), `-UCONFIG_MTK_TYPEC_WATER_DETECT`
  (в стоке `tcpc_class` вода выключена: нет `get_boot_mode`/water-функций). `CONFIG_RT_REGMAP`
  **не** включается у `tcpc_ba41a`/`tcpc_sc660x` — сток использует прямые I2C-вызовы и не зависит от
  `rt-regmap`; сам `rt-regmap` собирается отдельным модулем. `rt_pd_manager` — сток с
  `CONFIG_HUAQIN_CHARGER_MANAGER=1`, `CONFIG_MTK_CHARGER` выключен (`-UCONFIG_MTK_CHARGER`):
  `charger_find_dev_by_name`/`charger_set_otg` из `hq_charger_class`.
- **`tcpci_pd_reset` (сток 305 vs tanzanite aca9354):** стоковый `tcpc_class` экспортирует
  `tcpci_pd_reset` (его импортирует `main_chg`), а в tanzanite-снимке функции нет. В исходник
  добавлено: поле `pd_reset` в конце `struct tcpc_ops` (offset 0x128, как в стоке), функция
  `tcpci_pd_reset()` + `EXPORT_SYMBOL` в `tcpci.c`; в `tcpc_ba41a.c` и `tcpc_sc660x.c` —
  `rt1711_pd_reset()` (запись 0xA0=1 + `pr_info("rt1711_pd_reset\n")`) и `.pd_reset = rt1711_pd_reset`.
  У `tcpc_nu6601` в стоке `pd_reset` не задаётся (`NULL`) — в `ops` не добавлен.
- **`tcpc_sc660x` — `richtek,rt1711h` в `of_match_table`:** в tanzanite-снимке стока совместимого
  `richtek,rt1711h` нет (только `southchip,sc660x`), а на телефоне реальный TCPC сидит на узле
  `5-0062` с `compatible = "richtek,rt1711h"` (второй узел `5-0063` — тестовый `southchip,sc660x`).
  Без него драйвер не привязывается к 5-0062, `type_c_port0` не регистрируется, `rt_pd_manager`
  и `pd_adapter` бесконечно уходят в deferred probe (поймано на первом тесте B09). Добавлено
  `{.compatible = "richtek,rt1711h",}` — как в стоковом `.rodata` модуля.
- **Прочие отличия исходника от стока (не влияют на ABI):** в сборке есть локальные
  `ba41a_parse_dt`/`sc660x_parse_dt`/`nu6601_parse_dt`/`nu6601_pd_reset`/`nu6601_dump_rx_reg`
  и `pd_parse_pdata*`, которых нет в стоке; все общие функции и импорты совпадают (real-diff 0).

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b09/build.sh
```

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b09-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

12/12 OK. Тестовые образы, проверка на телефоне —
`~/projects/emerald-buildnotes/reports/task-B09-iommu-tcpc-usb-wave.md`.

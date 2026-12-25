# b01 — волна B01: 12 модулей platform-mtk из исходников (25.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules`). Десять модулей идут в `vendor_ramdisk/` (`mt6789_dcm`,
`mtk-cmdq-drv-ext`, `mtk_dcm`, `mtk-dvfsrc`, `mtk-mbox`, `mtk-mmdvfs`, `mtk-scpsys`,
`mtk-scpsys-bringup`, `mtk-scpsys-mt6789`, `mtk-socinfo`), три — в `vendor_dlkm/`
(`mtk-dvfsrc-start`, `mtk-mbox`, `mtk-pm-domain-disable-unused`); `mtk-mbox` лежит в обоих
разделах, как в стоке. Стоковые `.ko` для сверки — `stock-dlkm/lib/modules` и `stock-vramdisk`.

## Состав

| Модуль | Раздел | Источник (tanzanite DMP) | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `mt6789_dcm` | vendor_ramdisk | `drivers/misc/mediatek/dcm/mt6789_dcm_{internal,autogen}.c` | 36456 / `176fc6ac00732b646dceeb59b0cee78cb9fe654a6d4efdfeeae354a72e794189` | OK: 11/11, 52/52 (0), 0/0, `mtk_dcm` |
| `mtk-cmdq-drv-ext` | vendor_ramdisk | `drivers/misc/mediatek/cmdq/mailbox/{mtk-cmdq-mailbox-ext,mtk-cmdq-helper-ext,cmdq-util}.c` | 487152 / `5ecf815323d06dc7c66dfcffeb0baa46a3c23cc61bdf6716f21a6ff711e63fd5` | RISK: 135/135, 337/337 (8 опкодов, +2 локальные), 259/259, зависит от `device-apc-common` (в стоке modinfo `device-apc-common-legacy`) |
| `mtk_dcm` | vendor_ramdisk | `.../dcm/mtk_dcm.c` | 26384 / `dbab21e6bcdf37fa2d9d09019fa69885d734417c50e02ccc244a4773c36f4e30` | OK: 11/11, 14/14 (1), 5/5, — |
| `mtk-dvfsrc` | vendor_ramdisk | `drivers/soc/mediatek/mtk-dvfsrc.c` | 99288 / `f0ea17c86fa9e5e8dc8389af05155f58ed857550ad0e7134cd3c24bd74dcd126` | OK: 49/49, 92/92 (0), 12/12, — |
| `mtk-dvfsrc-start` | vendor_dlkm | `drivers/soc/mediatek/mtk-dvfsrc-start.c` | 15000 / `98606e3b5b8e21ac086d45eb8c8d35033d8f5da528f64b33f8117a6c6daab3fd` | OK: 11/11, 4/4 (0), 0/0, `mtk-dvfsrc` |
| `mtk-mbox` | оба | `drivers/soc/mediatek/mtk-mbox.c` | 60000 / `84c790bc53fdb6087aca0b4197d77138f1537266553a3b4cd07964b03e43cbbd` | OK: 32/32, 49/49 (0), 27/27, — |
| `mtk-mmdvfs` | vendor_ramdisk | `drivers/soc/mediatek/mtk-mmdvfs.c` | 56712 / `2633b77e226732eeae56f963f0cf041234fad64b605bf3fa9671985453de8eac` | OK: 49/49, 30/30 (0), 13/13, `mmprofile,mtk-smi-dbg` |
| `mtk-pm-domain-disable-unused` | vendor_dlkm | `drivers/soc/mediatek/mtk-pm-domain-disable-unused.c` | 13176 / `d8a2e2578e418b8c6f8e40e7cb9156315b05f6e5bfd1a3074b00fb593c30cf38` | OK: 4/4, 3/3 (0), 0/0, — |
| `mtk-scpsys` | vendor_ramdisk | `drivers/soc/mediatek/mtk-scpsys.c` | 130960 / `da264b7b10aa7a0c91469ea29628cb89b56cacdb27e2ea0b4567a041637cc300` | OK: 52/52, 37/37 (0), 8/8, `clk-common` |
| `mtk-scpsys-bringup` | vendor_ramdisk | `drivers/soc/mediatek/mtk-scpsys-bringup.c` | 15600 / `1d18a98824e8461e0786b6d18f6266567a592c6e410f3e6940e7b0c590b59bdf` | OK: 11/11, 6/6 (0), 0/0, — |
| `mtk-scpsys-mt6789` | vendor_ramdisk | `drivers/soc/mediatek/mtk-scpsys-mt6789.c` | 26160 / `51becea0631fa4eb8d0175949adffe6d3bbcf09a6cd0e5be7b3e2a3918f2b2f0` | OK: 8/8, 3/3 (0), 0/0, `mtk-scpsys` |
| `mtk-socinfo` | vendor_ramdisk | `drivers/soc/mediatek/mtk-socinfo.c` | 14544 / `2580e08018b8eee4b102fd1695082225c659b10a97b4fe269278d3fb718d8ca9` | OK: 10/10, 2/2 (0), 0/0, — |

11/12 **OK**; `mtk-cmdq-drv-ext` **RISK** только по строке `depends`: стоковый модуль собран
с именем `device-apc-common-legacy` в графе сборки (самого модуля в образе нет — там
`device-apc-common.ko`, который экспортирует `register_devapc_vio_callback`), наш modpost
пишет фактический модуль-поставщик `device-apc-common`. Импорты 135/135 (все CRC равны
стоку), экспорты 259/259 (CRC пропатчены `patch_exports_to_stock.py`: 143), kCFI common
337/337 real-diff 0, `cmdq_core_reset`/`cmdq_pkt_err_irq_dump` — статические функции,
в стоке заинлайнены (в нашем — отдельные локальные символы, kCFI не ломают).

Экспортные CRC (`patch_exports_to_stock.py`): `mtk-cmdq-drv-ext` 143, `mtk-dvfsrc` 6,
`mtk-scpsys` 4, `mtk-mbox` 2, остальные 0.

## Отличия конфигурации и грабли

- **`mtk-cmdq-drv-ext`:** обязательны `-DCONFIG_DEVICE_MODULES_MTK_DEVAPC=1` (иначе не
  импортируется `register_devapc_vio_callback` и depends без `device-apc-*`) и
  `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3` (в стоковом модуле нет `smmu_v3_enabled`,
  `mtk_smmu_get_shared_device` и `of_find_compatible_node`; при включённом SMMUv3
  они тянутся из GKI-заголовка). Плюс `CMDQ_SECURE_MTEE_SUPPORT/CMDQ_SECURE_SUPPORT/
  CMDQ_SECURE_CPR_SUPPORT/CMDQ_DCACHE_INVAL` и `CONFIG_CMDQ_MMPROFILE_SUPPORT` из
  `BUILD.bazel`/Makefile, include-пути iommu/mminfra/vcp/geniezone/mrdump.
- **`mtk-socinfo` и `mtk-scpsys`:** исходники из `MTK_kernel_device_modules` (не из
  `Xiaomi_Kernel_OpenSource`, как было указано в `status.tsv`): в XOS другие версии
  (`mtk-socinfo.c` 2023 с nvmem и 199 строк, `pmdomain/mtk-scpsys.c` 1144 строки без
  экспортов `init_scp`/`mtk_register_power_domains`/`__mminfra_hwv_power_ctrl`).
- **`mtk-mbox`:** один и тот же `.ko` в обоих разделах, как в стоке: `vendor_ramdisk`
  (основная загрузка и recovery) и `vendor_dlkm` (модуль в списке `vendor_dlkm`).
  `mtk-dvfsrc-start` и `mtk-pm-domain-disable-unused` — тоже `vendor_dlkm`.
- **`mtk-scpsys`:** нужен `-I$(DMP)/drivers/clk/mediatek` (`clkchk.h`), `-I$(src)` для
  `scpsys.h`/`mtk-scpsys.h`; `mtk-mmdvfs` — `-I$(DMP)/drivers/misc/mediatek/mmp`
  (`mmprofile.h`), `mmprofile`/`mtk-smi-dbg` берутся из `KBUILD_EXTRA_SYMBOLS`.
- **`mtk_dcm`/`mt6789_dcm`:** заголовки `include/*.h` положены рядом с `.c` и подключены
  `-I$(src)`; флаг `CONFIG_MTK_DCM_MT6789=1` уже в `mgk_defs.mk`.

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b01/build.sh
```

`src/` — 31 файл из tanzanite `MTK_kernel_device_modules` (dcm, cmdq/mailbox,
soc/mediatek), `mk/` — 12 Makefile, `common.mk`/`mgk_defs.mk` (копия B12), `build.sh`.
Сборка в юните `emerald-kernel-mod` (~13 с, пик 232 МБ), выходы —
`/mnt/ssd/kernel-src/b01-build/stripped/*.ko`.

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b01-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

11/12 OK, `mtk-cmdq-drv-ext` RISK только по `depends` (см. выше).

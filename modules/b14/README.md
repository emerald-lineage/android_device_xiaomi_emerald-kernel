# b14 — волна B14 (группа other), 3 подпачки (12/12 tested): собраны, сверены, прошиты и проверены на телефоне

Статус: **B14 — 12/12 `tested` (собраны/сверены, в дереве, прошита и проверена
на телефоне 26.12.2026; PASS, регрессий нет).**
Подпачка 1 (5/5 OK, аудит `commit` OK, штамп `64bf73fe7daf9728429473b8`),
подпачка 2 (5/5 OK, пересборка 26.12.2026 16:07, `BUILD_OK`), подпачка 3
(2/2 OK, сборка 26.12.2026 16:18, `BUILD_OK`). Модули подпачки 1 (все
`vendor_ramdisk`): `mtk_wdt`, `nvmem_mt635x_efuse`, `nvmem_mtk_devinfo`,
`phy_mtk_tphy`, `mtk_uart_apdma`. Модули подпачки 2: `mtk_smi`
(`vendor_ramdisk`), `mtk_vcodec_common`, `mtk_vcodec_sys_api`, `perf_common_v`,
`mtk_vcu` (`vendor_dlkm`). Модули подпачки 3: `mtk_vcodec_dec`,
`mtk_vcodec_enc` (`vendor_dlkm`). Подготовка — `prep-sub1.md`, `prep-sub2.md`,
`prep-sub3.md`, сборка/сверка — лог `build-20261226.log`; `.ko` сохранены в
`sub1-ko/`, `sub2-ko/`, `sub3-ko/` (в `stripped/` сейчас только `.ko` подпачки
3: `mtk-vcodec-dec.ko`, `mtk-vcodec-enc.ko`).
Волна B14 (batch B14, 12 модулей, группа `other`): `mtk_smi`, `mtk_uart_apdma`,
`mtk_vcodec_common`, `mtk_vcodec_dec`, `mtk_vcodec_enc`, `mtk_vcodec_sys_api`,
`mtk_vcu`, `mtk_wdt`, `nvmem_mt635x_efuse`, `nvmem_mtk_devinfo`,
`perf_common_v`, `phy_mtk_tphy`. Стенд — `/mnt/ssd/kernel-src/b14-build/`
(`mods/`, `stripped/`, `verify/`), лог `build-20261226.log`.

**Состав подпачки 1 (5 модулей, собрана 26.12.2026):** все `vendor_ramdisk` —
`mtk_wdt` (`mtk_wdt.ko`, dep —), `nvmem_mt635x_efuse` (`nvmem-mt635x-efuse.ko`,
modinfo `name=nvmem_mt635x_efuse`, dep —), `nvmem_mtk_devinfo`
(`nvmem_mtk-devinfo.ko`, modinfo `name=nvmem_mtk_devinfo`, dep —), `phy_mtk_tphy`
(`phy-mtk-tphy.ko`, dep —), `mtk_uart_apdma` (`mtk-uart-apdma.ko`, dep `irq-dbg`,
эксп. 22/22).

## Состав волны (план 3 подпачек)

- **Подпачка 1 (5 модулей, 5/5 OK)** — `mtk_wdt`, `nvmem_mt635x_efuse`,
  `nvmem_mtk_devinfo`, `phy_mtk_tphy`, `mtk_uart_apdma` (все `vendor_ramdisk`).
- **Подпачка 2 (5 модулей, 5/5 OK, собрана 26.12.2026)** — `mtk_smi`
  (`vendor_ramdisk`), `mtk_vcodec_common`, `mtk_vcodec_sys_api`,
  `perf_common_v`, `mtk_vcu` (`vendor_dlkm`).
- **Подпачка 3 (2 модуля, 2/2 OK, собрана 26.12.2026 16:18)** — `mtk_vcodec_dec`
  (`mtk-vcodec-dec.ko`), `mtk_vcodec_enc` (`mtk-vcodec-enc.ko`) — оба
  `vendor_dlkm`, большие.

## Таблица verify (подпачка 1, 5/5 OK)

| Модуль | Раздел | stripped .ko | размер (сток) | sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|---|
| `mtk_wdt` | vendor_ramdisk | `mtk_wdt.ko` | 25232 (26016) | `8535b3c4eadcc249bfd8c5cdd4ddca2253ecf92b6642f46d667c7c9d95e4b3f8` | OK: 25/25, 15/15 real-diff 0, 0/0, — |
| `nvmem_mt635x_efuse` | vendor_ramdisk | `nvmem-mt635x-efuse.ko` | 26304 (26552) | `fd1d155ca54cc74dcbacc8d2d8bcec58ac8af450ecb65d5e0851e88dc5f0a6f2` | OK: 32/32, 6/6 real-diff 0, 0/0, — |
| `nvmem_mtk_devinfo` | vendor_ramdisk | `nvmem_mtk-devinfo.ko` | 16080 (16280) | `babcc9d3c03751f5f542c7344561f774b663c378a9c999d698675fe4a6d5c248` | OK: 10/10, 4/4 real-diff 0, 0/0, — |
| `phy_mtk_tphy` | vendor_ramdisk | `phy-mtk-tphy.ko` | 64216 (61656) | `7e9934c698a8913709ac9b0e8f943ed3278d8efaa73a93b0941c4d43c4f11b76` | OK: 56/56, 43/44 real-diff 0 (only_built 5, only_stock 1 `u2_phy_props_set`, 1 opcode_diff), 0/0, — |
| `mtk_uart_apdma` | vendor_ramdisk | `mtk-uart-apdma.ko` | 76968 (77768) | `0068c89d7c235d05b4260139b0f6f12da9613629ad4e5749baf150dd6beaa8c3` | OK: 69/69, 45/45 real-diff 0 (1 opcode_diff `mtk_uart_apdma_parse_peri`), 22/22, `irq-dbg` |

**5/5 OK**: импорты 100 % (CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(0/0, у `mtk_uart_apdma` 22/22), `depends` и modinfo совпадают со стоком.
`patch_exports_to_stock.py`: 0 CRC у `mtk_wdt`/`nvmem-*`/`phy-mtk-tphy`, 8 CRC
у `mtk-uart-apdma` (`mtk_save_uart_apdma_reg`, `mtk_uart_apdma_data_dump`,
`mtk_uart_apdma_end_record`, `mtk_uart_apdma_start_record`,
`mtk_uart_get_apdma_rpt`, `mtk_uart_get_apdma_status`, `mtk_uart_rx_setting`,
`mtk_uart_set_apdma_status`). `patch_depends_to_stock.py`: порядок совпал у всех
5 (у `mtk_uart_apdma` — `irq-dbg`). Собранные `.ko` лежат в `sub1-ko/` стенда;
`.ko` подпачек 1–3 разложены в дерево (`vendor_ramdisk/`, `vendor_dlkm/`) и
закоммичены (коммиты `bc15271`, `d98c311`).

## Таблица verify (подпачка 2, 5/5 OK)

| Модуль | Раздел | stripped .ko | размер (сток) | sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|---|
| `mtk_smi` | vendor_ramdisk | `mtk-smi.ko` | 391160 (392512) | `adefe7f8bf2ae7d09107f669280b2a61999679ddadbf976152829ee35bb08530` | OK: 65/65, 68/68 real-diff 0 (only_built 1 `dump_smi_sysram_common`, opcode_diff 1 `readl`), 32/32, `aee_aed,clk-common` |
| `mtk_vcodec_common` | vendor_dlkm | `mtk-vcodec-common.ko` | 156840 (157072) | `6b571941975cac8d8ea3843180a2ce3c172f805550a156a5b400a4d3dbdb626f` | OK: 79/79, 69/69 real-diff 0, 78/78, — |
| `mtk_vcodec_sys_api` | vendor_dlkm | `mtk-vcodec-sys-api.ko` | 12496 (12688) | `fe957966bfc575e316eacc065ebf73bf7e6d8cb1054b4031cd2f1830b13566bb` | OK: 4/4, 2/2 real-diff 0, 0/0, `mtk-vcodec-common,vip_engine` |
| `perf_common_v` | vendor_dlkm | `perf_common_v.ko` | 13056 (13256) | `122f1185687adf43f96224b930035c10654edca194e16edbceedfd1d01f9c782` | OK: 4/4, 4/4 real-diff 0, 0/0, `mtk_perf_common` |
| `mtk_vcu` | vendor_dlkm | `mtk-vcu.ko` | 162712 (166808) | `49aebefa5859a538de98d5d92a1d0110fce7487b7ce78f6bc3ce2edbe80326c0` | OK: 126/126, 59/59 real-diff 0 (only_built 1 `vcu_get_disp_mapped_iova`, opcode_diff 1 `mtk_vcu_allocation`), 15/15, `aee_aed,mtk-vcodec-common,mtk-cmdq-drv-ext,cmdq-sec-drv,iommu_gz,mtk_sec_heap` |

**5/5 OK (итого подпачки 1–2 — 10/10 OK):** импорты 100 % (CRC равны стоку),
kCFI real-diff 0, экспорты совпадают (у `mtk_smi` 32/32, у `mtk_vcodec_common`
78/78, у `mtk_vcu` 15/15, у `mtk_vcodec_sys_api`/`perf_common_v` 0/0), `depends`
и modinfo совпадают со стоком. `patch_exports_to_stock.py`: 23 CRC у `mtk-smi`,
35 CRC у `mtk-vcodec-common`, 0 у `mtk-vcodec-sys-api`/`perf_common_v`, 11 у
`mtk-vcu`. `patch_depends_to_stock.py`: порядок совпал у всех 5 (`aee_aed,clk-common`;
`—`; `mtk-vcodec-common,vip_engine`; `mtk_perf_common`;
`aee_aed,mtk-vcodec-common,mtk-cmdq-drv-ext,cmdq-sec-drv,iommu_gz,mtk_sec_heap`).
`mtk-smi`, `mtk-vcodec-common`, `mtk-vcodec-sys-api`, `perf_common_v`,
`mtk-vcu` — json в `verify/{mtk-smi,mtk-vcodec-common,mtk-vcodec-sys-api,perf_common_v,mtk-vcu}.json`.
Собранные `.ko` подпачки 2 лежат в `sub2-ko/` стенда (`mtk-smi.ko`,
`mtk-vcodec-common.ko`, `mtk-vcodec-sys-api.ko`, `perf_common_v.ko`,
`mtk-vcu.ko`); `.ko` разложены в дерево (`vendor_dlkm/`) и закоммичены.
Подпачка 2 прошита и проверена на телефоне в составе B14 (см. «Проверка на
телефоне»).

## Таблица verify (подпачка 3, 2/2 OK)

| Модуль | Раздел | stripped .ko | размер (сток) | sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|---|
| `mtk_vcodec_dec` | vendor_dlkm | `mtk-vcodec-dec.ko` | 499520 (500816) | `f738ec6e9421cb76e01cbf96ac024db35adcb8c2905b247f763c4f86ae5d7e6a` | OK: 242/242, 199/199 real-diff 0, 0/0, `mtk-vcodec-common,iommu_gz,system_heap,mtk_sec_heap,mtk-smi-dbg,iommu_debug,mtk_slbc,thermal_interface,mtk-icc-core` |
| `mtk_vcodec_enc` | vendor_dlkm | `mtk-vcodec-enc.ko` | 475608 (477240) | `7fcbccc7a2e599ae14ba944d5da33e644c47440242aec5239cc0782f47b6c83b` | OK: 212/212, 177/177 real-diff 0, 0/0, `mtk-vcodec-common,iommu_gz,system_heap,mtk_sec_heap,mtk_slbc,mtk-smi,mtk-smi-dbg,iommu_debug,thermal_interface,mtk-icc-core` |

**2/2 OK (итого B14 — 12/12 OK):** импорты 100 % (CRC равны стоку: dec 242/242,
enc 212/212), kCFI real-diff 0 (199/199 и 177/177), экспорты 0/0, `depends` и
modinfo совпадают со стоком. `patch_exports_to_stock.py`: 0 CRC у обоих (в
стоке нет экспортов); `patch_depends_to_stock.py`: порядок совпал у обоих
(`depends order ok`). `verify/{mtk-vcodec-dec,mtk-vcodec-enc}.json`; `.ko`
лежат в `stripped/` и `sub3-ko/`. `.ko` разложены в дерево (`vendor_dlkm/`) и
закоммичены. Подпачка 3 прошита и проверена на телефоне в составе B14 (см.
«Проверка на телефоне»).

## Состав и источники (подпачка 3)

Источники — tanzanite 6.12, `src/MTK_kernel_device_modules/drivers/media/platform/
mtk-vcodec/` (MTK-вариант; в `status.tsv` `source_path` ошибочно указывает
`Xiaomi_Kernel_OpenSource/.../vcodec/{decoder,encoder}` — upstream-раскладка;
`status.tsv` не правился): dec — `mtk_vcodec_dec.c`, `mtk_vcodec_dec_drv.c`,
`mtk_vcodec_dec_pm.c`, `mtk_vcodec_dec_slc.c`, `vdec_drv_if.c`,
`vdec/{vdec_common_if,vdec_vcu_if}.c`,
`vdvfs_vqos/{mtk_vcodec_dec_pm_plat,vcodec_dvfs}.c`; enc —
`mtk_vcodec_enc.c`, `mtk_vcodec_enc_drv.c`, `mtk_vcodec_enc_pm.c`,
`venc_drv_if.c`, `venc/{venc_common_if,venc_vcu_if}.c`,
`vdvfs_vqos/{mtk_vcodec_enc_pm_plat,vcodec_dvfs}.c` + flat `*.h` (уже в `src/`).
Детали, обоснование флагов и аудит include — `prep-sub3.md`. `*_shipped`
не требуются; `vcodec_dvfs.c` общий для dec/enc и собирается в каждом модуле
независимо.

| Модуль | Раздел | KO | сток | src_subtree | mk / объекты / флаги |
|---|---|---|---|---|---|
| `mtk_vcodec_dec` | vendor_dlkm | `mtk-vcodec-dec.ko` | `stock-dlkm/lib/modules/mtk-vcodec-dec.ko` (500816, `d13e30c6…`), имп. 242 / эксп. 0, depends `mtk-vcodec-common,iommu_gz,system_heap,mtk_sec_heap,mtk-smi-dbg,iommu_debug,mtk_slbc,thermal_interface,mtk-icc-core` | `drivers/media/platform/mtk-vcodec/` (9 `.c` + подкаталоги `vdec/`, `vdvfs_vqos/`) | `obj-m := mtk-vcodec-dec.o`; 9 объектов `mtk-vcodec-dec-y`; `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3`; `-I$(src)` + `mtk-vcu`, `heaps`, `slbc`, `smi`, `iommu`, `trusted_mem`, `geniezone/public`, `arm-smmu-v3`, `mtk-interconnect`, `thermal/mediatek`, `vcp/rv_v2`, `vcp/include`, `sched`, `include/{linux/,}soc/mediatek`, mt-plat |
| `mtk_vcodec_enc` | vendor_dlkm | `mtk-vcodec-enc.ko` | `stock-dlkm/lib/modules/mtk-vcodec-enc.ko` (477240, `60aa324f…`), имп. 212 / эксп. 0, depends `mtk-vcodec-common,iommu_gz,system_heap,mtk_sec_heap,mtk_slbc,mtk-smi,mtk-smi-dbg,iommu_debug,thermal_interface,mtk-icc-core` | `drivers/media/platform/mtk-vcodec/` (8 `.c` + `venc/`, `vdvfs_vqos/`) | `obj-m := mtk-vcodec-enc.o`; 8 объектов `mtk-vcodec-enc-y`; те же флаги/include (`-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3`, `trusted_mem`, `geniezone/public` и др.) |

## Состав и источники (подпачка 2)

Источники — tanzanite 6.12, `src/MTK_kernel_device_modules/...` и
`src/MTK_kernel_modules/perf_common_cus/...`; детали — `prep-sub2.md`. В
`src/` также перенесены предсобранные `*_cfi_only.o_shipped` + пустые
`.perf_common_{api,hook}_cfi_only.o.cmd_shipped` (в tanzanite исходников
`perf_common_api.c`/`perf_common_hook.c` нет).

| Модуль | Раздел | KO | сток | src_subtree | mk / объекты / флаги |
|---|---|---|---|---|---|
| `mtk_smi` | vendor_ramdisk | `mtk-smi.ko` | `stock-vramdisk/mtk-smi.ko` (392512, `2c9dcc6c…`), имп. 64 / эксп. 31, depends `aee_aed,clk-common` | `drivers/memory/mtk-smi.c` | `obj-m := mtk-smi.o`; `-I$(src) -I$(DMP)/drivers/memory -I.../include/mt-plat -I.../mme -I.../mminfra -I.../clk/mediatek`; MME/SMI_DEBUG/MMINFRA не заданы, `AEE_FEATURE=1`, `ARM64=y` |
| `mtk_vcodec_common` | vendor_dlkm | `mtk-vcodec-common.ko` | `stock-dlkm/lib/modules/mtk-vcodec-common.ko` (157072, `615a8fe7…`), имп. 78 / эксп. 77, depends —, import_ns `DMA_BUF` | `drivers/media/platform/mtk-vcodec/{mtk_vcodec_util.c,mtk_vcodec_util_api.c,mtk_vcodec_intr.c,mtk_vcodec_fence.c}` + 27 `.h` | `mtk-vcodec-common-y := mtk_vcodec_util.o mtk_vcodec_util_api.o mtk_vcodec_intr.o mtk_vcodec_fence.o`; `-UCONFIG_MTK_AEE_FEATURE`; `-I$(src)` + `mtk-vcu`, `videogo`, `heaps`, `slbc`, `sched`, `include/soc/mediatek`, mt-plat; `VIDEOGO=1` оставлен, `TINYSYS_VCP_SUPPORT` не задан |
| `mtk_vcodec_sys_api` | vendor_dlkm | `mtk-vcodec-sys-api.ko` | `stock-dlkm/lib/modules/mtk-vcodec-sys-api.ko` (12688, `4b792fab…`), имп. 3 / эксп. 0, depends `mtk-vcodec-common,vip_engine` | `mtk_vcodec_sys_api.c` + `mtk_vcodec_sys_api.h`, `mtk_vcodec_util_api.h` | `mtk-vcodec-sys-api-y := mtk_vcodec_sys_api.o`; `-UCONFIG_MTK_SCHED_GROUP_AWARE -UCONFIG_MTK_EMI`; `-I$(src) -I.../sched -I.../include/soc/mediatek`; `CONFIG_MTK_VIP_ENGINE=1` оставлен |
| `perf_common_v` | vendor_dlkm | `perf_common_v.ko` | `stock-dlkm/lib/modules/perf_common_v.ko` (13256, `85a26241…`), имп. 3 / эксп. 0 (без `__ksymtab_*`), depends `mtk_perf_common` | `MTK_kernel_modules/perf_common_cus/src/{perf_common_main.c,perf_common_ko.h,perf_common_api.h,*_cfi_only.o_shipped,.perf_common_*_cfi_only.o.cmd_shipped}` | `perf_common_v-y := perf_common_main.o perf_common_api_cfi_only.o perf_common_hook_cfi_only.o`; `always-y += .perf_common_api_cfi_only.o.cmd .perf_common_hook_cfi_only.o.cmd`; `-I$(src) -I.../mediatek/include -I.../sched/eas`; cfi_only (`CONFIG_CFI_CLANG=y`, typeid совпал со стоком) |
| `mtk_vcu` | vendor_dlkm | `mtk-vcu.ko` | `stock-dlkm/lib/modules/mtk-vcu.ko` (166808, `12d8dbb5…`), имп. 125 / эксп. 14, depends `aee_aed,mtk-vcodec-common,mtk-cmdq-drv-ext,cmdq-sec-drv,iommu_gz,mtk_sec_heap`, aliases `mediatek,*` | `drivers/media/platform/mtk-vcu/{mtk_vcu.c,mtk_vcodec_mem.c,mtk_vcu.h,mtk_vcodec_mem.h}` | `mtk-vcu-y := mtk_vcu.o mtk_vcodec_mem.o`; `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3`; `-I$(src)` + `vcp/rv_v2`, `trusted_mem`, `include/linux/soc/mediatek`, `cmdq/mailbox`, `iommu`, `heaps`, mt-plat, `include`, `include/soc/mediatek`; `IOMMU_MISC_SECURE=1` → `CMDQ_SEC_SUPPORT`, `AEE_FEATURE=1` |

## Состав и источники (подпачка 1)

Источники — tanzanite 6.12, `src/MTK_kernel_device_modules/...` (6 файлов: 5 `.c`
+ `phy-mtk-io.h`; `.o/.cmd/.ko`, Kbuild/BUILD.bazel/Makefile/Kconfig не
копировались; sha сверены с tanzanite). Детали — `prep-sub1.md`.

| Модуль | Раздел | KO | сток | src_subtree | mk / объекты / флаги |
|---|---|---|---|---|---|
| `mtk_wdt` | vendor_ramdisk | `mtk_wdt.ko` | `stock-vramdisk/mtk_wdt.ko` (26016, `6485c1a9…`), имп. 24 / эксп. 0, depends — | `drivers/watchdog/mtk_wdt.c` | `obj-m := mtk_wdt.o`; `-I$(src) -DMTK_WDT_TEST_ENABLED=0`; CONFIG-веток нет (макросы `MEDIATEK_WATCHDOG_STOP_ON_REBOOT`/`..._PM` не заданы) |
| `nvmem_mt635x_efuse` | vendor_ramdisk | `nvmem-mt635x-efuse.ko` | `stock-vramdisk/nvmem-mt635x-efuse.ko` (26552, `97f61c65…`), имп. 31 / эксп. 0, depends —, name=`nvmem_mt635x_efuse` | `drivers/nvmem/mt635x-efuse.c` | `obj-m := nvmem-mt635x-efuse.o`; `nvmem-mt635x-efuse-y := mt635x-efuse.o`; `-I$(src)`; CONFIG-веток нет; `EFUSE_ECID_SYSFS=1` захардкожен |
| `nvmem_mtk_devinfo` | vendor_ramdisk | `nvmem_mtk-devinfo.ko` | `stock-vramdisk/nvmem_mtk-devinfo.ko` (16280, `5d94e7c2…`), имп. 9 / эксп. 0, depends —, name=`nvmem_mtk_devinfo` | `drivers/nvmem/mtk-devinfo.c` | `obj-m := nvmem_mtk-devinfo.o`; `nvmem_mtk-devinfo-y := mtk-devinfo.o`; `-I$(src)`; `#ifdef MODULE` → `module_init`; CONFIG-веток нет |
| `phy_mtk_tphy` | vendor_ramdisk | `phy-mtk-tphy.ko` | `stock-vramdisk/phy-mtk-tphy.ko` (61656, `8dfefb2e…`), имп. 55 / эксп. 0, depends — | `drivers/phy/mediatek/phy-mtk-tphy.c` + `phy-mtk-io.h` | `obj-m := phy-mtk-tphy.o`; `-I$(src)`; `CONFIG_USB_MTK_HDRC=1` (mgk_defs), `CONFIG_PROC_FS=y` (out/.config) |
| `mtk_uart_apdma` | vendor_ramdisk | `mtk-uart-apdma.ko` | `stock-vramdisk/mtk-uart-apdma.ko` (77768, `cbe6e396…`), имп. 68 / эксп. 22, depends `irq-dbg` | `drivers/dma/mediatek/mtk-uart-apdma.c` | `obj-m := mtk-uart-apdma.o`; `-I$(src) -I$(srctree)/drivers/dma/mediatek`; `CONFIG_MTK_UARTHUB=1`, `CONFIG_MTK_IRQ_DBG=1`, `CONFIG_MTK_SDA=1` (mgk_defs), `CONFIG_PM_SLEEP=y` (out/.config) |

Обоснование маппинга (`BUILD.bazel`, пути в стоковых `.ko`, modinfo) — в
`prep-sub1.md`.

## Исправления сборки

- **`nvmem_*` — составные имена модулей.** Исходники `mt635x-efuse.c` /
  `mtk-devinfo.c`, а `.ko`/modinfo — составные (`nvmem-mt635x-efuse.ko` с
  `name=nvmem_mt635x_efuse`, `nvmem_mtk-devinfo.ko` с `name=nvmem_mtk_devinfo`).
  В `mk/` заданы `nvmem-mt635x-efuse-y := mt635x-efuse.o` и
  `nvmem_mtk-devinfo-y := mtk-devinfo.o`: без `-y` первая сборка падала на
  поиске несуществующих `nvmem-mt635x-efuse.o` / `nvmem_mtk-devinfo.o`.
  После правки оба собрались: verify OK (32/32 и 10/10 импорты, kCFI 6/6 и 4/4
  real-diff 0, эксп. 0/0, depends —).
- **`perf_common_v` — `.cmd` для предсобранных объектов.** Первая сборка
  подпачки 2 упала в `MODPOST`: `.../.perf_common_api_cfi_only.o.cmd: No such
  file or directory`. При `CONFIG_MODVERSIONS=y`/`EXTENDED_MODVERSIONS=y`
  (out/.config) `modpost` открывает `dir/.<obj>.o.cmd` для каждого объекта из
  `perf_common_v.mod`, а правило `$(obj)/%: $(src)/%_shipped` (`scripts/
  Makefile.lib:304`) создаёт только `.o`. Исправление: в
  `mk/perf_common_v.mk` добавлено `always-y += .perf_common_api_cfi_only.o.cmd
  .perf_common_hook_cfi_only.o.cmd`, в `src/` и `prepare()` — пустые
  `.perf_common_{api,hook}_cfi_only.o.cmd_shipped` (0 Б, как в штатном Kbuild
  tanzanite `always-y += src/.perf_common_hook.o.cmd`); kbuild копирует их в
  `.cmd` до stage 2 modpost. Пустой `.cmd` корректен: экспортов/`#SYMVER` в
  этих объектах нет. После правки `perf_common_v` — OK (имп. 4/4, kCFI 4/4
  real-diff 0, эксп. 0/0, depends `mtk_perf_common`); пересборка подпачки 2 —
  `ИТОГ: 5/5 OK`, `BUILD_OK`.
- **`public/trusted_mem_api.h` (подпачка 3).** Первая сборка `mtk_vcodec_dec`
  упала на `iommu_pseudo.h:8:10: fatal error: 'public/trusted_mem_api.h' file
  not found` (`mtk_vcodec_dec.c`/`venc_common_if.c` включают `iommu_pseudo.h`
  из `.../iommu`, который включает `<public/trusted_mem_api.h>`). В оба mk
  (`mtk_vcodec_dec.mk`, `mtk_vcodec_enc.mk`) добавлены
  `-I$(DMP)/drivers/misc/mediatek/trusted_mem` и (как в
  `modules/b09/mk/iommu_gz.mk`) `-I$(DMP)/drivers/misc/mediatek/geniezone/public`;
  CONFIG-флаги не менялись. Системный аудит `#include` всех 16 `.c` + flat `*.h`
  подпачки 3: других непокрытых DMP/MKM-заголовков нет. Повторная сборка —
  `ИТОГ: 2/2 OK`, `BUILD_OK`.

## Файлы, mk и флаги

- `build.sh` — `ALL="mtk_vcodec_dec mtk_vcodec_enc"` (без аргументов собирает
  подпачку 3), `OLD_ALL="mtk_smi mtk_vcodec_common mtk_vcodec_sys_api
  perf_common_v mtk_vcu mtk_wdt nvmem_mt635x_efuse nvmem_mtk_devinfo
  phy_mtk_tphy mtk_uart_apdma"` (остальные 10), `MK_ALL="$ALL $OLD_ALL"` (12):
  `prepare()` копирует исходники и mk всех 12 модулей, подпачки 1–2 собираются
  передачей имён аргументами.
  `B=/mnt/ssd/kernel-src/b14-build`, лог `build-$(date +%Y%m%d).log`, strip в
  `stripped/`, `patch_exports_to_stock.py` (`modules/tools`) + локальный
  `patch_depends_to_stock.py`, `verify_mod.py` + таблица, «ИТОГ: N/N OK»,
  `BUILD_OK`; `export B14=$HERE`, `MTK_PLATFORM=mt6789`.
  `patch_depends_explicit` (из b13) не переносился — модулей с несовпадающим
  токеном `depends` здесь нет.
- `common.mk` — копия `b12_other/common.mk` с `include $(B14)/mgk_defs.mk`.
- `mgk_defs.mk` — копия `b12_other/mgk_defs.mk` (байт-в-байт с b13).
- `patch_depends_to_stock.py` — копия `b12_other`.
- `mk/`:
  - **`mtk_wdt`** — 1 объект `mtk_wdt.o`; `-I$(src) -DMTK_WDT_TEST_ENABLED=0`
    (local_define из `BUILD.bazel`, в `.c` не используется); CONFIG-ветки
    `CONFIG_MEDIATEK_WATCHDOG_STOP_ON_REBOOT` и `CONFIG_PM_SLEEP &&
    CONFIG_MEDIATEK_WATCHDOG_PM` выключены (макросов нет ни в mgk_defs, ни в
    out/.config; в стоке нет `watchdog_stop_on_reboot`/`dev_pm_ops`); заголовки
    `<dt-bindings/reset/{mt2712,mt8183,mt8192,mt8195}-resets.h>` — из
    `common/include`.
  - **`nvmem_mt635x_efuse`** — 1 объект `mt635x-efuse.o` через
    `nvmem-mt635x-efuse-y`; `-I$(src)`; CONFIG-веток нет;
    `EFUSE_ECID_SYSFS=1` захардкожен (sysfs-атрибут как в стоке);
    `<linux/mfd/mt6397/core.h>` — из `$(DMP)/include`.
  - **`nvmem_mtk_devinfo`** — 1 объект `mtk-devinfo.o` через
    `nvmem_mtk-devinfo-y`; `-I$(src)`; `#ifdef MODULE` → `module_init`
    (в стоке `init_module`/`cleanup_module`); локальных `.h` нет.
  - **`phy_mtk_tphy`** — 1 объект `phy-mtk-tphy.o`; `-I$(src)` (`#include
    "phy-mtk-io.h"`, файл копируется в `prepare()`); `CONFIG_USB_MTK_HDRC=1`
    (mgk_defs) — активны `usb_special_phy_settings`/`discth`; procfs-код
    безусловный, `CONFIG_PROC_FS=y` (out/.config) даёт импорты `proc_*`/`seq_*`;
    `CONFIG_DEBUG_FS` не используется (debugfs только в Xiaomi-варианте).
  - **`mtk_uart_apdma`** — 1 объект `mtk-uart-apdma.o`; `-I$(src)
    -I$(srctree)/drivers/dma/mediatek` (`../virt-dma.h` и
    `../../tty/serial/8250/8250.h` разрешаются в `common` 6.12.30, в `src` не
    копируются, как `mtk_cqdma` в b13); `CONFIG_MTK_UARTHUB=1`,
    `CONFIG_MTK_IRQ_DBG=1`, `CONFIG_MTK_SDA=1` (mgk_defs), `CONFIG_PM_SLEEP=y`
    (out/.config); `CONFIG_UART_DMA_DATA_RECORD` — `#define` в самом файле;
    `CONFIG_FPGA_EARLY_PORTING` не задан; `depends irq-dbg` из `ko_deps`
    (провайдер `stock-vramdisk/irq-dbg.ko` и символ `mt_irq_dump_status` в
    `stock.symvers.all`).
  - **`mtk_smi`** — 1 объект `mtk-smi.o`; `-I$(src)`, `drivers/memory`,
    `misc/mediatek/include/mt-plat`, `misc/mediatek/mme`, `misc/mediatek/mminfra`,
    `drivers/clk/mediatek`; `CONFIG_MTK_MME_SUPPORT`/`MTK_SMI_DEBUG`/`MTK_MMINFRA`
    не заданы (mminfra — inline-заглушка), `CONFIG_MTK_AEE_FEATURE=1` даёт
    `aee_kernel_exception_api_func`, `CONFIG_ARM64=y`. `<dt-bindings/memory/
    mt2701-larb-port.h>` — из `common/include` (в DMP только `mtk-memory-port.h`).
  - **`mtk_vcodec_common`** — 4 объекта `mtk_vcodec_util.o`,
    `mtk_vcodec_util_api.o`, `mtk_vcodec_intr.o`, `mtk_vcodec_fence.o`; 27
    локальных `.h` копируются в модульный каталог (`-I$(src)`); `-I` на
    `mtk-vcu` (`mtk_vcu.h`), `videogo` (`videogo_public.h`), `heaps`
    (`mtk_heap.h`), `slbc` (`slbc_ops.h`), `sched` (`eas/group.h`),
    `include/soc/mediatek` (`emi.h`), mt-plat (`aee.h`);
    `-UCONFIG_MTK_AEE_FEATURE` (иначе `v4l2_aee_print` в `mtk_vcodec_util.c:834`
    тянет `aee_*` импорты); `CONFIG_MTK_VIDEOGO=1` оставлен, `TINYSYS_VCP_SUPPORT`
    не задан (в стоке нет 4 vcp-экспортов/импортов).
  - **`mtk_vcodec_sys_api`** — 1 объект `mtk_vcodec_sys_api.o` через
    `mtk-vcodec-sys-api-y` (файл `mtk-vcodec-sys-api.ko`); `-I$(src)`,
    `misc/mediatek/sched`, `include/soc/mediatek`;
    `-UCONFIG_MTK_SCHED_GROUP_AWARE -UCONFIG_MTK_EMI` (в стоке нет импортов
    scheduler/emi-slb), `CONFIG_MTK_VIP_ENGINE=1` оставлен (`set_task_priority`,
    depends `vip_engine`).
  - **`perf_common_v`** — 3 объекта: `perf_common_main.o` (из `.c`) +
    `perf_common_api_cfi_only.o` + `perf_common_hook_cfi_only.o` (из
    `.o_shipped`), `always-y += .perf_common_api_cfi_only.o.cmd
    .perf_common_hook_cfi_only.o.cmd` (из `.cmd_shipped`, см. «Исправления
    сборки»); `-I$(src)`, `misc/mediatek/include`, `misc/mediatek/sched/eas`;
    cfi_only выбран по `CONFIG_CFI_CLANG=y` и typeid `0xc8190337` как в стоке;
    экспортов 0.
  - **`mtk_vcu`** — 2 объекта `mtk_vcu.o`, `mtk_vcodec_mem.o`;
    `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3` (в стоке есть ветка `!SMMU_V3`:
    `cmdq_sec_pkt_write_reg`/`is_disable_map_sec`); `CMDQ_SEC_SUPPORT` из
    `mtk_vcu.h` при `CONFIG_MTK_IOMMU_MISC_SECURE=1`; `CONFIG_MTK_AEE_FEATURE=1`;
    `-I$(src)`, `vcp/rv_v2`, `trusted_mem` (`<public/trusted_mem_api.h>`),
    `include/linux/soc/mediatek` (`mtk-cmdq-ext.h`), `cmdq/mailbox`
    (`cmdq-sec.h`), `iommu` (`iommu_pseudo.h`), `heaps` (`mtk_heap.h`),
    mt-plat, `include`, `include/soc/mediatek`; `TINYSYS_VCP_SUPPORT` не задан.
  - **`mtk_vcodec_dec`** — 9 объектов: `mtk_vcodec_dec_drv.o`,
    `mtk_vcodec_dec.o`, `mtk_vcodec_dec_pm.o`, `mtk_vcodec_dec_slc.o`,
    `vdec_drv_if.o`, `vdec/vdec_common_if.o`, `vdec/vdec_vcu_if.o`,
    `vdvfs_vqos/mtk_vcodec_dec_pm_plat.o`, `vdvfs_vqos/vcodec_dvfs.o` (подкаталоги
    сохранены в `src/`/`mods/`, kbuild поддерживает пути в `*-y`);
    `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3` (в стоке ветка `!SMMU_V3`:
    `is_disable_map_sec`; включённый добавил бы `of_find_compatible_node` из
    `mtk-smmu-v3.h`); `-I$(src)` + `mtk-vcu`, `heaps`, `slbc`, `smi`, `iommu`,
    `trusted_mem`, `geniezone/public`, `arm-smmu-v3`, `mtk-interconnect`,
    `thermal/mediatek`, `vcp/rv_v2`, `vcp/include`, `sched`,
    `include/{linux/,}soc/mediatek`, mt-plat; `TINYSYS_VCP_SUPPORT` не задан
    (`vdec_vcp_if.c` не берётся), `IOMMU_MISC_SECURE=1`+`-USMMU_V3` →
    `is_disable_map_sec`, `IOMMU_MISC_DBG=1` → `mtk_iommu_register_fault_callback`.
  - **`mtk_vcodec_enc`** — 8 объектов: `mtk_vcodec_enc_drv.o`,
    `mtk_vcodec_enc.o`, `mtk_vcodec_enc_pm.o`, `venc_drv_if.o`,
    `venc/venc_common_if.o`, `venc/venc_vcu_if.o`,
    `vdvfs_vqos/mtk_vcodec_enc_pm_plat.o`, `vdvfs_vqos/vcodec_dvfs.o`; те же
    `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3` и include-пути (плюс `mtk-smi` в
    depends из-за `smi_sysram_enable`/`mtk_smi_sysram_set`/`smi_monitor_*`);
    `vcodec_dvfs.c` общий с dec, но собирается независимо в своём каталоге.

## Грабли, замечания ревьюера и риски

- **Расхождение `source_path` в `status.tsv` (6 модулей: 4 из подпачек 1–2 +
  dec/enc подпачки 3).** У `mtk_wdt`, `phy_mtk_tphy`, `mtk_uart_apdma`,
  `mtk_smi` и `mtk_vcodec_dec`/`mtk_vcodec_enc` в `status.tsv` указан
  `Xiaomi_Kernel_OpenSource`, а сток соответствует вариантам
  `MTK_kernel_device_modules` (как `mtk_cqdma` в b13): `mtk_wdt` — aliases стока
  без mt67xx-лишних; `phy_mtk_tphy` — procfs, `mt6781/6833/6853-tphy`,
  `set-efuse-v1`; `mtk_uart_apdma` — строка пути в стоке
  `../kernel_device_modules-6.12/...`, aliases `mt6577/mt2712/mt6779/mt6985` и
  22 экспорта; `mtk_smi` — строка пути в стоке
  `../kernel_device_modules-6.12/drivers/memory/mtk-smi.c`, 31 экспорт MTK-версии
  (6758 строк против 867 в Xiaomi-варианте); `mtk_vcodec_dec`/`enc` — указан
  `Xiaomi_Kernel_OpenSource/.../vcodec/{decoder,encoder}` (upstream-раскладка),
  сток собран из `MTK_kernel_device_modules/.../mtk-vcodec/` (пути `.c` в `.ko`,
  символы `mtk_vdec_init_slc`/`get_dec_vcu_if`/`venc_smi_monitor_mode`).
  **Ревьюер подтвердил: MTK-вариант верный** (подпачка 1); `status.tsv` не
  правился (не разрешён к правке).
- **`nvmem_*` — имена модулей (исправлено при подготовке).** Исходники
  `mt635x-efuse.c`/`mtk-devinfo.c`, а `.ko`/modinfo — составные:
  `nvmem-mt635x-efuse.ko` (`name=nvmem_mt635x_efuse`) и
  `nvmem_mtk-devinfo.ko` (`name=nvmem_mtk_devinfo`). В `mk/` заданы
  `nvmem-mt635x-efuse-y := mt635x-efuse.o` и `nvmem_mtk-devinfo-y :=
  mtk-devinfo.o` — иначе `make` искал бы `nvmem-*.o` и падал (первая сборка).
  Стоковые `.ko` без строк пути `.c` (DDK) — сверка по modinfo/символам/строкам.
- **`__bug_table` — путь сборки в 2 `.ko`.** В `mtk-uart-apdma.ko` и
  `nvmem_mtk-devinfo.ko` в секции `__bug_table` остаётся путь сборки стенда
  (`/mnt/ssd/kernel-src/b14-build/mods/.../MTK_kernel_device_modules/...`);
  на загрузку/сверку не влияет, отмечено ревьюером.
- **`mtk_wdt` — флаги `CONFIG_MEDIATEK_WATCHDOG_*`.** Если в mgk_defs позже
  появятся `..._STOP_ON_REBOOT`/`..._PM`, изменятся поведение и modinfo
  относительно стока. Сейчас оба не заданы; `-DMTK_WDT_TEST_ENABLED=0` в `.c` не
  используется. Сток: импорты 24 (в `verify`/сборке — 25/25 с `alt_cb_patch_nops`),
  экспортов 0, version 1.0, author Matthias Brugger.
- **`phy_mtk_tphy` — kCFI 43/44 real-diff 0.** 5 функций `only_built`
  (`phy_efuse_get`, `u2_phy_instance_power_off`, `u2_phy_instance_set_mode`,
  `u3_phy_instance_power_off`, `u3_phy_instance_power_on`), 1 `only_stock`
  (`u2_phy_props_set`), 1 opcode_diff (`clk_bulk_prepare_enable`); размер 64216
  (61656) из-за встроенного procfs MTK-варианта. `phy-mtk-io.h` обязателен в
  модульном каталоге.
- **`mtk_uart_apdma` — внешние заголовки `$(srctree)` и 8 CRC.** Сборка читает
  `virt-dma.h`/`8250.h` из `$(srctree)=common`; при смене дерева ядра проверить
  совместимость. `patch_exports_to_stock.py` допатчил 8 CRC экспортов (первые
  буквы `mtk_uart_*`/`mtk_save_uart_apdma_reg`), после чего экспорты 22/22,
  импорты 69/69, kCFI 45/45 real-diff 0 (1 opcode_diff `mtk_uart_apdma_parse_peri`),
  `depends irq-dbg`.
- **`mtk_smi` — флаги и расхождение `source_path`.** В `status.tsv` указан
  Xiaomi-вариант `mtk-smi.c` (867 строк), взят MTK-вариант (строка пути в
  стоке + 31 экспорт). Импорты 65/65 (в стоке 65 после сверки: aee_aed 1,
  clk-common 1, vmlinux 63/62 — kCFI only_built 1 `dump_smi_sysram_common`,
  opcode_diff 1 `readl`), эксп. 32/32 (patch CRC 23), depends
  `aee_aed,clk-common`. `mt2701-larb-port.h` берётся из common/include.
- **`mtk_vcodec_common` — `-UCONFIG_MTK_AEE_FEATURE`.** Без него `v4l2_aee_print`
  добавит импорты `aee_*` (в стоке их нет). kCFI 69/69 real-diff 0, имп. 79/79,
  эксп. 78/78 (patch CRC 35), depends —. `CONFIG_MTK_VIDEOGO=1` оставлен.
- **`mtk_vcodec_sys_api` — локальные `-U`.** `-UCONFIG_MTK_SCHED_GROUP_AWARE
  -UCONFIG_MTK_EMI` (без них лишние импорты scheduler/emi-slb);
  `CONFIG_MTK_VIP_ENGINE=1` оставлен. Имп. 4/4, kCFI 2/2, эксп. 0/0, depends
  `mtk-vcodec-common,vip_engine`.
- **`perf_common_v` — `.cmd` для предсобранных `.o`.** См. «Исправления
  сборки»; после фикса имп. 4/4, kCFI 4/4 real-diff 0, эксп. 0/0 (в стоке нет
  `__ksymtab_*`), depends `mtk_perf_common`. При смене CFI/тулчейна синхронно
  менять `*_cfi_only`/`*_no_cfi` и `.cmd`-список `always-y`.
- **`mtk_vcu` — `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3`.** В mgk_defs макрос =1,
  но в стоке ветка `!SMMU_V3` (`cmdq_sec_pkt_write_reg`/`is_disable_map_sec`);
  без локального `-U` изменятся импорты и depends. `CMDQ_SEC_SUPPORT` зависит
  от `CONFIG_MTK_IOMMU_MISC_SECURE=1`. Имп. 126/126, kCFI 59/59 real-diff 0
  (only_built 1 `vcu_get_disp_mapped_iova`, opcode_diff 1 `mtk_vcu_allocation`),
  эксп. 15/15 (patch CRC 11), depends полный (7 токенов, порядок совпал).
- **`mtk_vcodec_dec`/`mtk_vcodec_enc` — `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3` и
  include.** В mgk_defs макрос =1, но в стоке ветка `!SMMU_V3`
  (`is_disable_map_sec`); без `-U` появится `of_find_compatible_node`/пропадёт
  `is_disable_map_sec`. `CONFIG_MTK_AEE_FEATURE=1` оставлен: активных
  `v4l2_aee_print` в этих `.c` нет (только комментарии). Внешние
  `mach/mt_iommu.h`, `mach/pseudo_m4u.h`, `smi_port.h` — под выключенным
  `CONFIG_MTK_PSEUDO_M4U`. `public/trusted_mem_api.h` — через `-I.../trusted_mem`
  (см. «Исправления сборки»). Имп. 242/242 и 212/212, kCFI 199/199 и 177/177
  real-diff 0, эксп. 0/0, depends совпали (порядок `depends order ok`).
- `status.tsv` не изменялся при сборке/сверке; после телефонной проверки 26.12
  все 12 модулей B14 переведены в `tested` (включая `mtk_vcodec_dec`,
  `mtk_vcodec_enc`; всего 367 `tested`, 0 `verified`, 16 `source`, 5 `built`,
  10 `closed`).

## Сборка и проверка

Стенд `/mnt/ssd/kernel-src/b14-build/` (`mods/`, `stripped/`, `verify/*.json`),
лог `build-20261226.log` (последний запуск — `=== 2026-12-26 16:18:08 b14 sub1
build` — статичный echo в `build.sh`, фактически подпачка 3: 2 модуля,
`ИТОГ: 2/2 OK`, `BUILD_OK`; сейчас в `verify/` и `stripped/` только dec/enc).
Запуск в защищённом юните `emerald-kernel-mod` (`OOMScoreAdjust=800`,
`MemoryHigh=11G`):

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b14/build.sh
```

Подпачка 1 (первый запуск 15:50:42): `run-sub1.log` — unit success, 5.935 с,
CPU 7.060 с, пик памяти 86 МБ (swap 0); verify 5/5 OK, json — `verify/{mtk_wdt,
nvmem-mt635x-efuse,nvmem_mtk-devinfo,phy-mtk-tphy,mtk-uart-apdma}.json`; `.ko`
сохранены в `sub1-ko/`. Подпачка 2 (запуск 16:07:24): `run-sub2.log` — unit
success, 6.617 с, CPU 9.228 с, пик памяти 183.5 МБ (swap 0); verify 5/5 OK,
json — `verify/{mtk-smi,mtk-vcodec-common,mtk-vcodec-sys-api,perf_common_v,
mtk-vcu}.json` (json подпачек 1–2 сейчас перезаписаны запуском sub3; `.ko` —
в `sub1-ko/`/`sub2-ko/`). Подпачка 3 (запуск 16:18:08): `run-sub3.log` — unit
success, 4.723 с, CPU 12.011 с, пик памяти 317.9 МБ (swap 0); лог —
`ИТОГ: 2/2 OK`, `BUILD_OK`; json — `verify/{mtk-vcodec-dec,mtk-vcodec-enc}.json`;
`.ko` — в `stripped/` и `sub3-ko/` (`mtk-vcodec-dec.ko` 499520, sha256
`f738ec6e…`; `mtk-vcodec-enc.ko` 475608, sha256 `7fcbccc7…`). `bash -n build.sh`
— OK. Модули разложены в дерево и закоммичены (`bc15271`, `d98c311`); финальный
коммит — `docs: B14 other tested on phone`.

## Проверка на телефоне (26.12.2026, PASS)

Прошита 26.12.2026 (слот `_a`, build 2.27, boot 16:27, adb root). Тестовые
образы `/mnt/ssd/kernel-src/b14-image/`:
- `vendor_boot-b14.img` — `9e77eb0f3f2fa2bcb91c0d3309ce2f599880bae7831a16b94a40c755d4a43cd5`
  (67 108 864 Б; 6 ramdisk-модулей B14: `mtk_wdt`, `nvmem-mt635x-efuse`,
  `nvmem_mtk-devinfo`, `phy-mtk-tphy`, `mtk-uart-apdma`, `mtk-smi`), прошит
  `vendor_boot_a` из bootloader.
- `vendor_dlkm-b14.img` — `aa9c422d5ad6724f969760897a235e90f2bb00422b0fb97c148f1647234bf986`
  (53 260 288 Б; 6 dlkm-модулей: `mtk-vcodec-common`, `mtk-vcodec-sys-api`,
  `perf_common_v`, `mtk-vcu`, `mtk-vcodec-dec`, `mtk-vcodec-enc`), прошит
  `vendor_dlkm_a` из fastbootd, resize `51904512 → 53260288`.
- Бэкап/откат B13 — `/mnt/hdd/emerald-backups/kit-20261226-b14/`
  (`vendor_boot_a-b13-base.img` `6b7da381…`, `vendor_dlkm_a-b13-base.img`
  `88f69479…`, `SHASUMS.txt`, resize обратно `51904512`).

Результаты (логи `~/projects/emerald-build/logs/phone/2026-12-26-1630-b14-test/`,
`summary.txt`):
- **12/12 `Live`**, **12/12 sha256 MATCH** (6 dlkm на `/vendor_dlkm/lib/modules/*.ko`
  против `b14-build/all-ko`; 6 ramdisk — из `vendor_boot_a` read-only dd +
  распаковка ramdisk, т.к. `/vendor_ramdisk` на Android не смонтирован).
- **initcall:** 11/12 `returned 0` (все, у кого есть init); `mtk_vcodec_common` —
  библиотека без initcall (Live, refcnt 4, holders: `mtk-vcodec-dec`,
  `mtk-vcodec-enc`, `mtk-vcodec-sys-api`, `mtk-vcu`). Ошибок dmesg 0.
- dmesg: Oops=0, BUG=0, kCFI=0, panic=0, hung task=0, WARNING=5 / Call trace=5 —
  тот же набор, что в B13 (3 штатных boot-warning + e2fsck/eBPF строки); новых
  предупреждений от B14 нет. taint=3 (`perf_common_v` Proprietary — штатно).
  avc denied dmesg=85 / logcat=117.
- logcat: FATAL EXCEPTION=0, ANR=0; dropbox: новых падений/ANR нет (SYSTEM_TOMBSTONE
  старые 25.12); crashbuf: `MI_RIC` SIGABRT 16:27:33 — как в B13 (не новый).
- **Регрессии:** 36/36 prev-модулей `Live` (B13 12, B12 12, B11 12).
- Функционально: `/data` f2fs rw (`DATA_RW_OK`), `wlan0` UP/operstate up,
  battery 100 % (USB powered, 30.1 °C), `/dev/video0/1/2` (`mtk-jpeg-enc`,
  `mtk-vcodec-dec`, `mtk-vcodec-enc`), c2.mtk.* кодеки в media.player
  (avc/hevc/vp9/vpx/mpeg4/mpeg2/h263/heif + secure), камера 3 устройства,
  `system_server` (pid 1453), `surfaceflinger` (1236), overlays emerald [x],
  zram/swap активен, thermal status 0.
- Вердикт: **B14 PASS** — 12/12 `tested`; образы `b14-image`, отчёт
  `~/projects/emerald-buildnotes/reports/task-B14-other-wave.md`.

## Следующий шаг

B14 — 12/12 `tested` (367 `tested`, 0 `verified`, 16 `source`, 5 `built`,
10 `closed`). Дальше — batch **B15** (12 модулей, группа other, все `source`),
затем B16 (4) и 5 `built` с batch `-`. Отчёт —
`~/projects/emerald-buildnotes/reports/task-B14-other-wave.md`.

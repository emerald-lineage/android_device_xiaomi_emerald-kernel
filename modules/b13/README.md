# b13 — волна B13 (группа other): подпачки 1–2 собраны (10/12), подпачка 3 осталась (2/12)

Статус: **подпачки 1–2 (10 из 12 модулей) собраны и сверены — 10/10 OK; `.ko`
разложены в дереве. Подпачка 2, ожидает подпачку 3, волновой образ и прошивку.**
Волна B13 (batch B13, 12 модулей): `mt6375`, `mt6397`, `mt63xx_debug`, `mtk_cqdma`,
`mtk_dramc`, `mtk_dvfsrc_devfreq`, `mtk_heap_debug`, `mtk_jpeg`, `mtk_kpd`,
`mtk_mbox_mailbox`, `mtk_rpmsg_mbox`, `mtk_sec_heap`. Стенд —
`/mnt/ssd/kernel-src/b13-build/` (`mods/`, `stripped/`, `verify/`), лог
`build-20261226.log`.

**Состав подпачки 1 (5 модулей):** **vendor_ramdisk** — `mt6375` (`mt6375.ko`, dep —),
`mt6397` (`mt6397.ko`, dep —), `mt63xx_debug` (`mt63xx-debug.ko`, modinfo
`name=mt63xx_debug`, dep —); **vendor_dlkm** — `mtk_heap_debug` (`mtk_heap_debug.ko`, dep
`system_heap,mtk_sec_heap,mrdump,monitor_hang`), `mtk_jpeg` (`mtk_jpeg.ko`, dep
`mtk-icc-core,mtk-smi`).

**Состав подпачки 2 (5 модулей, собрана 26.12.2026):** **vendor_ramdisk** — `mtk_dramc`
(`mtk_dramc.ko`, dep —, эксп. 4/4), `mtk_dvfsrc_devfreq` (`mtk-dvfsrc-devfreq.ko`, dep
`mtk-dvfsrc`), `mtk_kpd` (`mtk-kpd.ko`, dep —, эксп. 1/1), `mtk_mbox_mailbox`
(`mtk-mbox-mailbox.ko`, dep —); **vendor_dlkm** — `mtk_cqdma` (`mtk-cqdma.ko`, dep —).
Подготовка подпачек 1–2 — `prep-sub1.md`, `prep-sub2.md` в стенде.

## Таблица verify (подпачки 1–2, 10/10 OK)

| Модуль | Раздел | stripped .ko | размер (сток) | sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|---|
| `mt6375` | vendor_ramdisk | `mt6375.ko` | 27352 (27720) | `f4e33901c26d0cb6310e64463143511c21ebbec8290097ca0b8af141c8954dfc` | OK: 39/39, 18/18 real-diff 0, 0/0, — |
| `mt6397` | vendor_ramdisk | `mt6397.ko` | 74936 (75120) | `aaa111b1e23cdcdbffc5c5284b84ef2d43dc90a3dd93830fe18af3c7511cbc71` | OK: 32/32, 20/20 real-diff 0, 0/0, — |
| `mt63xx_debug` | vendor_ramdisk | `mt63xx-debug.ko` | 17768 (17784) | `a02f19d8a7cf596131de724ba27c68b631ad9ab9f13e71b814c5df12c17b4242` | OK: 16/16, 6/6 real-diff 0, 0/0, — |
| `mtk_heap_debug` | vendor_dlkm | `mtk_heap_debug.ko` | 118992 (120576) | `5b05aa9b1b0a96eeb2c749477d315f10868e780c9621350dbf6d0fe02761f898` | OK: 104/104, 49/49 real-diff 0 (1 only_built `register_kprobe_handle`), 0/0, `system_heap,mtk_sec_heap,mrdump,monitor_hang` |
| `mtk_jpeg` | vendor_dlkm | `mtk_jpeg.ko` | 109856 (109752) | `4f0e71ba7e8c32f3d184889d332bca47a10ecc9e83dbab02c312ab5a15c708e3` | OK: 133/133, 69/69 real-diff 0 (only_built 4 dvfs, opcode_diff 4), 0/0, `mtk-icc-core,mtk-smi` |
| `mtk_cqdma` | vendor_dlkm | `mtk-cqdma.ko` | 38016 (38776) | `a42931f3094ec487f0b9dc644091c6402c68ab0500738ef97222a3f09a0cc87b` | OK: 63/63, 17/17 real-diff 0, 0/0, — |
| `mtk_dramc` | vendor_ramdisk | `mtk_dramc.ko` | 40824 (40544) | `54568dea52d682b1c1e1bbf1245d3751501ecfb8b1b374506ec59c474072bd84` | OK: 20/20, 18/18 real-diff 0, 4/4, — |
| `mtk_dvfsrc_devfreq` | vendor_ramdisk | `mtk-dvfsrc-devfreq.ko` | 16800 (16984) | `7302f9676588964d28aea7513cf174c9906439734f1ec9056695942214958c44` | OK: 16/16, 7/7 real-diff 0, 0/0, `mtk-dvfsrc` |
| `mtk_kpd` | vendor_ramdisk | `mtk-kpd.ko` | 25984 (26088) | `b4f6bcce9fb2d59f37b5eec060091203bfe5e674c27b2248bce68821e0a6c3b0` | OK: 35/35, 11/11 real-diff 0 (2 opcode_diff `readw`/`writew`), 1/1, — |
| `mtk_mbox_mailbox` | vendor_ramdisk | `mtk-mbox-mailbox.ko` | 21360 (21792) | `f150cd5cbc3929dcc6fe14de3fa064ee95d0257f953a83ccd98572a82d4e1d33` | OK: 25/25, 10/10 real-diff 0, 0/0, — |

**10/10 OK**: импорты 100 % (CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(0/0, у `mtk_dramc` 4/4, у `mtk_kpd` 1/1), `depends` и modinfo совпадают со стоком.
`patch_exports_to_stock.py`: 0 CRC у всех 10. `patch_depends_to_stock.py`: порядок
совпал у 9 (в т.ч. `mtk-dvfsrc-devfreq` — `mtk-dvfsrc`), у `mtk_jpeg` переставлен
(`mtk-smi,mtk-icc-core` → `mtk-icc-core,mtk-smi`, как в стоке). Все 10 `.ko` разложены:
`vendor_ramdisk/{mt6375,mt6397,mt63xx-debug,mtk_dramc,mtk-dvfsrc-devfreq,mtk-kpd,
mtk-mbox-mailbox}.ko`, `vendor_dlkm/{mtk_heap_debug,mtk_jpeg,mtk-cqdma}.ko` (идентичны
`stripped/`, sha сверены). `vendor_dlkm/*.ko` — 158 (было 157, добавлен `mtk-cqdma`).
Сток для сверки — `stock-vramdisk/<name>.ko` и
`stock-dlkm/lib/modules/{mtk_heap_debug,mtk_jpeg,mtk-cqdma}.ko`.

## Состав и источники (подпачка 1)

Источники — tanzanite 6.12, `src/MTK_kernel_device_modules/...` (19 файлов: 5 `.c` mfd +
1 `.c` + 4 `.h` heaps + 4 `.c` + 5 `.h` mtk-jpeg; `.o/.cmd/.ko`, Kbuild/BUILD/Kconfig не
копировались).

| Модуль | Раздел | KO | сток | src_subtree | mk / объекты / флаги |
|---|---|---|---|---|---|
| `mt6375` | vendor_ramdisk | `mt6375.ko` | `stock-vramdisk/mt6375.ko` (27720, `72fdc6fc…`), имп. 39 / эксп. 0, depends — | `drivers/mfd/mt6375.c` | `obj-m := mt6375.o`; `-I$(src)`; CONFIG-веток нет (`dt-bindings/mfd/mt6375.h` из `$(DMP)/include`) |
| `mt6397` | vendor_ramdisk | `mt6397.ko` | `stock-vramdisk/mt6397.ko` (75120, `17e58c6b…`), имп. 31 / эксп. 0, depends — | `drivers/mfd/{mt6397-core.c,mt6397-irq.c,mt6358-irq.c}` | `mt6397-y := mt6397-core.o mt6397-irq.o mt6358-irq.o`; `-I$(src) -UCONFIG_DEVICE_MODULES_MFD_MT6397`; `CONFIG_PM_SLEEP=y` из out/.config |
| `mt63xx_debug` | vendor_ramdisk | `mt63xx-debug.ko` | `stock-vramdisk/mt63xx-debug.ko` (17784, `872cdf13…`), имп. 15 / эксп. 0, depends —, name=`mt63xx_debug` | `drivers/mfd/mt63xx-debug.c` | `obj-m := mt63xx-debug.o`; `-I$(src)`; CONFIG-веток нет |
| `mtk_heap_debug` | vendor_dlkm | `mtk_heap_debug.ko` | `stock-dlkm/lib/modules/mtk_heap_debug.ko` (120576, `0e6226e7…`), имп. 103 / эксп. 0, depends `system_heap,mtk_sec_heap,mrdump,monitor_hang` | `drivers/dma-buf/heaps/mtk_heap_debug.c` + `mtk_heap.h`, `mtk_heap_priv.h`, `mtk_page_pool.h`, `mtk-deferred-free-helper.h` | `obj-m := mtk_heap_debug.o`; `-I$(src) -I$(DMP)/drivers/misc/mediatek/monitor_hang`; CONFIG_PROC_FS/ARM64=y (out/.config), `MTK_HANG_DETECT=1`, `MTK_HANG_DETECT_DB=1`, `MTK_AEE_IPANIC=1`, `MTK_TRUSTED_MEMORY_SUBSYSTEM=1` (mgk_defs) |
| `mtk_jpeg` | vendor_dlkm | `mtk_jpeg.ko` | `stock-dlkm/lib/modules/mtk_jpeg.ko` (109752, `57fceaa7…`), имп. 133 / эксп. 0, depends `mtk-icc-core,mtk-smi` | `drivers/media/platform/mtk-jpeg/{mtk_jpeg_core.c,mtk_jpeg_dec_hw.c,mtk_jpeg_dec_parse.c,mtk_jpeg_enc_hw.c}` + 5 `.h` | `mtk_jpeg-y := mtk_jpeg_core.o mtk_jpeg_dec_hw.o mtk_jpeg_dec_parse.o mtk_jpeg_enc_hw.o`; `-I$(src)` + heaps + `arm-smmu-v3` + `mtk-interconnect` + `include/soc/mediatek`; `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3 -DCONFIG_JPEG_V4L2_DECODE=0`; `MTK_JPEG_DVFS_BW_SUPPORT=1` как в стоке |

Обоснование маппинга (`BUILD.bazel`/`Makefile`, пути в стоковых `.ko`, modinfo) — в
`prep-sub1.md`.

## Состав и источники (подпачка 2)

Источники — tanzanite 6.12, `src/MTK_kernel_device_modules/...` (6 `.c`: 1 cqdma, 2 dramc,
1 devfreq, 1 kpd, 1 mbox; `.o/.cmd/.ko` не копировались). Детали — `prep-sub2.md`.

| Модуль | Раздел | KO | сток | src_subtree | mk / объекты / флаги |
|---|---|---|---|---|---|
| `mtk_cqdma` | vendor_dlkm | `mtk-cqdma.ko` | `stock-dlkm/lib/modules/mtk-cqdma.ko` (38776, `e38def93…`), имп. 63 / эксп. 0, depends — | `drivers/dma/mediatek/mtk-cqdma.c` (965 строк, MTK-вариант) | `obj-m := mtk-cqdma.o`; `-I$(src) -I$(srctree)/drivers/dma/mediatek` (`../virt-dma.h`); `CONFIG_ARCH_DMA_ADDR_T_64BIT=y` (out/.config) |
| `mtk_dramc` | vendor_ramdisk | `mtk_dramc.ko` | `stock-vramdisk/mtk_dramc.ko` (40544, `14f32283…`), имп. 20 / эксп. 4, depends — | `drivers/memory/mediatek/{dramc.c,dramc_bin.c}` | `mtk_dramc-y := dramc.o dramc_bin.o`; `-I$(src) -UCONFIG_MTK_DRAMC` |
| `mtk_dvfsrc_devfreq` | vendor_ramdisk | `mtk-dvfsrc-devfreq.ko` | `stock-vramdisk/mtk-dvfsrc-devfreq.ko` (16984, `d3777e7d…`), имп. 16 / эксп. 0, depends `mtk-dvfsrc` | `drivers/devfreq/mtk-dvfsrc-devfreq.c` | `obj-m := mtk-dvfsrc-devfreq.o`; `-I$(src)`; `CONFIG_MTK_DVFSRC=1` (mgk_defs) |
| `mtk_kpd` | vendor_ramdisk | `mtk-kpd.ko` | `stock-vramdisk/mtk-kpd.ko` (26088, `92c754f8…`), имп. 35 / эксп. 1, depends — | `drivers/input/keyboard/mtk-kpd.c` | `obj-m := mtk-kpd.o`; `-I$(src)`; CONFIG-веток нет; экспорт `ktf_mtk_kpd_test` |
| `mtk_mbox_mailbox` | vendor_ramdisk | `mtk-mbox-mailbox.ko` | `stock-vramdisk/mtk-mbox-mailbox.ko` (21792, `b9c79b49…`), имп. 25 / эксп. 0, depends — | `drivers/mailbox/mtk-mbox-mailbox.c` | `obj-m := mtk-mbox-mailbox.o`; `-I$(src)`; `MBOX_TIMESTAMP` в файле; `OF_RESERVED_MEM=y` (out/.config); `MTK_SCMI_TIMEOUT_HOOK` выкл. |

## Файлы, mk и флаги

- `build.sh` — 10 модулей (`ALL="mt6375 mt6397 mt63xx_debug mtk_heap_debug mtk_jpeg
  mtk_cqdma mtk_dramc mtk_dvfsrc_devfreq mtk_kpd mtk_mbox_mailbox"`),
  `B=/mnt/ssd/kernel-src/b13-build`, лог `build-$(date +%Y%m%d).log`, strip в `stripped/`,
  `patch_exports_to_stock.py` (`modules/tools`) + локальный `patch_depends_to_stock.py`,
  `verify_mod.py` + таблица, «ИТОГ: N/N OK», `BUILD_OK`; `export B13=$HERE`,
  `MTK_PLATFORM=mt6789`.
- `common.mk` — копия `b12_other` с `include $(B13)/mgk_defs.mk`.
- `mgk_defs.mk` — копия `b12_other` (конфиг 2.27).
- `patch_depends_to_stock.py` — копия `b12_other`.
- `mk/`:
  - **`mt6375`** — 1 объект `mt6375.o`; `-I$(src)`; CONFIG-веток нет; `dt-bindings/mfd/mt6375.h`
    из `$(DMP)/include`; modinfo совпадает со стоком (author `ShuFan Lee`, description
    `MT6375 Core I2C Drvier` — опечатка как в стоке, alias `of:N*T*Cmediatek,mt6375`).
  - **`mt6397`** — 3 объекта `mt6397-core.o mt6397-irq.o mt6358-irq.o` (как `BUILD.bazel`);
    `-I$(src) -UCONFIG_DEVICE_MODULES_MFD_MT6397` (`mt6397-core.c:877` при
    `IS_BUILTIN(CONFIG_DEVICE_MODULES_MFD_MT6397)` дал бы `arch_initcall` вместо
    `module_platform_driver`; в стоке `init_module`/`cleanup_module`); `CONFIG_PM_SLEEP=y`
    из out/.config включает suspend-ветку `mt6397-irq.c:55`; ветка `mt6358-irq.c:193`
    (импорт `log_threaded_irq_wakeup_reason`, заголовок `linux/wakeup_reason.h` из
    `common/include` 6.12); заголовки `linux/mfd/mt63{23,57,58,59p,66,97}/…` — из
    `$(DMP)/include`/`common/include`.
  - **`mt63xx_debug`** — 1 объект `mt63xx-debug.o`; `-I$(src)`; CONFIG-веток нет;
    `.ko` с дефисом (`mt63xx-debug.ko`), modinfo `name=mt63xx_debug`;
    `linux/mfd/mt6397/core.h` из `$(DMP)/include`.
  - **`mtk_heap_debug`** — 1 объект `mtk_heap_debug.o`; `-I$(src)
    -I$(DMP)/drivers/misc/mediatek/monitor_hang`; локальные заголовки `mtk_heap*.h`/
    `mtk-deferred-free-helper.h` копируются в модульный dir (`-I$(src)`),
    `<hang_detect.h>` — из `monitor_hang`, `<mt-plat/mrdump.h>` — из
    `$(DMP)/drivers/misc/mediatek/include/mt-plat`; ветки: `CONFIG_PROC_FS=y`,
    `CONFIG_ARM64=y` (out/.config), `CONFIG_MTK_HANG_DETECT=1`,
    `CONFIG_MTK_HANG_DETECT_DB=1`, `CONFIG_MTK_AEE_IPANIC=1`,
    `CONFIG_MTK_TRUSTED_MEMORY_SUBSYSTEM=1` (mgk_defs) — импорты `hang_dump_proc`,
    `register/unregister_hang_callback`, `mrdump_mini_add_extra_file`,
    `is_mtk_sec_heap_dmabuf`; `is_system_heap_dmabuf`/`is_mtk_mm_heap_dmabuf`/
    `dmabuf_rbtree_dump_by_domain`/`mtk_dmabuf_page_pool_size`/`heap_monitor_*` —
    провайдер `system_heap`; `depends` стока `system_heap,mtk_sec_heap,mrdump,monitor_hang`
    — провайдеры есть в `stock-vramdisk/` и `stock.symvers.all`.
  - **`mtk_jpeg`** — 4 объекта `mtk_jpeg_core.o mtk_jpeg_dec_hw.o mtk_jpeg_dec_parse.o
    mtk_jpeg_enc_hw.o`; `-I$(src)` + `$(DMP)/drivers/dma-buf/heaps` +
    `$(DMP)/drivers/iommu/arm/arm-smmu-v3` + `$(DMP)/drivers/misc/mediatek/mtk-interconnect`
    + `$(DMP)/include/soc/mediatek`; `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3`;
    `-DCONFIG_JPEG_V4L2_DECODE=0`; `MTK_JPEG_DVFS_BW_SUPPORT=1` (hardcoded в
    `mtk_jpeg_core.h:42`, как в стоке). `CONFIG_ARCH_DMA_ADDR_T_64BIT=y` (out/.config);
    `CONFIG_MTK_MMDVFS=1` без `CONFIG_MTK_TINYSYS_VCP_SUPPORT` → inline-заглушки mmdvfs,
    как в стоке; `CONFIG_DEVICE_MODULES_MTK_SMI=1` (mgk_defs) → `mtk_smi_larb_{enable,disable}`;
    `CONFIG_TRACE_MMIO_ACCESS=y` (out/.config) → `log_*_mmio`.
  - **`mtk_cqdma`** — 1 объект `mtk-cqdma.o`; `-I$(src) -I$(srctree)/drivers/dma/mediatek`
    (`../virt-dma.h`), `CONFIG_ARCH_DMA_ADDR_T_64BIT=y`; выбран MTK-вариант `.c`
    (965 строк), не Xiaomi (935 строк) — см. грабли.
  - **`mtk_dramc`** — 2 объекта `dramc.o dramc_bin.o` (`mtk_dramc-y`);
    `-I$(src) -UCONFIG_MTK_DRAMC` (в стоке `init_module`, а `IS_BUILTIN` дал бы
    `subsys_initcall_sync` в `dramc.c:1136`); экспорты 4 (`mtk_dramc_get_*`); две пары
    `MODULE_DESCRIPTION` как в файле.
  - **`mtk_dvfsrc_devfreq`** — 1 объект `mtk-dvfsrc-devfreq.o`; `-I$(src)`;
    `CONFIG_MTK_DVFSRC=1` (mgk_defs) — прототипы из `mtk_dvfsrc.h`; `depends mtk-dvfsrc`
    (провайдер `mtk-dvfsrc.ko` в `stock-vramdisk/` и `stock.symvers.all`).
  - **`mtk_kpd`** — 1 объект `mtk-kpd.o`; `-I$(src)`; CONFIG-веток нет; экспорт
    `ktf_mtk_kpd_test`.
  - **`mtk_mbox_mailbox`** — 1 объект `mtk-mbox-mailbox.o`; `-I$(src)`; `MBOX_TIMESTAMP`
    в файле; `CONFIG_OF_RESERVED_MEM=y` (out/.config); `CONFIG_MTK_SCMI_TIMEOUT_HOOK` не
    включать (в стоке нет hook-символов; не путать со стоковым `mtk-mbox.ko`).

## Грабли и риски

- **`mt6397` — снятие `CONFIG_DEVICE_MODULES_MFD_MT6397`.** `mgk_defs.mk` задаёт этот
  макрос `=1`; `IS_BUILTIN()` в `mt6397-core.c:877` трактует его как `=y` и включил бы
  `arch_initcall` вместо `module_platform_driver` (не было бы `init_module`/initcall
  модуля). Локально снят `-UCONFIG_DEVICE_MODULES_MFD_MT6397`; сверено: импорты 32/32
  (в т.ч. `log_threaded_irq_wakeup_reason`), `depends —`, kCFI 20/20 real-diff 0.
- **`mtk_jpeg` — DEC_SUPPORT=0, DVFS_BW_SUPPORT=1, без ARM_SMMU_V3.** Первая сборка с
  `-DCONFIG_JPEG_V4L2_DECODE=1` дала +7 лишних импортов (`clk_{enable,disable,prepare,
  unprepare}`, `of_clk_get_by_name`, `of_find_compatible_node`, `strncmp`) и лишнюю
  kCFI-функцию `mtk_jpeg_dec_clk_init`; разбор стока (нет этих импортов и строк
  `MT_CG_VENC_JPGDEC`/`jpgdec0`/`jpgdec1`) показал, что DEC/C1-ветка выключена →
  `-DCONFIG_JPEG_V4L2_DECODE=0` (в mgk_defs макроса нет, явный 0 — защита от внешнего
  `-D`). `MTK_JPEG_DVFS_BW_SUPPORT=1` оставлен как в стоке (сток содержит
  `mtk_jpeg_prepare_dvfs`, строки dvfs/qos/bw и импорты `mtk_icc_set_bw`/`of_mtk_icc_get`/
  `dev_pm_opp_*`/`regulator_set_voltage`/`clk_set_rate`; отключать нельзя — уйдут импорты
  и `mtk-icc-core` из `depends`; 4 функции `mtk_jpeg_dvfs_{begin,end}`,
  `mtk_jpeg_set_level_qos`, `mtk_jpeg_update_bw_request` в стоке заинлайнены → kCFI
  only_built, real-diff 0). `CONFIG_DEVICE_MODULES_ARM_SMMU_V3=1` в mgk_defs включает
  inline `smmu_v3_enabled()` в `mtk-smmu-v3.h:770` с `of_find_compatible_node` — у стока
  такого импорта нет → локальный `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3` (как в
  `mtk_mml`/`mtk_smi_dbg`). Итог: импорты 133/133, kCFI 69/69 common real-diff 0 (4
  opcode_diff, 4 only_built), `depends mtk-icc-core,mtk-smi` (порядок переставлен
  `patch_depends_to_stock.py`); провайдеры `mtk-icc-core.ko`/`mtk-smi.ko` есть в
  `stock-vramdisk/`.
- **`mt63xx_debug`** — имя файла `mt63xx-debug.ko` (дефис), modinfo `name=mt63xx_debug` —
  учтено в `KO[]`.
- **`mt6375`/`mt63xx_debug`** — стоковые `.ko` без строк пути `.c` (DDK); сверка по
  modinfo/символам/размеру; `BUILD.bazel` и modinfo совпадают, риска нет.
- **`mtk_heap_debug`** — `depends` `system_heap,mtk_sec_heap,mrdump,monitor_hang`; все 4
  `.ko` есть в `stock-vramdisk/` (B06_misc `mrdump`/`monitor_hang`, `system_heap`/
  `mtk_sec_heap` — сток/волны), символы в `stock.symvers.all`. kCFI: 49/49 common
  real-diff 0, 1 `only_built` (`register_kprobe_handle`, локальная функция).
- **`mtk_cqdma` — выбор варианта `.c` (расхождение со `status.tsv`).** В дереве два
  варианта: `MTK_kernel_device_modules` (965 строк, aliases `mediatek,cqdma` +
  `mediatek,mt6853-cqdma`, импорты `dma_set_mask`/`devm_ioremap_resource`) и
  `Xiaomi_Kernel_OpenSource` (935 строк, alias `mt6765-cqdma`). Сток собран из первого
  (строка пути `../kernel_device_modules-6.12/drivers/dma/mediatek/mtk-cqdma.c`), поэтому
  скопирован MTK-вариант; `status.tsv` не менялся. Итог: импорты 63/63, kCFI 17/17,
  размер 38016 (38776).
- **`mtk_dramc` — `-UCONFIG_MTK_DRAMC`.** `mgk_defs.mk` задаёт макрос; `IS_BUILTIN` в
  `dramc.c:1136` дал бы `subsys_initcall_sync` вместо `module_init` (в стоке
  `init_module`). Локально снят; сверено: импорты 20/20 (в стоке 20), kCFI 18/18, экспорты
  4/4 (`mtk_dramc_get_*`), размер 40824 (40544), real-diff 0.
- **`mtk_kpd`** — размер 25984 (26088), экспорт 1/1 (`ktf_mtk_kpd_test`), kCFI 11/11
  real-diff 0 (2 opcode_diff: `readw`/`writew`).
- **`mtk_mbox_mailbox`** — не путать со стоковым `mtk-mbox.ko` (B01); собирается
  `mtk-mbox-mailbox.ko`, `depends —`, `CONFIG_MTK_SCMI_TIMEOUT_HOOK` выключен (в стоке
  нет hook-символов).
- **`mtk_dvfsrc_devfreq`** — `depends mtk-dvfsrc`; провайдер `mtk-dvfsrc.ko` есть в
  `stock-vramdisk/` (B01) и `stock.symvers.all`.
- `status.tsv` не изменялся (не разрешён к правке).

## Сборка и проверка

Стенд `/mnt/ssd/kernel-src/b13-build/` (`mods/`, `stripped/`, `verify/*.json`), лог
`build-20261226.log` (подпачка 1 — запись `=== 2026-12-26 15:10:42 b13 sub1 build`,
`ИТОГ: 5/5 OK`; затем подпачка 2 — `=== 2026-12-26 15:18:11 b13 sub1 build`, 10 модулей,
`ИТОГ: 10/10 OK`, `BUILD_OK`; 10 json). Запуск в защищённом юните `emerald-kernel-mod`
(`OOMScoreAdjust=800`, `MemoryHigh=11G`):

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b13/build.sh
```

Подпачка 2 (26.12.2026, `run-sub2.log`): unit success, 14.1 с, пик памяти 264.6 МБ;
`verify_mod.py` — 10/10 OK; json — `verify/{mt6375,mt6397,mt63xx-debug,mtk_heap_debug,
mtk_jpeg,mtk-cqdma,mtk_dramc,mtk-dvfsrc-devfreq,mtk-kpd,mtk-mbox-mailbox}.json`. Все 10
`.ko` разложены в дереве и идентичны `stripped/` (sha сверены).

## Следующий шаг

Подпачки 1–2 (10 из 12) собраны и сверены — 10/10 OK, `.ko` разложены. Осталась
подпачка 3 (2 модуля: `mtk_rpmsg_mbox`, `mtk_sec_heap`): подготовка (исходники, mk,
`build.sh`, `stock_dir`/`KO`), сборка в защищённом юните, `verify_mod.py` → 12/12; затем
волновой образ, прошивка и проверка на телефоне.

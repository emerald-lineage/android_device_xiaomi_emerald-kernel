# b07 — волна B07: 12 модулей clock/mmc/usb-часть из исходников (25.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules aca9354`). Одиннадцать модулей идут в `vendor_ramdisk/`
(пакуются сборкой), `fhctl` — в `vendor_dlkm/`. Стоковые `.ko` для сверки —
`stock-vramdisk` и `stock-dlkm/lib/modules`.

## Состав

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI (op) / эксп.) |
|---|---|---|---|---|
| `clk-mt6789-cam` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/clk-mt6789-cam.c` | 18160 / `4ef1b6eaac588441f326312ffae80865b0d007919823fd878efb057a645a0afc` | OK: 7/7, 3/3 (0), 0/0 |
| `clk-mt6789-i2c` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/clk-mt6789-i2c.c` | 16128 / `dc4d49dfeae51f8fbb2621911ba31c028a75a9aa50b8b6c62dc8023080dbdf7a` | OK: 7/7, 3/3 (0), 0/0 |
| `clk-mt6789-img` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/clk-mt6789-img.c` | 16808 / `08d789a7c97578e10eeb9236d77aceaafa487a517bc83f543d9e5d7e1255de7d` | OK: 7/7, 3/3 (0), 0/0 |
| `clk-mt6789-impen` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/clk-mt6789-impen.c` | 14928 / `8f9ef027609431a19a787c900f996ddc41e1e3cfe73919723b9aac6408e191c5` | OK: 7/7, 3/3 (0), 0/0 |
| `clk-mt6789-mfgcfg` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/clk-mt6789-mfgcfg.c` | 14328 / `8c4451886cf5992742ffa078b3897ae807cfdb28333113a968c0b0516b48007e` | OK: 7/7, 3/3 (0), 0/0 |
| `clk-mt6789-mmsys` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/clk-mt6789-mmsys.c` | 22088 / `516bc0c8fc2163ab3176bafeaa30c3670b4692ab55afa1f7a6cb6e21508a554b` | OK: 7/7, 3/3 (0), 0/0 |
| `clk-mt6789-vcodec` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/clk-mt6789-vcodec.c` | 17224 / `d978d914cafb5ddf2420a7cd071abb5f5cbea454d53a4d43ec819a4c675183c4` | OK: 8/8, 3/3 (0), 0/0 |
| `pd-chk-mt6789` | vendor_ramdisk | tanzanite `drivers/clk/mediatek/mtk-pd-chk-mt6789.c` | 24392 / `72953389c19185e43a72087d72faf4d081b70c3dca75315c8d8946369a34d188` | OK: 7/7, 11/11 (0), 0/0 |
| `cqhci` | vendor_ramdisk | tanzanite (MTK) `drivers/mmc/host/cqhci-core.c` + `cqhci-crypto.c` | 46520 / `1e5321b5f90444d521302089e95e9c4cb28fdacdaf8258441006e75580cd2b8e` | OK: 39/39, 24/24 (0), 6/6 |
| `mtk-mmc` | vendor_ramdisk | tanzanite `drivers/mmc/host/mtk-mmc.c` | 124184 / `b288785d212da1b0e529eb111acf8aebcf89f258d4444caffd87c2d72b4cd041` | OK: 141/141, 69/69 (5), 0/0 |
| `mtk-mmc-dbg` | vendor_ramdisk | tanzanite `drivers/mmc/host/mtk-mmc-dbg.c` | 59664 / `595311add1c9d38f1b6a9bef82f1d8a8bcf4e6db214f7b6213c207e20bd08f2d` | OK: 42/42, 26/26 (0), 6/6 |
| `fhctl` | vendor_dlkm | tanzanite `drivers/clk/mediatek/` (`clk-fhctl.c`, `-ap`, `-pll`, `-debug`, `-mcupm`) | 152800 / `c8a231b56e9f882b247da3122b6d3834c55fe5f55d1c05913b1bb0cce70e697c` | RISK: 43/43, 32/32 (2), 0/0 |

«имп.» — импорты, все CRC равны стоку; в скобках — kCFI-отличия только по opcode
(real-diff 0); `depends` у 11 модулей совпадает со стоком (`clk-*`/`pd-chk-mt6789 → clk-common`,
`pd-chk-mt6789 → clk-common,clk-chk-mt6789`, `cqhci → blocktag`,
`mtk-mmc → cqhci,mtk-mmc-dbg,rpmb-mtk,blocktag,mtk-dvfsrc,pinctrl-mtk-common-v2_debug`,
`mtk-mmc-dbg → pinctrl-mtk-common-v2_debug,blocktag,mrdump`).
CRC экспортов пропатчены `modules/tools/patch_exports_to_stock.py`:
`cqhci` 5, `mtk-mmc-dbg` 4; у остальных 0.

**`fhctl` RISK (причина, не блокер):** импорты 43/43 (CRC 0), kCFI 32/32 common real-diff 0,
экспортов 0; (1) `modinfo depends`: собрано `clk-common,aee_aed,mcupm,mtk_tinysys_ipi`
против стокового `mcupm_v3,mtk_tinysys_ipi,aee_aed,clk-common` — в стоке 305 реальный модуль
называется `mcupm.ko`, `modules.dep` стока ведёт на него, а строка `mcupm_v3` в стоковом
`fhctl.ko` устарела (в tanzanite 6.12 модуль собирается как `mcupm_v3.ko`, у нас — как
`mcupm`, поэтому имя в `depends` верное); (2) 4 лишние **локальные** функции (`__get_postdiv`,
`__set_postdiv`, `ipi_get_data`, второй `dump_hw`) — `NO_OPTIMIZE` (`optnone`) при
`CONFIG_KALLSYMS_ALL`, на ABI/CRC/kCFI не влияет.

## Исходники и особенности

`src/` — снимок исходников с путями; `mk/` — Makefile на модуль; `build.sh` собирает
shadow-копию в `/mnt/ssd/kernel-src/b07-build` (`make -C out ... KBUILD_EXTRA_SYMBOLS=stock305/stock.symvers.all`,
clang r547379), патчит CRC и кладёт stripped `.ko` в `b07-build/stripped/`.

- **`cqhci`:** собран из **MTK-версии** `drivers/mmc/host/cqhci-core.c` + `cqhci-crypto.c`
  (в `Xiaomi_Kernel_OpenSource`/GKI версия без `mmc_mtk_biolog_*` и MTK-квирков; заголовки
  `cqhci.h`/`cqhci-crypto.h` из GKI-дерева совпадают). В Makefile
  `cqhci-y := cqhci-core.o cqhci-crypto.o` (`CONFIG_MMC_CRYPTO=y` из конфига 6.12.30);
  понадобился `-I$(DMP)/drivers/misc/mediatek/blocktag` и `-I$(DMP)/drivers/misc/mediatek/include`
  (через `mt-plat/mtk_blocktag.h`).
- **`mtk-mmc` / `mtk-mmc-dbg`:** в `common.mk` добавлены `-I$(srctree)/drivers/mmc/host`,
  `-I$(srctree)/drivers/mmc/core` (для `../core/*.h`), `-I$(DMP)/drivers/char/rpmb`,
  `-I$(DMP)/drivers/misc/mediatek/blocktag`, `-I$(DMP)/drivers/ufs` (через
  `mt-plat/mtk_blocktag.h` → `ufs-mediatek.h`). `CONFIG_DEVICE_MODULES_MMC_*` и
  `CONFIG_MTK_BLOCK_IO_TRACER` — из `mgk_defs.mk`, как в стоке.
- **`pd-chk-mt6789`:** имя файла `mtk-pd-chk-mt6789.c` ≠ имени модуля; в Makefile
  `pd-chk-mt6789-y := mtk-pd-chk-mt6789.o`.
- **`fhctl`:** в `mgk_defs.mk` убран `CONFIG_COMMON_CLK_MTK_FREQ_HOPPING_GPUEB=1` —
  в стоковом `fhctl` нет `fhctl_gpueb_init` (только ap + mcupm + debugfs). В Makefile
  `fhctl-y := clk-fhctl.o clk-fhctl-ap.o clk-fhctl-pll.o clk-fhctl-debug.o clk-fhctl-mcupm.o`;
  понадобился `-I$(DMP)/drivers/misc/mediatek/mcupm/include` (`mcupm_ipi_id.h`).
- **7 `clk-mt6789-*`:** простые однофайловые модули, нужны только `clk-mtk.h`,
  `clk-mux.h`, `clk-gate.h` и `dt-bindings/clock/mt6789-clk.h` (последний — из `-I$(DMP)/include`).

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b07/build.sh
```

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b07-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

11 OK + 1 RISK (`fhctl`, причина выше). Тестовые образы, проверка на телефоне —
`~/projects/emerald-buildnotes/reports/task-B07-clock-mmc-wave.md`.

# thermal_interface (build from tanzanite 6.12 source, emerald 305 fix)

Stock `vendor_dlkm` module `thermal_interface.ko` (emerald 305) is built from the tanzanite-w-oss
source (`MTK_kernel_device_modules aca9354`, `drivers/thermal/mediatek/thermal_interface.c`).
The emerald DT has no `soc-bot0`/`soc-smap0`/`soc-smap1` and no `nrpa_ntc`/`Vtskin-max`/
`camera0`/`mtk-master-charger` thermal zones, so the stock module logs on every poll:
`kernel_thermal_hint: get soc-bot0/soc-smap0/soc-smap1 thermal zone error` (every 3 s) and
`Failed to get thermal zone for ...` (every 10 s in `dump_thermal_log`). The zones are optional:
`max_vcore_temp` stays `THERMAL_TEMP_INVALID` and the CPU-temp branch still drives the hint.

Changes against the tanzanite source in `thermal_interface.c`:

- `initialize_tzinfos()`: look up a zone only while it is NULL (cache the found pointer) and log a
  missing zone with `pr_debug` instead of `pr_info` on every `dump_thermal_log`;
- `kernel_thermal_hint()`: cache the `vcore_sensor` zone in `TzInfo.tz`; a missing zone gets
  `ERR_PTR(-ENODEV)` once and is skipped without a message; the `thermal_zone_get_temp` error is
  `pr_debug` too.

Everything else is the tanzanite source as is. `thermal_interface.h` is included unchanged.

## Build and ABI check (stand `/mnt/ssd/kernel-src/display-stack`, same as P2)

Module dir in the shadow farm: `mods/thermal_interface/drivers/thermal/mediatek` (symlinks to
tanzanite `drivers/thermal/mediatek`, `thermal_interface.c` -> this directory, own `Makefile`
with the original `ccflags-y` include paths + `common.mk`; build with `EXTRA_SYMVERS=display.symvers`
in the memory-protected unit `emerald-kernel-mod`).

Stock 305 comparison (`stock-dlkm/lib/modules/thermal_interface.ko`):

- imports 90/90 CRC equal; exports 29/29 names, `plat_vtskin_info` CRC differed because of the
  tanzanite header revision and was patched to the stock `0xe3cf0b9f` (`patch_exports_to_stock.py`);
- kCFI: 123 common functions, differences only pre-entry branch bytes of the direct-called
  `kernel_thermal_hint` and `readl` (same clang20 layout artefact as the display core); all
  indirectly called functions match; `therm_intf_debugfs_init` is only in ours (built with
  `CONFIG_DEBUG_FS=y`);
- `modinfo depends` names follow our renamed modules (`mediatek_drm_v1`, `mtk_gpufreq_wrapper_legacy`).

Built stripped module: `083a789f85cd4fd8c8ca33ea21b3fba27c7c31eddd890a7c8a21d920c803e4e1`
(155 368 B). Test `vendor_dlkm` image replaces only `thermal_interface.ko` in the nometis base
(`f3b674ef…`) plus the two P2 modules.

## Test on phone (24.12, 2.27, slot `_a`)

Flashed test `vendor_dlkm` (`17dfc27b…`, resize `23334912 -> 23490560`) with the P2 panels rebuilt
(`vendor_boot` `cf815eee…`): boot OK, `thermal_interface` loaded (`init_module returned 0`),
build-id `54bd21dc2abcc1d9…` = stripped `.ko`; `kernel_thermal_hint` и `Failed to get thermal zone` —
0 строк за загрузку (было 312/128), `devm_gpiod_put` на resume — 0. Логи:
`~/projects/emerald-buildnotes/logs/phone/2026-12-24-2131-thermal-devm/`.

# gpu_stack — GPU/performance-модули из tanzanite (B112, G1)

18 модулей собраны из исходников tanzanite-w-oss под GKI 6.12.30 (`MTK_kernel_device_modules aca9354`):
`mtk_gpu_hal`, `mtk_gpufreq_wrapper_legacy`, `mtk_gpufreq_mt6789`, `mtk_gpu_qos`,
`mtk_gpu_power_throttling`, `ged`, `fpsgo` (fpsgo_cus + prebuilt `xgf_v8_ko_k612.o_shipped`/
`power_rl_k612.o_shipped`), `mtk_fpsgo_v3`, `met` и 9 `met_*_api` (включая `met_backlight_api`).

- Сборка: `build_gpu_stack.sh <dir> [...]`, затем `build_met_api.sh` (9 API пересобираются против
  `met.symvers`, потому что `met.ko` даёт 170 имён, но 20 CRC экспортов отличаются от стока).
  Юнит `emerald-kernel-mod` (`MemoryHigh=11G`, `OOMScoreAdjust=800`, `Nice=10`), clang r547379.
- Сверка: импорты/kCFI/`depends` сходятся со стоком у всех, кроме `met` (набор met — только целиком);
  подробности — `~/projects/emerald-buildnotes/reports/task-B112-wallpaper-fix-gpu-stack-510.md`.
- Тест на телефоне (2.27): G1 собран в единый образ с 3 Mali r54p0 и LVTS (`vendor_dlkm`, B112/B128);
  на 2.27 стоит в nometis-образе (`f3b674ef…`).
- `met_backlight_api` из этого набора используется и display-стеком P2 (импортов из стека нет).

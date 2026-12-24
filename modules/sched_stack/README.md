# sched_stack — планировщик без metis/mi_schedule (B128)

4 модуля из tanzanite: `cpufreq_sugov_ext`, `scheduler`, `task_turbo`, `mtk_core_ctl`, собранные с
`CONFIG_METIS_MTK=0`/`CONFIG_MI_SCHED_MTK=0` (флаги как у G2; для `task_turbo` —
`CONFIG_MTK_SCHED_VIP_TASK=1`, `-I$(srctree)`, `-include .../mtk_sip_svc.h`). `patch_exports_to_stock.py`
выровнял 8+7 CRC экспортов, `llvm-strip --strip-debug`.

- Сборка: `build_nometis.sh` (юнит `emerald-kernel-mod`), подробности — `README.md` и
  `~/projects/emerald-buildnotes/reports/task-B128-nometis-scheduler.md`.
- Сверка: импорты = сток минус metis/mi_schedule (scheduler −19, cpufreq −1, task_turbo −4,
  core_ctl −1), общие CRC/kCFI равны, `modinfo depends` без metis/mi_schedule.
- Тест на телефоне (2.24–2.27): в nometis-образе `vendor_dlkm` (23 269 376 Б, `f3b674ef…`), все 4
  загружены (`init_module returned 0`), `metis`/`mi_schedule` в `/proc/modules` отсутствуют; плавность
  без провалов (25.12? см. NEXT.md).

# mali_stack — Mali-G57 (kbase/mgm/prot_alloc) из tanzanite (B108)

Скрипты сборки/сверки Mali-трио из `tanzanite-w-oss` (`Xiaomi_Kernel_OpenSource`, r54p0-00dev1 против
стока r54p1-08bet0) под GKI 6.12.30: `build_kbase.sh` (kbase: `-D__ANDROID_COMMON_KERNEL__`,
`-DCONFIG_MTK_AEE_IPANIC=1`, без `MALI_MTK_DEVFREQ_THERMAL`, `CONFIG_MALI_KUTF=n`,
`MALI_JIT_PRESSURE_LIMIT_BASE=0`, `CONFIG_MALI_TRACE_POWER_GPU_WORK_PERIOD=y`),
`build_mgm_prot.sh`, `build_kbase_r54p1test.sh` (попытка r54p1 — 12 CRC экспортов всё ещё отличны),
`make_symvers.py` (`stock.symvers.all` с реальными именами модулей), `verify_gpu.py`,
`patch-gpu-test.py`. Сам исходник kbase — в дереве Xiaomi (`Xiaomi_Kernel_OpenSource`, коммит
`69291b3`; клоны `/mnt/ssd/kernel-src/r54p1-src`, `r54p1-a16w-src`), здесь только сборка/заметки.

- Сверка r54p0: импорты/CRC 402/402, 46/46, 19/19 = сток; kCFI общих функций совпал (5 опкодов
  kbase); экспорты kbase 36/36 по именам, 12 CRC от r54p1 отличаются (потребителей в стоке нет).
- Тест на телефоне (B108/B110): образ G1+Mali r54p0 (`0ec420f9…`) грузился, ошибок Mali/AVC нет;
  по FPS r54p0 не выигрывает у стока r54p1; вывод — r54p0 в выпуск без проверки не класть.
  Подробности — `~/projects/emerald-buildnotes/reports/task-B108-gpu-source-modules.md`.

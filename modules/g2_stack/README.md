# g2_stack — G2-модули (powerhal/mtk_perf_ioctl/peak) и ранний G2-стек

- `powerhal-cpu-ctrl` (+`v8`), `mtk-perf-ioctl`, `mtk-peak-power-budget`: собраны из tanzanite;
  `powerhal_cpu_ctrl` и `mtk_perf_ioctl` в рабочем образе с B128 (G2+nometis); `mtk_peak_power_budget`
  собран/сверен (импорты 86/86, экспорты 9/9), на телефоне только в отдельном pbm-тесте/не в рабочем
  тесте (на 2.27 загружается стоковый/несовпадающий `mtk_peak_power_budget` — известное стоковое
  несоответствие `gpufreq_set_mfgsys_config`).
- `cpufreq-sugov-ext` и `scheduler` здесь — вариант G2 до B128 (с `metis`/`mi_schedule`); рабочий
  вариант без них — в `modules/sched_stack/`.
- Сборка: `build_g2.sh <dir> [...]` (юнит `emerald-kernel-mod`).

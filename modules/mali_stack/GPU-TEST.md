# GPU (Mali a16w_jm) из tanzanite-w-oss — тестовый набор B108 (20.12)

Собраны из `tanzanite/MTK_kernel_modules/gpu/gpu_mali/mali_avalon/a16w_jm` (r54p0-00dev1; сток — r54p1-08bet0):
- `mali-build/a16w_jm/drivers/gpu/arm/midgard/mali_kbase_mt6789_a16w_jm.ko`
- `mali-build/a16w_jm/drivers/base/arm/memory_group_manager/mali_mgm_mt6789_a16w_jm.ko`
- `mali-build/a16w_jm/drivers/base/arm/protected_memory_allocator/mali_prot_alloc_mt6789_a16w_jm.ko`

Исправления конфигурации против первой сборки B107:
- kbase: `-D__ANDROID_COMMON_KERNEL__` (vm_unmapped_area вместо mas_empty_area_rev),
  `-DCONFIG_MTK_AEE_IPANIC=1` (aee_rr_*), убрана `CONFIG_MALI_MTK_DEVFREQ_THERMAL`
  (нет gpufreq_get_dynamic/leakage_power), `CONFIG_MALI_KUTF=n`, `MALI_JIT_PRESSURE_LIMIT_BASE=0`,
  `CONFIG_MALI_TRACE_POWER_GPU_WORK_PERIOD=y` (make var — нужен gpu_metrics.o).
- mgm: `-DCONFIG_MALI_MTK_MGMM=1` (импорты и 59 функций совпали со стоком).
- prot_alloc: `-DCONFIG_MALI_MTK_GPU_PROTECTED_MEMORY_SUPPORT=1`.

Сверка со стоком `stock-dlkm/lib/modules`: импорты/CRC совпали побайтно
(402/402, 46/46, 19/19), kCFI общих функций совпал (у kbase 5 «diff» — опкоды, не хеши),
имена экспортов kbase совпали (36/36; 12 CRC отличаются от r54p1, потребителей в стоке нет),
`init_module` 0x6fbb3035, `depends` совпадает. `stock.symvers.all` собран `make_symvers.py`
из реальных экспортов стоковых модулей всех разделов (не placeholder `chardev`).

Тестовый образ (стоковый vendor_dlkm + LVTS-фикс + 3 наших Mali-модуля, stripped):
`/mnt/ssd/kernel-src/gpu-test-image/vendor_dlkm-gputest.img`
sha256 `0ec420f9689e8bb75a565540930641d80e7d675a9199464830bd66e9f20cd5bb`, 16 945 152 Б.
Модули stripped в `/tmp/opencode/gpu-test/` (sha в отчёте сессии). Телефон не подключён.

Скрипты: `build_kbase.sh`, `build_mgm_prot.sh`, `make_symvers.py`, `ko_exports.py`,
`patch-gpu-test.py`; сверка: `cmp_mod.py`, `cmp_cfi.py`, `funcs.py`, `verify_gpu.py`.

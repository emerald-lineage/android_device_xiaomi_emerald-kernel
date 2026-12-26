# b17 — волна B17 (хвост из 5 `built`): подготовлено к тестовой прошивке (не прошито)

Статус: **B17 — подготовлено к тестовой прошивке.** 5 модулей (2 rebuilt чек-поинт:
`mtk_peak_power_budget`, `gt9916`; 3 Mali `mali_kbase`/`mali_mgm`/`mali_prot_alloc` уже live
на B16). `.ko` разложены в дереве (`vendor_dlkm/` 5 файлов, `vendor_ramdisk/` — копия
`gt9916.ko`), запущен `verify_mod.py`, вердикты зафиксированы ниже (2 OK, 1 FAIL принят как
исправление стока, Mali 2 OK + 1 FAIL по 12 CRC экспортов без потребителей). Сборка/образ/
прошивка/проверка на телефоне ещё не выполнялись; `status.tsv` не правился (5 модулей
по-прежнему `built`).

Состав (5 модулей): `mtk_peak_power_budget` (`vendor_dlkm`), `gt9916`
(`vendor_dlkm+vendor_ramdisk`), `mali_kbase_mt6789_a16w_jm`, `mali_mgm_mt6789_a16w_jm`,
`mali_prot_alloc_mt6789_a16w_jm` (`vendor_dlkm`).

Источники и план — `/mnt/ssd/kernel-src/tail-plan.md`. Исходники/заметки:
`modules/touch/GT9916/`, `modules/touch/README.md`, `modules/mali_stack/`,
`modules/g2_stack/mtk-peak-power-budget/`.

## Состав и сверка

| Модуль | Раздел | stripped .ko | размер (сток) | sha256 (stripped, дерево) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|---|
| `mtk_peak_power_budget` | vendor_dlkm | `mtk_peak_power_budget.ko` | 186984 (188952) | `e078e50daf942930b1ccef39be910345fd519945b974a156826cf4201030c5f4` | **FAIL** (принят, см. ниже): имп. 86/86 (crc-diff 1 `gpufreq_set_mfgsys_config`), kCFI 133/133 real-diff 0 (opcode-diff 3), эксп. 9/9 crc-diff 0, depends не совпадает |
| `gt9916` | vendor_dlkm + vendor_ramdisk | `gt9916.ko` | 408816 (394640) | `aab55e9a4cb9aac8e584a865647df083d58c4892208e9da3657d46a6724431a2` | **OK:** имп. 138/138 crc-diff 0, kCFI 180 общих real-diff 0 (opcode-diff 10, built 208 vs stock 186), эксп. 0/0, depends `mediatek_drm_v1,xiaomi,hqsysfs` совпадает |
| `mali_kbase_mt6789_a16w_jm` | vendor_dlkm | `mali_kbase_mt6789_a16w_jm.ko` | 1479544 (1560816) | `e3b36aa20c0ebd648eb3d1f6096d62a0fe2379b3d0b8a97419b56d7c53b6e33d` | **FAIL** (12 CRC экспортов, потребителей нет): имп. 402/402 crc-diff 0, kCFI 1563 общих real-diff 0 (opcode-diff 5, only_built 4), эксп. 37/37 crc-diff 12, depends тот же набор/другой порядок |
| `mali_mgm_mt6789_a16w_jm` | vendor_dlkm | `mali_mgm_mt6789_a16w_jm.ko` | 60328 (62624) | `3f19d09d28bf1cbd4c21e2c622aa26efb6cf092238e1e68667b39bf29f0f0607` | **OK:** имп. 46/46 crc-diff 0, kCFI 59/59 real-diff 0, эксп. 0/0, depends `emi` |
| `mali_prot_alloc_mt6789_a16w_jm` | vendor_dlkm | `mali_prot_alloc_mt6789_a16w_jm.ko` | 25128 (25552) | `6ba213cb6f66368f92cfd285871908f937d68051d7ef66876a26296b7cf47e54` | **OK:** имп. 19/19 crc-diff 0, kCFI 8 общих real-diff 0 (only_built 2), эксп. 0/0, depends пуст |

Стоки — `/mnt/ssd/kernel-src/stock-dlkm/lib/modules/<имя>.ko`. JSON-вердикты:
`/tmp/opencode/peak-verify.json`, `/tmp/opencode/gt9916-verify.json`,
`/tmp/opencode/mali-kbase-verify.json`, `/tmp/opencode/mali-mgm-verify.json`,
`/tmp/opencode/mali-prot-verify.json`. Sha256 файлов в дереве сверены с источниками
(`mod-kit/g2/`, `touch-build/stripped/`, `mod-kit/gpu/`) — совпали.

## `mtk_peak_power_budget` — FAIL по CRC импорта (обоснованно)

- Источник: `/mnt/ssd/kernel-src/mod-kit/g2/mtk_peak_power_budget.ko` (`e078e50d…`), сборка
  `g2-stack/mtk-peak-power-budget/` (tanzanite 6.12, `KBUILD_EXTRA_SYMBOLS=stock305/stock.symvers.all`).
- `verify_mod.py`: импорты 86/86, **единственный CRC-diff `gpufreq_set_mfgsys_config`:
  сток `0xd3c83ef1` vs built `0x07fe1938`**; missing/extra 0; kCFI 133/133 real-diff 0
  (opcode-diff 3); экспорты 9/9 CRC равны; depends: сток
  `…,mcupm_v3,…,mtk_gpufreq_wrapper` vs built `…,mcupm,…,mtk_gpufreq_wrapper_legacy`.
- Причина FAIL: стоковый модуль импортирует CRC `0xd3c83ef1` от не-legacy wrapper, которого
  в стоке нет; реальный провайдер — `mtk_gpufreq_wrapper_legacy` (`stock.symvers.all:6343`,
  `0x07fe1938`). Наш `.ko` собран против реального провайдера. **Стоковый модуль несовместим
  сам с собой** — на телефоне он падает с `disagrees about version of symbol
  gpufreq_set_mfgsys_config` → `Unknown symbol (err -22)`, в `/proc/modules` его нет (B16).
  Прецедент: `mtk_gpu_power_throttling` (аналогично, `tested`).
- Ограничение: в DT эмеральда нет узла `mediatek,peak_power_budget` (probe не вызывается);
  9 экспортов стоковыми модулями не импортируются (0 потребителей). Тест = загрузка/init/лог
  без `Unknown symbol`/kCFI/AVC + регресс; функциональный probe на этом телефоне невозможен.

## `gt9916` — пересобран с 42-mode заголовком, verify OK

- Источник: `/mnt/ssd/kernel-src/touch-build/stripped/gt9916.ko` (`aab55e9a…`), 408816 Б.
  Пересобран после синхронизации B107-правок (`Kbuild -DCONFIG_MI_DISP_NOTIFIER=1 -DCONFIG_MIEV=1`,
  `input_mt_sync_frame()` в release_connects, 4-арг `game`/`brl_game`) и локального
  `xiaomi_touch.h` (42-mode, из `FT3683G/xiaomi_touch.h`).
- `xiaomi_touch_interfaces` = **3568 Б** (как сток; было 3040 Б у B107-сборки) — ABI с
  `xiaomi.ko` восстановлен. `verify_mod.py` → **OK**: 138/138 CRC равны, kCFI 180 common
  real-diff 0, depends совпадает (`mediatek_drm_v1,xiaomi,hqsysfs`), vermagic отличается
  только release-строкой. Смещения callback совпадают со стоком (как в `FT3683G`).
- Источник в дереве: `modules/touch/GT9916/` (обновлён `Kbuild`, `goodix_ts_core.c/.h`,
  `goodix_brl_hw.c`, добавлен `xiaomi_touch.h`). `.ko` разложен в `vendor_dlkm/gt9916.ko`
  и `vendor_ramdisk/gt9916.ko` (recovery-копия — тот же sha).
- Ограничение: на этом экземпляре панель FocalTech (`TP is not goodix`), Goodix-устройства
  нет — функционально (касания/FOD/жесты) проверить нельзя; тест = загрузка/паритет со стоком.

## Mali trio (r54p0) — уже live на B16

- Источник: `/mnt/ssd/kernel-src/mod-kit/gpu/` (stripped из `mali-build/a16w_jm/`, r54p0-00dev1
  против стока r54p1-08bet0; версии и флаги — `modules/mali_stack/README.md`).
- На B16 уже стоят и работают эти 3 файла: sha в `/vendor_dlkm/lib/modules/` совпадают
  (`e3b36aa2…`/`3f19d09d…`/`6ba213cb…`), `/proc/modules` — kbase Live refcnt 32, mgm Live,
  prot_alloc Live; `/dev/mali0`, драйвер привязан к `13000000.mali`; `dumpsys gpu` —
  `glLoadingFailureCount=0`, `vkLoadingFailureCount=0`; ошибок kCFI/AVC нет.
- Сверка: mgm — **OK** (46/46, kCFI 59/59, depends `emi`); prot_alloc — **OK** (19/19,
  kCFI 8/8 real-diff 0, depends пуст); kbase — **FAIL** только по 12 CRC экспортов
  (импорты 402/402 CRC равны, kCFI 1563 общих real-diff 0, opcode-diff 5; экспорты 37/37 по
  именам, 12 CRC от r54p1: `kbase_context_debugfs_init/term`, `kbase_create_context`,
  `kbase_destroy_context`, `kbase_find_device`, `kbase_instr_hwcnt_*` (5),
  `kbase_release_device`, `mtk_common_rate_change_notify_fp` — **потребителей в стоковых
  модулях нет**, 0 строк в `all-stock-imports.tsv`; depends — тот же набор, другой порядок:
  сток `mtk_gpufreq_wrapper_legacy,mtk_gpu_hal,sspm_v3,mtk_gpu_qos,ged,mrdump` vs built
  `mtk_gpufreq_wrapper_legacy,ged,mtk_gpu_hal,mrdump,mtk_gpu_qos,sspm_v3`).
- `verify_gpu.py` (старый) проверял только имена undef/export без CRC и смотрел в
  `/tmp/opencode/gpu-test/`; полная сверка здесь — `verify_mod.py` (JSON выше).
  Ограничение: r54p0 старше стока r54p1, паритет по FPS/рендеру, не выигрыш.

## План тестовой прошивки B17 (ещё не выполнено)

1. Собрать тестовый `vendor_dlkm` от базы B16 (и `vendor_boot` с recovery-копией `gt9916.ko`,
   если нужно) с 5 модулями; бэкап → ревью `install` → flash `vendor_dlkm_a` (и `vendor_boot_a`).
2. Проверить на телефоне: sha 5 `.ko` совпали; `/proc/modules` — `mtk_peak_power_budget`,
   `gt9916`, 3 Mali `Live`, refcnt/coresize; `dmesg` сразу после загрузки — нет `Unknown symbol`,
   `disagrees about version`, kCFI/Oops/BUG/новых AVC; initcall `returned 0`; `grep
   mtk_peak_power_budget` и `gt9916` присутствуют; регресс prev Live нет; `dumpsys gpu` без
   ошибок; 3 камеры; SurfaceFlinger OK.
3. Ограничения для `tested`: `mtk_peak_power_budget` — без DT-узла (probe не вызывается),
   `gt9916` — без Goodix-панели (только паритет со стоком); явно отметить в отчёте.
4. После OK — обновить `status.tsv` (делает старшая модель/волна, не worker).

## Дальше

B16 закрыта (4/4 `tested`). B17 — 5 модулей подготовлены (`.ko` в дереве, вердикты в JSON),
ждут сборки тестового образа и прошивки.

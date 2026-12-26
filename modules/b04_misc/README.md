# b04_misc — волна B04: 12 модулей mtk-misc из исходников (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules aca9354`): ffa/flashlight/geniezone/hf_manager/hqsys_misc.
Десять модулей идут в `vendor_dlkm/`, два — в `vendor_ramdisk/` (`ffa_v11`, `hqsys_misc`).
Стоковые `.ko` для сверки — `stock-dlkm/lib/modules` и `stock-vramdisk`. Каталог назван
`b04_misc`, потому что `modules/b04/` занят волной B04 thermal-sensors/audio (25.12), а стенд —
`/mnt/ssd/kernel-src/b04-misc-build/` (имя `b04-build` занято той же волной).

## Состав

| Модуль | Раздел | Источник (tanzanite DMP) | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `ffa_v11` | vendor_ramdisk | `trusted_mem/ffa_v11/{bus,driver,smccc}.c` | 77616 / `b8b01dbdc104bd819834668c79c643356891fd00b5ac77b63b7304f3039030c0` | OK: 77/77, 55/61 (0, +6 лок.), 6/6, — |
| `flashlight` | vendor_dlkm | `flashlight/{flashlight-core,flashlight-device}.c` | 79248 / `9359614d0461a836ce69294b4c32d520b2a2594b67efc1585df3fa75fe3675f7` | OK: 40/40, 46/46 (0), 15/15, — |
| `flashlights-mt6789` | vendor_dlkm | `flashlight/flashlights-mt6789.c` | 37312 / `9e8a86ddf7c33bf2af6d8dee1f92084170468be1f5d16e0fac60647aaaa7ec18` | OK: 28/28, 21/21 (0), 0/0, `hq_led_class,flashlight` |
| `gz_ipc_mod` | vendor_dlkm | `geniezone/gz-trusty/trusty-ipc.c` | 83984 / `c8a0ff92fb970ceb3bb9cf61e9e5ca78ea128177000ed1a97a97d02fce6731d2` | OK: 83/83, 43/43 (2), 15/15, `gz_trusty_mod` |
| `gz_irq_mod` | vendor_dlkm | `geniezone/gz-trusty/trusty-irq.c` | 31952 / `4a3344beb7a0a2e9bad81a9bb35c2c07d102327cde687ea92cb8068700ccb258` | OK: 41/41, 12/12 (0), 0/0, `gz_trusty_mod` |
| `gz_log_mod` | vendor_dlkm | `geniezone/gz-trusty/gz-log.c` | 32352 / `8de93283adb509b576871b9173ba7f7492beb4c9a42502e837e876c4bb90292c` | OK: 39/39, 14/16 (0, +2 лок.), 1/1, `gz_trusty_mod` |
| `gz_main_mod` | vendor_dlkm | `geniezone/{gz_main,dummy}.c`, `geniezone/mtee_ut/{gz_ut,gz_shmem_ut,gz_vreg_ut}.c` | 77472 / `fa254f66e0cf12b8a6766c899810134bcb93f6b372a824486be54accb65753d9` | OK: 57/57, 31/33 (4, +2 лок.), 0/0, `gz_tz_system,gz_trusty_mod,gz_ipc_mod,mtk_sec_heap` |
| `gz_trusty_mod` | vendor_dlkm | `geniezone/gz-trusty/{trusty,smcnr-table}.c` | 50560 / `eee305a5e1427855382aca96115eb3cc975b28573911041fc754e87453f2564a` | OK: 56/56, 31/32 (0, +1 лок.), 13/13, — |
| `gz_tz_system` | vendor_dlkm | `geniezone/{tz_system,dummy}.c`, `geniezone/mtee-kree/{tz_mmap,kree_mem}.c` | 84016 / `4759ffc0dc8d837eb19d0b5f36e7dd623e904702587e71e0c15da15146b3d952` | OK: 44/44, 54/54 (0), 27/27, `gz_ipc_mod,gz_trusty_mod` |
| `gz_virtio_mod` | vendor_dlkm | `geniezone/gz-trusty/{trusty-virtio,trusty-mem}.c` | 46056 / `7ad359e5ae4b9db3be24b716289638fad3b44ddda16167b2e93b4ca23f2a8a87` | OK: 58/58, 25/26 (2, +1 лок.), 0/0, `gz_trusty_mod` |
| `hf_manager` | vendor_dlkm | `sensor/2.0/core/hf_manager.c` | 79912 / `b059dca5440429d7c483a0adc515c33768a2b83bdacdc3a4646c1cf5e980a8ea` | OK: 60/60, 50/50 (0), 19/19, — |
| `hqsys_misc` | vendor_ramdisk | `drivers/misc/hqsysfs/hqsys_misc.c` | 14688 / `1025c27363eface47e25041d1f652a967b7c5de1f6d79c0c81a0503b8c7f5978` | OK: 6/6, 5/5 (0), 0/0, `hqsysfs` |

**12/12 OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(CRC пропатчены `patch_exports_to_stock.py`: `ffa_v11` 5, `gz_ipc_mod` 1, `gz_trusty_mod` 13,
`gz_tz_system` 1, `hf_manager` 17; остальные 0), `depends` и modinfo (`name`, `depends`,
`alias`, `license`, `description`, `author`) совпадают со стоком. `flashlight_id` (52 Б) в
`flashlight.ko` байт-в-байт стоковый. В `kCFI` «+N лок.» — лишние статические функции built
(инлайнинг), real-diff 0; в скобках у общих — opcode-only отличия хэшей (не тип).

## Отличия конфигурации и грабли

- **Источник.** Всё из tanzanite `MTK_kernel_device_modules` (`aca9354`), в emerald510 этих
  файлов нет. `src/` — снимок использованных каталогов (`trusted_mem/ffa_v11`, `flashlight`,
  `geniezone` целиком, `sensor/2.0/core`, `hqsysfs`, `include/linux/hqsysfs.h`); сборка идёт из
  него (`build.sh` копирует поддеревья в shadow-стенд и кладёт `mk/<модуль>.mk` как Makefile).
- **`flashlight`.** DDK-сборка в стоке (BUILD.bazel) **не** передаёт Makefile-флаги
  `CONFIG_MTK_FLASHLIGHT_{PT,PT_STRICT,DLPT,PPB}`: с ними из `mgk_defs.mk` лишние импорты
  (`register_battery_oc_notify`, `register_low_battery_notify`, `register_bp_thl_notify`,
  `kicker_pbm_by_flash`, `kicker_ppb_request_power`, `of_property_read_variable_u32_array`),
  3 лишних экспорта и depends на 5 модулей — поэтому в `mk/flashlight.mk` они сняты (`-U`).
  `CONFIG_MTK_FLASHLIGHT_THERMAL=1` остаётся (стоковые импорты `devm_kmalloc`,
  `thermal_of_cooling_device_register`, `thermal_cooling_device_unregister`).
  `CONFIG_MTK_FLASHLIGHT_SUBPMIC=1` включён; в `src/.../flashlight-device.c` запись
  `flashlight_id` приведена к стоку: `{0, 0, 0, "flashlights-mt6789", 0, 1}` (в tanzanite
  под `CONFIG_BUILD_TARGET_TANZANITE` там `flashlights-mt6789-o7`, без него массив пуст;
  живое дерево/строки стока — `flashlights-mt6789`).
- **`flashlights-mt6789`.** Имя объекта с дефисом: `obj-m := flashlights-mt6789.o`
  (modinfo `name: flashlights_mt6789`, файл `flashlights-mt6789.ko`, как в стоке). Без
  `CONFIG_BUILD_TARGET_TANZANITE` — иначе `hq_led_class.h` переключает
  `subpmic_camera_set_led_torch_enable` на 4-аргументную сигнатуру.
- **`gz_tz_system`.** `-UCONFIG_TEE -DCONFIG_TEE=0` (config.bzl; в `mgk_defs.mk` стоит
  `CONFIG_TEE=1`, `CONFIG_TRUSTONIC_TEE_SUPPORT=1`, `CONFIG_MICROTRUST_TEE_SUPPORT=1`):
  без этого в сборку попадает TEE-ветка (`tee_client_api.h`, `TEE_*`).
- **`gz_main_mod`.** Без `CONFIG_ARM_FFA_TRANSPORT` (`-U`) и без `gz_ffa.c`: сток не зависит
  от `ffa_v11` и не импортирует `ffa_driver_register`, `sg_*`, `__register_chrdev`,
  `class_create`, `device_create`, `_raw_spin_*`, `__kmalloc_large_noprof` (всё это даёт
  `gz_ffa.c`). `-DGZ_CHMEM_UT=0 -DGZ_SEC_STORAGE_UT=1` (config.bzl); `gz_chmem_ut.o` не входит;
  состав — `gz_main.o`, `mtee_ut/{gz_ut,gz_shmem_ut,gz_vreg_ut}.o`, `dummy.o`.
- **geniezone (`gz_*`).** `dummy.c` из своего каталога (`geniezone/dummy.c` для `gz_main_mod`/
  `gz_tz_system`, `gz-trusty/dummy.c` для остальных) входит в композит первым — как в стоке
  (вторая лицензия `GPL` в modinfo, порядок license `GPL,GPL v2`). `trusty-debugfs.c` не
  собирается (`CONFIG_MT_GZ_TRUSTY_DEBUGFS` в `mgk_defs.mk` нет). `CONFIG_MTK_AEE_IPANIC=1`
  уже в `mgk_defs.mk`; include — `geniezone/public` (`<gz-trusty/*.h>`, `<kree/*>`,
  `<tz_cross/*>`), `geniezone/{,gz-trusty,mtee_ut,mtee-kree}`, `trusted_mem/{public,ssmr}`,
  `memory-ssmr`, `dma-buf/heaps` (`<mtk_heap.h>`).
- **`hf_manager`.** Без `CONFIG_BUILD_TARGET_TANZANITE` (иначе лишний импорт
  `fts_set_proximity_switch`, которого в стоке нет).
- **`hqsys_misc`.** Собирается против `include/linux/hqsysfs.h` из `$DMP/include`
  (`NOSTDINC_FLAGS="-nostdinc -I$DMP/include"`), экспорт `register_kboj_under_hqsysfs` —
  из стокового `hqsysfs.ko` (depends `hqsysfs`).
- **`ffa_v11`.** `-DCONFIG_ARM_FFA_SMCCC=1 -DCONFIG_ARM_FFA_TRANSPORT=1 -DMTK_ADAPTED=1
  -DMTK_ADAPTED_WA=1` (config.bzl), `ffa_v11/{bus,driver,smccc}.c`.
- Общие флаги/заголовки — `common.mk` (копия B03 + include B04) и `mgk_defs.mk` (копия B03,
  конфиг 2.27). `CONFIG_MTK_FLASHLIGHT_SUBPMIC` в `mgk_defs.mk` отсутствовал — задан в
  `mk/flashlight.mk`.

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b04_misc/build.sh
```

Юнит `emerald-kernel-mod` (~14 с, пик 211 МБ), clang r547379, `out/.config` 2.27 (6.12.30),
`stock.symvers.all`. Стенд — `/mnt/ssd/kernel-src/b04-misc-build/` (`mods/`, `stripped/`),
выходы — `b04-misc-build/stripped/*.ko`. Можно передать имена модулей аргументами
(`build.sh flashlight gz_main_mod`), но `prepare` чистит `stripped/` — после точечной сборки
прогнать полную.

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b04-misc-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

12/12 OK. `vermagic` у всех собранных — локальный `6.12.30-4k-g6e872b4863d6` (как у всех волн).

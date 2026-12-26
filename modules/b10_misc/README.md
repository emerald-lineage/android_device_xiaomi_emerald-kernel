# b10_misc — волна B10 (mtk-misc): все 12 модулей из 12 — собраны, сверены, в дереве, прошиты и проверены на телефоне (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12 (`MTK_kernel_device_modules`).
**Подпачка 1 (5 из 12):** **vendor_ramdisk** — `rt4831a_drv` (`rt4831a_drv.ko`, dep
`leds-mtk`); **vendor_dlkm** — `scp` (`scp.ko`, dep
`clk-common,mtk_tinysys_ipi,emi-mpu,mtk-afe-external,mtk-mbox,aee_aed,pinctrl-mtk-common-v2_debug`),
`sensorhub` (dep `scp,mtk_tinysys_ipi,hf_manager`), `simtray`, `sspm_v3` (dep `tinysys-scmi`).
**Подпачка 2 (5 из 12):** **vendor_ramdisk** — `tinysys_scmi` (`tinysys-scmi.ko`, dep —);
**vendor_dlkm** — `sub2af` (`sub2af.ko`, dep —), `subaf` (`subaf.ko`, dep —), `touch_boost`
(`touch_boost.ko`, dep `mtk_ioctl_touch_boost`), `trusted_mem` (`trusted_mem.ko`, dep
`iommu_gz,mcDrvModule-ffa,gz_tz_system`).
**Подпачка 3 (2 из 12):** **vendor_dlkm** — `tms_device_modules` (`tms_device_modules.ko`, dep
`nfc_i2c`), `trace_mmstat` (`trace_mmstat.ko`, dep `mtk_gpu_hal`).
Стоковые `.ko` для сверки — `stock-vramdisk` и `stock-dlkm/lib/modules`. Каталог `b10_misc`,
стенд `/mnt/ssd/kernel-src/b10-misc-build/`: `modules/b10/`, `b10-build/`, `b10-image/` заняты
волной B10 connectivity/IOMMU (25.12).

**Подпачки 1–3: 12/12 модулей собраны (`BUILD_OK`, `ИТОГ: 12/12 OK`), сверены
(`verify_mod.py` 12/12 OK), лежат в дереве** (`vendor_dlkm/`, `vendor_ramdisk/`) и
**прошиты/проверены на телефоне** 26.12 (12/12 `Live`, слот `_a`); коммиты `f69a12c`
(подпачка 1), `2090736` (подпачка 2), `70e754a` (подпачка 3), все `port: adapt mtk-misc
modules (batch B10)`. В `status.tsv` все 12 → `tested`.

## Состав (подпачки 1–3)

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `rt4831a_drv` | vendor_ramdisk | tanzanite `.../gate_ic/rt4831a_drv.c` (+ `gate_i2c.h`) | 31328 / `bdf417461ed2705ba32c612cacce1511f21738c574acaaf1f67657252ea8156d` | OK: 15/15, 11/11 (0), 7/7, `leds-mtk` |
| `scp` | vendor_dlkm | tanzanite `.../scp/rv/` (16 `.c` по `rv/BUILD.bazel`; не `cm4`) | 394176 / `015dfcb792afba73cac2ee9a5ef7b6f0fbf67d298fd2da237ba5873f5ac6e7e2` | OK: 153/153, 235/235 (0), 33/33, `clk-common,mtk_tinysys_ipi,emi-mpu,mtk-afe-external,mtk-mbox,aee_aed,pinctrl-mtk-common-v2_debug` |
| `sensorhub` | vendor_dlkm | tanzanite `.../sensor/2.0/sensorhub/` (13 `.c`) | 132688 / `5a364ed89b8f94804a95329e3993dc6fe87bc980dd76160046ed711e70b082f2` | OK: 89/89, 114/114 (0), 4/4, `scp,mtk_tinysys_ipi,hf_manager` |
| `simtray` | vendor_dlkm | tanzanite `.../simtray/simtray.c` | 15480 / `1c2801c661f411697a3a4e2b755d13054fbaae364b7c184495bbf88800aafd60` | OK: 12/12, 5/5 (0), 0/0, — |
| `sspm_v3` | vendor_dlkm | tanzanite `.../sspm/v3/` (6 `.c`: `sspm_helper`, `sspm_logger_impl`, `sspm_plt`, `sspm_reservedmem`, `sspm_sysfs`, `sspm_timesync`) | 50288 / `2d90c572517ecb213dccd546209a325fe65b3921580e287bcb9cbc2209b7e633` | OK: 51/51, 37/38 (0), 5/5, `tinysys-scmi` |
| `sub2af` | vendor_dlkm | tanzanite `.../lens/vcm/proprietary/sub2/` (`sub2_lens.c` + `common/ak7371af/AK7371AF.c`) | 40744 / `32f3e16818ed021de0b9b9e347c8e364b97c8c35e23530db709c22f044c20387` | OK: 41/41, 22/22 (0), 0/0, — |
| `subaf` | vendor_dlkm | tanzanite `.../lens/vcm/proprietary/sub/` (`sub_lens.c` + 13 AF-драйверов) | 88568 / `4119e570e9c72f25e3efa0904358d0f725313f03fdf0a428ca2e1ccccfec1a3f` | OK: 42/42, 67/67 (0), 0/0, — |
| `tinysys_scmi` (KO `tinysys-scmi.ko`) | vendor_ramdisk | tanzanite `.../tinysys_scmi/` (`tinysys-scmi-drv.c`, `tinysys.c`) | 28616 / `c72280ada9853555b28b051e65f64e4a8265015d2e926d3815b3cc6da1289781` | OK: 13/13, 19/19 (0), 6/6, — |
| `tms_device_modules` | vendor_dlkm | tanzanite `.../nfc/tmsdrv/` (7 `.c`: `tms_common`, `nfc/{nfc_common,nfc_driver}`, `guidev/guide_driver`, `debuger/{logger,debuger,checker}`; `ese/` не собирается) | 110568 / `27118add7caefaebdefb9c4780f3bf0f083f36c460a1f6de5aa48c949904b3d2` | OK: 91/91, 62/62 (0), 0/0, `nfc_i2c` |
| `touch_boost` | vendor_dlkm | tanzanite `.../performance/touch_boost/touch_boost.c` (+ `.h`, `touch_boost_trace_event.h`) | 67632 / `9c920d0e0b81085e4890d0010c1218d5397fa2723b5a3a851bfb6b37fd7e21b5` | OK: 71/71, 49/49 (0), 0/0, `mtk_ioctl_touch_boost` |
| `trace_mmstat` | vendor_dlkm | tanzanite `.../mmstat/trace_mmstat.c` | 45152 / `ba83e26177a9ee4b6e605a5e9cbefdb16433d6442a61ba0918ece6ae6b12ecc3` | OK: 53/53, 21/21 (0), 0/0, `mtk_gpu_hal` |
| `trusted_mem` | vendor_dlkm | tanzanite `.../trusted_mem/` (18 `.c`, не-FFA `tmem_carveout_heap.c`) | 158248 / `876c97279f20f6e13745381830fe6ba26e8af281bb1effdb172b93f5113ce2fe` | OK: 73/73, 143/143 (0), 18/18, `iommu_gz,mcDrvModule-ffa,gz_tz_system` |

**12/12 OK**: импорты 100 % (CRC равны стоку), kCFI real-diff 0, экспорты совпадают,
`depends` и modinfo совпадают со стоком. `patch_exports_to_stock.py`: 0 CRC у 10 модулей,
у `trusted_mem` — 3 CRC (`get_ssmr_dev`, `trusted_mem_api_alloc`, `trusted_mem_api_unref`);
у `tinysys_scmi` — 1 CRC (`get_scmi_tinysys_info`). `patch_depends_to_stock.py`: порядок
совпал без правки у 11 модулей, у `trusted_mem` переставлен
(`gz_tz_system,iommu_gz,mcDrvModule-ffa` → `iommu_gz,mcDrvModule-ffa,gz_tz_system`).
У `sspm_v3` kCFI 37/38 при real-diff 0 — 1 локальная функция built.

## Отличия конфигурации и грабли

### Подпачка 1

- **`rt4831a_drv`.** 1 объект `rt4831a_drv.c` (BUILD `gate_ic`); include `-I$(src)`,
  `drivers/leds` (`leds-mtk.h`); `CONFIG_LEDS_MTK=1` (346) и `CONFIG_RT4831A_I2C=1` (289) уже
  в `mgk_defs.mk` (ветка `LEDS_BRIGHTNESS_CHANGED` + `leds-mtk.h`); Makefile донора
  закомментирован. 7 экспортов, depends `leds-mtk`.
- **`scp`: версия `rv` (не `cm4`).** В стоковом `scp.ko` строки путей
  `scp/rv/{scp_helper,scp_excep,scp_wrapper_ipi,scp_dvfs,sap,...}.c` → 16 объектов по
  `rv/BUILD.bazel` (`rv/scp_helper.o`, `scp_excep.o`, `scp_wrapper_ipi.o`, `scp_irq.o`,
  `scp_logger.o`, `scp_l1c.o`, `scp_scpctl.o`, `scp_chre_manager.o`, `scp_feature_table.o`,
  `scp_awake.o`, `scp_dvfs.o`, `scp_hwvoter_dbg.o`, `scp_low_pwr_dbg.o`,
  `scp_mbrain_dbg.o`, `scp_tmon_dbg.o`, `sap.o`), не `cm4` (в `status.tsv` source_path
  указывает `scp/cm4/Makefile`; корневой `scp/Makefile` выбирает `rv/` без
  `CONFIG_MTK_TINYSYS_SCP_CM4_SUPPORT`). Include `src`, `src/rv`, `src/include`,
  misc/include, mt-plat, spm, aee/aed, clk/mediatek, sound/soc/mediatek/common, devfreq,
  soc/mediatek, memory/mediatek, pinctrl/mediatek. **Локально
  `-DCONFIG_MTK_TINYSYS_SCP_DEBUG_SUPPORT=1 -DCONFIG_MTK_EMI_LEGACY=1`:** в стоке есть
  `scp_A_reg_status_show`/`scp_dump_last_regs`/`scp_show_last_regs` (debug-ветка
  `scp_helper.c:1054+`) и импорты `mtk_emimpu_*` (ветка `CONFIG_MTK_EMI_LEGACY`,
  `scp_helper.c:51`), а в `mgk_defs.mk` этих двух макросов нет. `SCP_SUPPORT=1`,
  `SCP_LOGGER_SUPPORT=1`, `SAP_SUPPORT=1`, `MTK_AEE_FEATURE=1` уже в `mgk_defs.mk`.
  33 экспорта, depends как в стоке.
- **`sensorhub`.** 13 объектов (`tiny_crc8`, `tiny_crc32`, `ready`, `ipi_comm`, `sensor_comm`,
  `sensor_list`, `transceiver`, `share_memory`, `timesync`, `debug`, `custom_cmd`,
  `sensor_freq`, `sap_custom_cmd`); include `src`, `sensor/2.0/core` (`hf_manager.h`),
  `scp/include`, `scp/rv`, misc/include; `CONFIG_MTK_SENSORHUB=1` (713),
  `CONFIG_MTK_TINYSYS_SAP_SUPPORT=1` (588) уже есть; **`CONFIG_BUILD_TARGET_TANZANITE` не
  задан** — в стоке нет charge_current-строк/импортов (`sensorhub_register_charge_current`
  и т.п.), ветка выключена; 4 экспорта (`timesync_filter_*`), depends
  `scp,mtk_tinysys_ipi,hf_manager`.
- **`simtray`.** 1 объект `simtray.c` (BUILD собирает безусловно); include `-I$(src)`;
  CONFIG-веток в коде нет (`CONFIG_SIMTRAY_STATUS` в mgk_defs нет — не влияет); 0 экспортов,
  depends —.
- **`sspm_v3`.** 6 объектов по BUILD (`sspm_helper`, `sspm_logger_impl`, `sspm_plt`,
  `sspm_reservedmem`, `sspm_sysfs`, `sspm_timesync`); include `src`, tinysys_scmi,
  misc/include; **локально `-DCONFIG_MTK_TINYSYS_SSPM_LOGGER_SUPPORT=1`** — в стоке есть
  логгер (`sspm_logger_init`, `sspm_log_read`, строки `SSPM: Can't get logger ...`), а в
  `mgk_defs.mk` этого макроса нет (есть только SCP LOGGER); `CONFIG_OF_RESERVED_MEM=y` из
  `out/.config` (sspm_reservedmem.c, 4 экспорта `sspm_reserve_mem_get_{phys,size,virt}` /
  `sspm_sbuf_get`); `CONFIG_MTK_TINYSYS_SSPM_V3=1` (591) уже есть; depends `tinysys-scmi`.

### Подпачка 2

- **`sub2af`.** 2 объекта: `sub2_lens.o` + `common/ak7371af/AK7371AF.o` (tanzanite
  `sub2/BUILD.bazel`); include `src`, `src/inc`. В стоке `sub2af.ko` — `AK7371AF` без
  суффикса `_Sub` (строки `lens_actuator_sub2_af`, `mediatek,CAMERA_SUB_TWO_AF`); в
  `emerald510` каталога `lens/vcm/proprietary/sub2` нет, emerald-драйверов в стоке нет —
  донор tanzanite как есть, патчи заголовков не нужны. 0 экспортов, depends —.
- **`subaf`.** 14 объектов: `sub_lens.o` + 13 AF-драйверов tanzanite `sub/common/*`
  (`AD5820AF`, `AD5823AF`, `AK7345AF`, `AK7371AF`, `BU6424AF`, `BU6429AF`, `DW9714AF`,
  `DW9718AF`, `DW9814AF`, `FM50AF`, `LC898212AF`, `LC898214AF`, `WV511AAF`); include `src`,
  `src/inc`. Стоковый `subaf.ko` содержит ровно эти 13 драйверов (символы с суффиксами
  `_Sub` по `sub/inc/lens_list.h`, в т.ч. `DW9718AF_GetFileName` без `_Sub` — совпадает с
  донорским заголовком); `emerald510` своих sub-драйверов не имеет (только `main/` для
  `mainaf` из B05), патчи `lens_info.h`/`lens_list.h` не нужны. 0 экспортов, depends —.
- **`tinysys_scmi` (KO `tinysys-scmi.ko`).** 2 объекта (`tinysys-scmi-drv.o`,
  `tinysys.o`); include `src` и `$(srctree)/drivers/firmware/arm_scmi` (`common.h`,
  `notify.h`); **`-DTINYSYS_SCMI_DEBUG`** (в стоке `tinysys_scmi_debug_show`,
  `tinysys scmi debug ret fail`, `scmi %s: %d, %x ...`); `CONFIG_MTK_TINYSYS_SCMI=1` уже в
  mgk_defs. **Ключевое: `-I$(srctree)/drivers/firmware/arm_scmi` должен идти ДО
  `include $(B10)/common.mk`** — иначе `<common.h>` из `tinysys.c` находит
  `drivers/misc/mediatek/sched/common.h` (и `trusted_mem/ffa_v11/common.h` из common.mk),
  ошибки `CONFIG_MAX_NR_CPUS`/`UTIL_EST` и incomplete definition `struct scmi_xfer` /
  `struct scmi_protocol_handle` (определены в `arm_scmi/protocols.h:125,176`). 6 экспортов
  `scmi_tinysys_*`, depends —.
- **`touch_boost`.** 1 объект `touch_boost.o`; `obj-m := touch_boost.o` **без
  `touch_boost-y := touch_boost.o`** (иначе Kbuild видит циклическую зависимость
  `touch_boost.o <- touch_boost.o` и `ld.lld: cannot open touch_boost.o`); include `-I$(src)`;
  **`-UCONFIG_MTK_PERF_COMMON`** — в mgk_defs макрос =1, но стоковый `touch_boost.ko` —
  обычный модуль с `init_module` (`module_init`, без `.initcall6.init`), а при
  `IS_BUILTIN(CONFIG_MTK_PERF_COMMON)` в модуле `late_initcall` не определён (`init.h`
  `#ifndef MODULE`). 0 экспортов, depends `mtk_ioctl_touch_boost` (в дереве B07).
- **`trusted_mem`.** 18 объектов: `alloc_api`, `dev_mgr`, `entry`, `peer_mgr`, `proc`,
  `region_mgr`, `ssheap_proc`, `ssheap/ssheap_lib`, `ssmr_mgr`, `ssmr/memory_ssmr`,
  `mtee_devices`, `mtee_impl/mtee_ops`, `mtee_impl/mtee_invoke`,
  `mtee_impl/tmem_carveout_heap`, `tee_devices`, `tee_impl/tee_invoke`, `tee_impl/tee_ops`,
  `tmemperf/tmemperf`. Сток — **не-FFA** вариант (`trusted_mem.ko Not Support FF-A`,
  `tmem_carveout_heap.c`), поэтому локально снимаем глобальные `CONFIG_ARM_FFA_TRANSPORT=1`
  и `CONFIG_DEVICE_MODULES_ARM_SMMU_V3=1` из mgk_defs (в стоке импорт
  `mtk_iommu_sec_init` — ветка `!(SMMU_V3) && IOMMU_MISC_SECURE`, а
  `CONFIG_MTK_IOMMU_MISC_SECURE=1` в mgk_defs есть). Локальные define по стоку:
  `-DCONFIG_ALLOC_TMEM_WITH_HIGH_FREQ=1 -DCONFIG_MTK_SECURE_MEM_SUPPORT=1
  -DCONFIG_MTK_WFD_SMEM_SUPPORT=1 -DCONFIG_MTK_PROT_MEM_SUPPORT=1
  -DMTEE_DEVICES_SUPPORT -DTEE_DEVICES_SUPPORT` (в стоке `tmemperf_*`/`tmem_high_freq`,
  `TEE_SVP`/`TEE_WFD`/`tee_smem_devs_init`, `TEE_WFD`/`MTEE_WFD`/`wfd_smem_dump_info`,
  `MTEE_PROT`; `MTEE_DEVICES_SUPPORT`/`TEE_DEVICES_SUPPORT` — `local_defines` из BUILD
  `config.bzl`); не заданы (в стоке нет): `TEST_MTK_TRUSTED_MEMORY`,
  `MTK_MTEE_MULTI_CHUNK_SUPPORT`, `MTK_HAPP_MEM_SUPPORT`, `MTK_SDSP_MEM_SUPPORT`/
  `MTK_SDSP_SHARED_MEM_SUPPORT`. Include: `src`, `public`, `ssmr`, `ssheap`, `private`,
  `tmemperf`, gud/700 `MobiCoreDriver/public`+`GP` (`tee_client_api.h` → `teec_*`),
  teei/520 `common/include`, geniezone/public и iommu — из common.mk. **Symvers-копия:**
  стоковый `trusted_mem.ko` собран kleaf-целью `tmem_ffa` с `ko_deps` на
  `mcDrvModule-ffa`, поэтому в modinfo стока `depends=...,mcDrvModule-ffa,...`, хотя на
  устройстве лежит `mcDrvModule.ko` (`name=mcDrvModule`, те же `teec_*`/CRC; в
  `stock.symvers.all` 24 символа приписаны `mcDrvModule`). `build.sh` в `prepare()` делает
  `$B/trusted_mem.symvers` (24 строки `mcDrvModule` → `mcDrvModule-ffa`, CRC/символы не
  меняются) и собирает `trusted_mem` только с ней (как `mtk-mm-monitor-controller` в B08);
  `patch_depends_to_stock.py` затем переставляет порядок. 18 экспортов, depends
  `iommu_gz,mcDrvModule-ffa,gz_tz_system`.
- `common.mk` — из b09_misc с `include $(B10)/mgk_defs.mk`; `mgk_defs.mk` — копия b09_misc
  (конфиг 2.27); `patch_depends_to_stock.py` — копия из b09_misc.

### Подпачка 3

- **`tms_device_modules`.** 7 объектов (`tms_common.o`, `nfc/nfc_common.o`,
  `nfc/nfc_driver.o`, `guidev/guide_driver.o`, `debuger/{logger,debuger,checker}.o`; `ese/`
  не собирается — в стоке нет `ese_*`), include `-I$(src)`. **Фикс по стоку:**
  сняты `-DTMS_DEBUGER_LOGGER`/`-DTMS_DEBUGER_CHECKER` (в стоке нет `logger_cache`/
  `checker_trace` и лишних импортов `__kfifo_*`, `ktime_get_real_ts64`, `seq_write`,
  `vsnprintf`), задан **`-DCONFIG_TMS_GUIDE_DEVICE=1`** (в стоке guidev активен,
  `tms_guide_init`); в `guide_driver.c` в ветке `OTHER_NFC` включены вызовы
  `nfc_i2c_dev_probe/remove/suspend/resume` (внешние из `nfc_i2c.ko` B09, symvers-строки
  в `stock.symvers.all`) → depends `nfc_i2c`. `CONFIG_TMS_ESE_DEVICE`/`CONFIG_TMS_NFC_DEVICE`
  не заданы. 0 экспортов, имп. 91/91, kCFI 62/62.
  **Фикс NFC (27.12):** 1) `GUIDEDEV_NAME` в `guide_driver.h` — `"nxp,sn-nci"` (в
  tanzanite `"tms,nfc"`), как у DT emerald (`3-0028` compatible `nxp,sn-nci`); с `"tms,nfc"`
  guide-driver не биндился. 2) `guide_driver.c` (`57d90ba`): после неудачного `nfc_hw_check`
  сразу ветка NXP PN557 (`vendor="pn557"`, `chip_type=OTHER_NFC`, `nfc_i2c_dev_probe`), как
  в стоке 305; tanzanite-`other_nfc_match` ждёт `60 00 0A 02`, а PN557 отвечает
  `60 00 09 02 …` → Not Match и fallback в TMS (`/dev/tms_nfc` вместо `/dev/nq-nci`).
  Пересобран под B17 (до-122 настройки: `OUT=out`, `SYMVERS=stock305/stock.symvers.all`,
  clang r547379, без `GKI122`/`STABLE`; стенд `/mnt/ssd/kernel-src/b17-tms-build/`):
  `verify_mod.py` OK (имп. 91/91, kCFI 62/62 real-diff 0, depends `nfc_i2c`), vermagic
  `6.12.30-4k-g6e872b4863d6`, sha256 `27118add…`, 110568 Б.
- **`trace_mmstat`.** 1 объект `trace_mmstat.c`; include `-I$(src)`;
  `CONFIG_MMSTAT_TRACER=1` (161), `CONFIG_MTK_GPU_SUPPORT=1` (290), `CONFIG_ZSMALLOC=1` (716)
  уже в `mgk_defs`; `CONFIG_MTK_ION` не задан (в стоке `dmabuf_pool`, не `ion`). 0 экспортов,
  имп. 53/53, kCFI 21/21, depends `mtk_gpu_hal`.

## Сборка и проверка

Стенд `/mnt/ssd/kernel-src/b10-misc-build/` (`mods/`, `stripped/`, `verify/*.json`), лог
`build-20261226.log` (`BUILD_OK`, `ИТОГ: 12/12 OK`), запуск — `build.sh` в защищённом
юните (`systemd-run --user --unit=emerald-kernel-mod ... -p OOMScoreAdjust=800
-p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 bash .../b10_misc/build.sh`).
`verify_mod.py` 12/12 OK; `strip` в `stripped/`, `patch_exports_to_stock.py` (0 CRC у 10,
3 CRC у `trusted_mem`, 1 CRC у `tinysys_scmi`), `patch_depends_to_stock.py` (порядок
совпал у 11, переставлен у `trusted_mem`). Подготовка подпачек —
`/mnt/ssd/kernel-src/b10-misc-build/prep-sub1.md`, `prep-sub2.md`, `prep-sub3.md`; разборы
правок — `verify/tinysys-scmi-fix.md`, `verify/touch-boost-fix.md`,
`verify/trusted-mem-risk.md`.
Статус: собраны, сверены, в дереве, прошиты и проверены на телефоне 26.12 (12/12 `Live`);
в `status.tsv` все 12 — `tested`.

## Проверка на телефоне (26.12, ~13:33, слот `_a`, 2.27, userdebug)

Прошито 26.12 ~13:31: `vendor_boot_a` =
`e38d0daeb092ebc5bca450e6df4237ef72d41eb91bf14b08e21dfd56fd76e10c` (67 108 864 Б) из
bootloader; `vendor_dlkm_a` =
`5588e3bed46a041ed9c307f8a370203cb809d2975e260e26c1f759b720fa3e14` (49 135 616 Б) из
fastbootd с `resize-logical-partition vendor_dlkm_a 49135616` (раздел вырос
47 992 832 → 49 135 616; база B09 — `vendor_boot_a a76a410a…`, `vendor_dlkm_a ef66646d…`).
Образы — `/mnt/ssd/kernel-src/b10-misc-image/`. Бэкап/откат B09 —
`/mnt/hdd/emerald-backups/kit-20261226-b10/` (`vendor_boot_a-b09-base.img` `a76a410a…`,
`vendor_dlkm_a-b09-base.img` `ef66646d…`, `SHASUMS.txt`; откат — `vendor_boot_a` из
bootloader, `vendor_dlkm_a` из fastbootd с resize обратно 47992832).

- `boot_completed=1`, `Enforcing`, `userdebug`, `adb root`; **12/12 B10 `Live`** + 12 B09
  `Live`; **12/12 initcall `returned 0`** (`rt4831a_drv`, `tinysys_scmi`, `tms_device_modules`,
  `sspm_v3`, `scp`, `sensorhub`, `trusted_mem`, `subaf`, `sub2af`, `trace_mmstat`, `simtray`,
  `touch_boost`); 10 `.ko` в `/vendor_dlkm/lib/modules` совпали sha256 со сборкой
  (`scp 015dfcb7`, `sensorhub 5a364ed8`, `simtray 1c2801c6`, `sspm_v3 2d90c572`,
  `sub2af 32f3e168`, `subaf 4119e570`, `touch_boost 9c920d0e`, `trusted_mem 876c9727`,
  `tms_device_modules d69ca5e1`, `trace_mmstat ba83e261`). 2
  ramdisk `.ko` (`rt4831a_drv` `bdf41746`, `tinysys-scmi` `c72280ad`) подтверждены в образе
  (cpio) и Live/initcall 0 (на телефоне путей `/lib/modules` и `/vendor_ramdisk` нет — как
  в B09).
- dmesg: Oops 0, BUG 0, kCFI 0, hung task 0, 5 WARNING (те же, что в B09: regulator core,
  proc_register, device_create_file, e2fsck linker, eBPF); logcat FATAL/ANR 0 (известный
  `MI_RIC`), новых падений в dropbox нет (panic 6/hung task 0 как в B09). Wi-Fi `wlan0` UP
  `192.168.1.238`, battery 100 % `Charging` USB, thermal 0. Логи —
  `~/projects/emerald-build/logs/phone/2026-12-26-1345-b10-misc-test/`.

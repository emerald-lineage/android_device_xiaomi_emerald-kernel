# b10_misc — волна B10 (mtk-misc): подпачка 1 из 12 (5 модулей) — собраны, сверены, в дереве; НЕ прошиты (26.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12 (`MTK_kernel_device_modules`).
**Подпачка 1 (5 из 12):** **vendor_ramdisk** — `rt4831a_drv` (`rt4831a_drv.ko`, dep
`leds-mtk`); **vendor_dlkm** — `scp` (`scp.ko`, dep
`clk-common,mtk_tinysys_ipi,emi-mpu,mtk-afe-external,mtk-mbox,aee_aed,pinctrl-mtk-common-v2_debug`),
`sensorhub` (dep `scp,mtk_tinysys_ipi,hf_manager`), `simtray`, `sspm_v3` (dep `tinysys-scmi`).
Остальные 7 модулей B10 (подпачки 2–3): `sub2af`, `subaf`, `tinysys_scmi`,
`tms_device_modules`, `touch_boost`, `trace_mmstat`, `trusted_mem`.
Стоковые `.ko` для сверки — `stock-vramdisk` и `stock-dlkm/lib/modules`. Каталог `b10_misc`,
стенд `/mnt/ssd/kernel-src/b10-misc-build/`: `modules/b10/`, `b10-build/`, `b10-image/` заняты
волной B10 connectivity/IOMMU (25.12).

**Подпачка 1: 5/5 модулей собраны (`BUILD_OK`, `ИТОГ: 5/5 OK`), сверены (`verify_mod.py`
5/5 OK) и лежат в дереве** (`vendor_dlkm/`, `vendor_ramdisk/`); **на телефон НЕ
прошивались** — тестовый образ (`vendor_boot` + `vendor_dlkm`), бэкап, ревью `install`,
прошивка и телефонная проверка — после сборки всех 12 модулей B10.

## Состав (подпачка 1)

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `rt4831a_drv` | vendor_ramdisk | tanzanite `.../gate_ic/rt4831a_drv.c` (+ `gate_i2c.h`) | 31328 / `bdf417461ed2705ba32c612cacce1511f21738c574acaaf1f67657252ea8156d` | OK: 15/15, 11/11 (0), 7/7, `leds-mtk` |
| `scp` | vendor_dlkm | tanzanite `.../scp/rv/` (16 `.c` по `rv/BUILD.bazel`; не `cm4`) | 394176 / `015dfcb792afba73cac2ee9a5ef7b6f0fbf67d298fd2da237ba5873f5ac6e7e2` | OK: 153/153, 235/235 (0), 33/33, `clk-common,mtk_tinysys_ipi,emi-mpu,mtk-afe-external,mtk-mbox,aee_aed,pinctrl-mtk-common-v2_debug` |
| `sensorhub` | vendor_dlkm | tanzanite `.../sensor/2.0/sensorhub/` (13 `.c`) | 132688 / `5a364ed89b8f94804a95329e3993dc6fe87bc980dd76160046ed711e70b082f2` | OK: 89/89, 114/114 (0), 4/4, `scp,mtk_tinysys_ipi,hf_manager` |
| `simtray` | vendor_dlkm | tanzanite `.../simtray/simtray.c` | 15480 / `1c2801c661f411697a3a4e2b755d13054fbaae364b7c184495bbf88800aafd60` | OK: 12/12, 5/5 (0), 0/0, — |
| `sspm_v3` | vendor_dlkm | tanzanite `.../sspm/v3/` (6 `.c`: `sspm_helper`, `sspm_logger_impl`, `sspm_plt`, `sspm_reservedmem`, `sspm_sysfs`, `sspm_timesync`) | 50288 / `2d90c572517ecb213dccd546209a325fe65b3921580e287bcb9cbc2209b7e633` | OK: 51/51, 37/38 (0), 5/5, `tinysys-scmi` |

**5/5 OK**: импорты 100 % (CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(`patch_exports_to_stock.py`: 0 CRC пропатчено у всех 5), `depends` и modinfo совпадают со
стоком (`patch_depends_to_stock.py`: порядок у всех 5 совпал без правки). У `sspm_v3`
kCFI 37/38 при real-diff 0 — 1 локальная функция built.

## Отличия конфигурации и грабли

- **`rt4831a_drv`.** 1 объект `rt4831a_drv.c` (BUILD `gate_ic`); include `-I$(src)`,
  `drivers/leds` (`leds-mtk.h`); `CONFIG_LEDS_MTK=1` (346) и `CONFIG_RT4831A_I2C=1` (289) уже
  в `mgk_defs.mk` (ветка `LEDS_BRIGHTNESS_CHANGED` + `leds-mtk.h`); Makefile донора
  закомментирован. 7 экспортов, depends `leds-mtk`.
- **`scp`: версия `rv` (не `cm4`).** В стоковом `scp.ko` строки путей
  `scp/rv/{scp_helper,scp_excep,scp_wrapper_ipi,scp_dvfs,sap,...}.c` → 16 объектов по
  `rv/BUILD.bazel` (`rv/scp_helper.o`, `scp_excep.o`, `scp_wrapper_ipi.o`, `scp_irq.o`,
  `scp_logger.o`, `scp_l1c.o`, `scp_scpctl.o`, `scp_chre_manager.o`, `scp_feature_table.o`,
  `scp_awake.o`, `scp_dvfs.o`, `scp_hwvoter_dbg.o`, `scp_low_pwr_dbg.o`,
  `scp_mbrain_dbg.o`, `scp_tmon_dbg.o`, `sap.o`), а не `cm4` (в `status.tsv` source_path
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
- `common.mk` — из b09_misc с `include $(B10)/mgk_defs.mk`; `mgk_defs.mk` — копия b09_misc
  (конфиг 2.27); `patch_depends_to_stock.py` — копия из b09_misc.

## Сборка и проверка

Стенд `/mnt/ssd/kernel-src/b10-misc-build/` (`mods/`, `stripped/`, `verify/*.json`), лог
`build-20261226.log` (`BUILD_OK`, `ИТОГ: 5/5 OK`), запуск — `build.sh` в защищённом юните
(`systemd-run --user --unit=emerald-kernel-mod ... -p OOMScoreAdjust=800 -p MemoryHigh=11G
-p OOMPolicy=continue -p Nice=10 bash .../b10_misc/build.sh`). `verify_mod.py` 5/5 OK;
`strip` в `stripped/`, `patch_exports_to_stock.py` (0 CRC у всех 5),
`patch_depends_to_stock.py` (порядок зависит совпал у всех 5). Подготовка подпачки —
`/mnt/ssd/kernel-src/b10-misc-build/prep-sub1.md`. Статус: собраны, сверены, в дереве; НЕ
прошиты; в `status.tsv` 5 строк B10 — `verified` (правит оркестратор).

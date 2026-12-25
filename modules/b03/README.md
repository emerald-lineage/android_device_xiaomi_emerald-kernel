# b03 — волна B03: 12 модулей mtk-misc из исходников (25.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules`): ccci/ccmni/clkbuf/cpudvfs/cpuqos/elliptic/extcon.
Десять модулей идут в `vendor_dlkm/`, два — в `vendor_ramdisk/` (`clkbuf`,
`extcon-mtk-usb`). Стоковые `.ko` для сверки — `stock-dlkm/lib/modules` и `stock-vramdisk`.

## Состав

| Модуль | Раздел | Источник (tanzanite DMP) | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `ccci_ccif` | vendor_dlkm | `eccci/hif/{ccci_hif_ccif,ccci_ringbuf}.c` | 118224 / `76b4f1afd7d968ecc9bab623b711817289ddd5943418307e945fd75f29f7b4b4` | OK: 66/66, 47/47 (0), 3/3, `ccci_util_lib,ccci_md_all,irq-dbg` |
| `ccci_dpmaif` | vendor_dlkm | `eccci/hif/*` (14 `.c`) | 407264 / `5c1c7140ef5208bbb6a13fdf5088e58a40d271a26b6359685af8cea464b40ce5` | OK: 145/145, 231/235 (2, +4 лок.), 0/0, = сток |
| `ccci_fsm_scp` | vendor_dlkm | `eccci/fsm/ccci_fsm_scp_c.c` | 46136 / `f35a489f0cc99c92e4f82d481267893ba3df121bd4510bb49a831148b70053cd` | OK: 48/48, 17/17 (0), 0/0, = сток |
| `ccci_md_all` | vendor_dlkm | `eccci/{ccci_bm,ccci_core,ccci_modem}.c`, `eccci/port/*` (+ swtp-gpio/proc/input патч стока в `ccci_swtp.c/.h`), `udc/udc.c`, `fsm/*` (18), `hif/ccci_hif.c` | 1044944 / `668461f3a22675060e97e7d83647f21cb418232c8e0908af5f67b538da410597` | **RISK** только depends names (`device-apc-common` вместо `device-apc-common-legacy`, `mediatek_drm_v1` вместо `mediatek-drm`); импорты 216/216, kCFI 386/386 real-diff 0, экспорты 49/49 |
| `ccci_util_lib` | vendor_dlkm | `ccci_util/*` (14 `.c` из Makefile) | 229352 / `04d5da1c8748e646a6178f96794f9ccc75f44c920df3dca1ea93d8f1ca02f804` | **RISK** только порядком depends: сток `mrdump,aee_aed`, сборка `aee_aed,mrdump`; импорты 69/69, kCFI real-diff 0, экспорты 45/45 |
| `ccidvfs` | vendor_dlkm | `cci_lite/cci-dbg-lite.c` | 15264 / `ddbc37967d5e1950c7d906472ad22350a90944fc26684da22ce25969e16758a1` | OK: 8/8, 4/4 (0), 3/3, `cpufreq_sugov_ext` |
| `ccmni` | vendor_dlkm | `ccmni/ccmni.c` | 53720 / `bfedf49837f3bb71ca2c0c3d971cdd78aa3578cf21b4549b13e783fea3c308ce` | OK: 63/63, 31/31 (0), 5/5, `rps_perf` |
| `clkbuf` | vendor_ramdisk | `clkbuf/src/*` (19 `.c` из BUILD.bazel) | 209760 / `6b87448e0fac1e01d0dc85f02f01f7c3df58473a33cc562a8c8c0164917d974a` | OK: 39/39, 82/82 (0), 2/2, — |
| `cpudvfs` | vendor_dlkm | `cpufreq_lite/{cpufreq-dbg-lite,mtk_freq_qos,pf_ctrl}.c` | 103232 / `d3ff5e15c32068f2173eb00424502ad66f2bf737f7df550eaf54cddd1fd06722` | OK: 92/92, 62/63 (1, +1 лок.), 3/3, — |
| `cpuqos_v3` | vendor_dlkm | `cache-auditor/cpuqos_v3/{cpuqos_sys_common,cpuqos_v3_proto}.c` | 104392 / `10185a0031e93b2fc4022606efa50e87c8e51a3bc573ef89977ad8014ac96934` | OK: 74/74, 102/102 (0), 10/10, — |
| `elliptic-ultrasound` | vendor_dlkm | `elliptic/{elliptic,elliptic_mixer_controls,elliptic_sysfs}.c`, `io_modules/mtk/elliptic_data_mtk_io.c` | 108576 / `294135d06a0ca6cc05f508cbb9a8336775c304f7dfc9807cbac89d8b52b714d2` | OK: 65/65, 99/99 (0), 1/1, `scp,mtk_tinysys_ipi` |
| `extcon-mtk-usb` | vendor_ramdisk | `extcon/extcon-mtk-usb.c` | 40808 / `d59969f3601ea874446e2e8f7c63962e6ac007a603957a09358aab0d3013a0cf` | OK: 59/59, 22/23 (1, +1 лок.), 0/0, `tcpc_class` |

**10/12 OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(CRC пропатчены `patch_exports_to_stock.py`: `ccci_md_all` 9, `ccmni` 2, остальные 0),
`depends` = сток. Локальные лишние символы: `ccci_dpmaif` +4 (`apply_qos_rps`,
`dpmaif_rxq_stop_lro`, `spd_qos_tbl_init`, `update_tx_done_affinity`), `cpudvfs`
+`create_cpufreq_debug_fs`, `extcon-mtk-usb` +`mtk_usb_extcon_procfs_init`; у
`ccci_md_all` +6 локальных (real-diff 0). Opcode-diff: `ccci_dpmaif` 2, `ccci_md_all` 4,
`ccci_util_lib` 2, `cpudvfs` 1, `extcon-mtk-usb` 1.

## Отличия конфигурации и грабли

- **`ccci_md_all`:** обязательны `-DCONFIG_MTK_EMI_LEGACY=1` (иначе `smpu_clear_md_violation`,
  `mtk_emiisu_record_off`, `mtk_smpu_md_handling_register` — их нет в стоковых `emi`/`emi-mpu`),
  `-UCONFIG_DEVICE_MODULES_SPMI_MTK_PMIF` (иначе `register_spmi_md_force_assert`,
  `spmi_dump_pmif_record_reg` из `spmi-mtk-pmif`, которого нет в стоковом разделе) и
  `-DCONFIG_DEVICE_MODULES_MTK_DEVAPC=1` (как в B02 `adsp`: `register_devapc_vio_callback`,
  `device-apc-common`). **Патч стока 305 в `ccci_swtp.c/.h`** (C3T-доработка, как в стоковом
  `.ko`): `MAX_PIN_NUM=1` и один `swtp_of_match`/`irq_name` (в живом dtphone `/soc/swtp` один
  узел `debounce=0`, `deb-gpios`, `interrupts=24/8`, `swtp-gpio`), `gpio_request("swtp-gpio")`,
  `/proc/gpio_status` (`proc_ops` + `seq_read`/`single_open`/`seq_printf`, `swtp_gpio_proc_open/show`),
  input-устройство `swtp` с `KEY_TABLE0` (249) / `KEY_TABLE1` (250) и `input_report_key`/`input_sync`
  в обработчике IRQ; `struct swtp_t` с `MAX_PIN_NUM=1` = 240 Б, как в стоке. Импорты
  216/216 CRC равны стоку, kCFI 386/386 real-diff 0, экспорты 49/49. RISK только по
  `depends` names: `device-apc-common`/`mediatek_drm_v1` — реальные имена модулей образа
  (сток в modinfo пишет имена графа сборки `device-apc-common-legacy`/`mediatek-drm`, см.
  B01/B12).
- **`ccci_util_lib`:** RISK только порядком `depends`: сток `mrdump,aee_aed`, сборка
  `aee_aed,mrdump` (modpost порядок разрешения символов; на загрузку не влияет). Импорты,
  экспорты и kCFI (real-diff 0) равны стоку.
- **`ccci_fsm_scp`:** `-DCCCI_KMODULE_ENABLE`, нужен `scp_ipi.h` (`-I$(DMP)/.../scp/include`).
- **`ccci_ccif`/`ccci_dpmaif`:** `-DCCCI_KMODULE_ENABLE`; у `ccci_dpmaif` ещё `-DRX_PAGE_POOL`;
  `ccci_util_lib` тоже собирается с `-DCCCI_KMODULE_ENABLE`.
- **`ccmni`:** `-DCCCI_CCMNI_MODULE -DMET_USER_EVENT_SUPPORT` (как в Makefile при `m`).
- **`cpuqos_v3`:** `-DCONFIG_MAX_NR_CPUS=8` (из Kconfig `sched`, `common.h` требует для
  `FLT_NR_CPUS`).
- **`clkbuf`:** имя `clkbuf.ko`, 19 `.c` из BUILD.bazel (`dcxo-6358-tb`/`6366-tb`/`6685-tb`,
  `dcxo-6359p`), include `-I$(src)/src` и `-I$(DMP)/drivers/mfd`.
- **`elliptic-ultrasound`:** имя с дефисом (`obj-m := elliptic-ultrasound.o`), 4 файла из
  BUILD.bazel, `INCS` содержат `scp/include`, `scp/rv`, `sensor/2.0/core`, `audio_ipi`.

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b03/build.sh
```

`src/` — каталоги tanzanite `MTK_kernel_device_modules/drivers/misc/mediatek/{eccci,ccci_util,
cci_lite,ccmni,clkbuf,cpufreq_lite,cache-auditor,elliptic,extcon}` (233 файла), `mk/` — 12
Makefile, `common.mk`/`mgk_defs.mk` (копия B02 + B03 include), `build.sh`. Стенд —
`/mnt/ssd/kernel-src/b03-misc-build/` (старое имя `b03-build` занято audio-волной
`modules/audio_b03`). Сборка в юните `emerald-kernel-mod` (~22 с, пик 325 МБ), выходы —
`/mnt/ssd/kernel-src/b03-misc-build/stripped/*.ko`.

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b03-misc-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

10/12 OK, 2 RISK (только `depends`/отсутствующая в исходниках swtp-ветка, см. выше).

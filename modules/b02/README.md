# b02 — волна B02: 12 модулей mtk-misc/platform-mtk из исходников (25.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules`) и emerald510 (список камер `camera_eeprom`).
Шесть модулей идут в `vendor_dlkm/` (`adsp`, `archcounter_timesync`, `atf_logger`,
`btif_drv`, `camera_eeprom`, `mtk_tinysys_ipi`), семь — в `vendor_ramdisk/`
(`aee_aed`, `aee_hangdet`, `aee_rs`, `blocktag`, `bootprof`, `cache-parity`,
`mtk_tinysys_ipi`); `mtk_tinysys_ipi` лежит в обоих разделах, как в стоке.
Стоковые `.ko` для сверки — `stock-dlkm/lib/modules` и `stock-vramdisk`.

## Состав

| Модуль | Раздел | Источник (tanzanite DMP) | Размер / sha256 (stripped) | verify_mod (имп. / kCFI / эксп. / depends) |
|---|---|---|---|---|
| `adsp` | vendor_dlkm | `drivers/misc/mediatek/adsp` (17 `.c` из BUILD.bazel) | 206328 / `1c29beb121f16340ae5aeddf87d33eedb7913b39031ba9babec525640c819f05` | OK: 142/142, 188/188 (0, +1 лок.), 60/60, `device-apc-common,aee_aed,emi-mpu,irq-dbg,mtk-mbox,mtk_slbc,emi,mrdump,clk-common` |
| `aee_aed` | vendor_ramdisk | `drivers/misc/mediatek/aee/aed/{aed-main,aed-debug,aee-common,slog}.c` | 157256 / `a68b3cf43e4965d3865c0c1872acf8dab2c56d2b304f351c70abc28558666881` | OK: 130/130, 117/118 (3), 12/12, — |
| `aee_hangdet` | vendor_ramdisk | `drivers/misc/mediatek/aee/hangdet/{hangdet,sched_debug,timer_list_debug}.c` | 102424 / `acfa4029e6c8c4f637c0f714955efe36e220a5c4876c3f8fe12c752c83e356f2` | OK: 96/96, 37/38 (2), 0/0, `mrdump` |
| `aee_rs` | vendor_ramdisk | `drivers/misc/mediatek/aee/aed/aee_rs.c` | 14808 / `2d96163e4b149b3a08ede9c2de01888c9134709e04d741099fabd2621c05b146` | OK: 8/8, 8/8 (0), 0/0, `aee_aed` |
| `archcounter_timesync` | vendor_dlkm | `drivers/misc/mediatek/cam_timesync/archcounter_timesync.c` | 17864 / `02039ac147814b8b116f3c50dd4002218344af32d13055774fd0bb5cd6183ab1` | OK: 6/6, 7/7 (0), 5/5, — |
| `atf_logger` | vendor_dlkm | `drivers/misc/mediatek/atf/{atf_log,tfa_debug}.c` | 45432 / `9f5dfdcd66bc3ad40abb037e2fd79464b9e9b6b8a5c92753a15e69b7e0a12693` | OK: 36/36, 29/29 (0), 0/0, — |
| `blocktag` | vendor_ramdisk | `drivers/misc/mediatek/blocktag/{blocktag-core,blocktag-mictx,blocktag-earaio,blocktag-ufs,blocktag-mmc,blocktag-fuse-trace}.c` | 203320 / `2de96d37dbab7a60bcf97bb4aadfeb349bbbaba5e29c83a281104ade4fc8315a` | OK: 101/101, 120/120 (1), 15/15, `mrdump` |
| `bootprof` | vendor_ramdisk | `drivers/misc/mediatek/mtprof/bootprof_main.c` | 39344 / `2dbe898a2c6a35a751c4254924f492444cf9d7be1fe13cad346372d392c7169c` | OK: 37/37, 14/14 (0), 3/3, — |
| `btif_drv` | vendor_dlkm | `drivers/misc/mediatek/btif/common/{mtk_btif,mtk_btif_exp,btif_dma_plat,btif_plat}.c` | 210576 / `a8e8614652f2422d7a690fbdc8d787c38f42f7f41d6a49afcb5fc571691a05c8` | OK: 82/82, 153/153 (0), 14/14, — |
| `cache-parity` | vendor_ramdisk | `drivers/misc/mediatek/sda/cache-parity.c` | 45032 / `45de5ce35b9fca8c575bdf9f464903b958b394781b3f5f92baa4fc5c72ff30f9` | OK: 47/47, 13/13 (1), 0/0, `aee_aed,mrdump` |
| `camera_eeprom` | vendor_dlkm | `cam_cal/src/common/v2/*` + `custom/*` (список сенсоров — emerald510) | 31976 / `8b6de55ea1cc8dc8a41469b55a72e230612b9fc19029817ad69f56ce828d41e0` | OK: 33/33, 19/19 (0), 0/0, — |
| `mtk_tinysys_ipi` | оба | `drivers/soc/mediatek/mtk_tinysys_ipi.c` | 32952 / `c5034f005a4f2a2998fc22a125b0dc985c58ff0aca10c55854a126b227528c06` | OK: 29/29, 13/13 (0, +1 лок.), 10/10, `mtk_rpmsg_mbox,mtk-mbox` |

**12/12 OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0, экспорты совпадают
(CRC пропатчены `patch_exports_to_stock.py`: `adsp` 16, `mtk_tinysys_ipi` 10, `blocktag` 9,
`btif_drv` 1, остальные 0), `depends` = сток. Локальные лишние символы (в стоке
заинлайнены/выкинуты оптимизатором, kCFI не ломают): `adsp` +`adsp_exception_dump`,
`atf_logger` +`lookup_reserved_memory`, `mtk_tinysys_ipi` +`ipi_timeout_dump`,
`aee_hangdet` +4, потерян 1 (`kwdt_dump_func`); opcode-diff: `aee_aed` 3 (1 общая),
`aee_hangdet` 2, `blocktag` 1, `cache-parity` 1.

## Отличия конфигурации и грабли

- **`camera_eeprom`:** `custom/cam_cal_list.c` в tanzanite — список tanzanite (10 сенсоров
  под `CONFIG_BUILD_TARGET_TANZANITE`), у стока 305 другой: 12 emerald-сенсоров
  (`S5KHP3_OFILM/SUNNY/SAMSUNG`, `OV64B40_SUNNY`, `OV16A1Q_*`, `GC16B3_*`, `OV08D10_*`,
  `OV02B10_*`) в начале + общий список tanzanite (42 записи, `g_camCalList` 0x540 байт).
  12 записей взяты из emerald510 `cam_cal_list.c`, общий список — из tanzanite; данные
  `g_camCalList` совпали со стоком байт-в-байт. Заголовок `kd_imgsensor.h` — emerald510
  (в нём другие ID: `S5KHP3_OFILM` 0x1B73, `S5KHP3_SAMSUNG` 0x1B74, `OV08D10` 0x56084700/01),
  к нему добавлены 6 недостающих ID общего списка (`HI1339*`, `OV13B10LZ`, `IMX06C`,
  `S5KJN1SQ03`); `-I$(src)/inc` должен идти **до** `$(INCS)` (`ccflags-y := -I$(src)/inc ...`),
  иначе перехватывает `kd_imgsensor.h` из tanzanite.
- **`adsp`:** обязателен `-DCONFIG_DEVICE_MODULES_MTK_DEVAPC=1` и
  `-DCONFIG_MTK_EMI_LEGACY=1` (без него нет `mtk_emimpu_*` и зависимости `emi-mpu`).
  `CONFIG_MTK_SLBC/EMI/USB_OFFLOAD/MTK_AUDIODSP_SUPPORT` уже в `mgk_defs.mk`.
- **`aee_hangdet`:** нужен `-I$(DMP)/drivers/misc/mediatek/aee/mrdump` (`mrdump_helper.h`,
  `mrdump_private.h`), `-DMTK_HANGDET_TEST_ENABLED=0`; `../../..` include на
  `tick-internal.h` находит `-I$(srctree)/kernel` из common.mk.
- **`blocktag`:** включены ufs/mmc/fuse-trace (`CONFIG_DEVICE_MODULES_SCSI_UFS_MEDIATEK`,
  `CONFIG_DEVICE_MODULES_MMC_MTK_PRO`, `CONFIG_MTK_FUSE_TRACER` из `mgk_defs.mk`); нужны
  `-I$(srctree)/fs/fuse` и `-I$(srctree)/include/{scsi,ufs}`. `blocktag-pm-trace.c` и
  `fscmd-trace.c` не включены (флаги не заданы, импорты 101/101 = сток).
- **`btif_drv`:** в `src/` сохранена структура `btif/common/`; `-DBTIF_DBG_SUPPORT=0`.
- **`cache-parity`:** имя модуля в стоке с дефисом (`cache-parity.ko`), в `mk` —
  `obj-m := cache-parity.o`.
- **`mtk_tinysys_ipi`:** один и тот же `.ko` в обоих разделах, как в стоке.
- **`aee_aed`/`aee_rs`:** `aee_rs` собирается из копии `aed/` (нужен `aed.h`).

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b02/build.sh
```

`src/` — 95 файлов из tanzanite `MTK_kernel_device_modules` (+ emerald510
`kd_imgsensor.h`), `mk/` — 12 Makefile, `common.mk`/`mgk_defs.mk` (копия B01), `build.sh`.
Сборка в юните `emerald-kernel-mod` (~15 с, пик 271 МБ), выходы —
`/mnt/ssd/kernel-src/b02-build/stripped/*.ko`.

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b02-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

12/12 OK.

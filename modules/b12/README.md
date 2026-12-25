# b12 — волна B12: 12 модулей camera/platform-mtk/display из исходников (25.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules`), `Xiaomi_Kernel_OpenSource` (`drm_gem_dma_helper.c`,
`drm_fb_dma_helper.c`) и `emerald510` (драйверы сенсоров камеры и их список/ID;
фреймворк imgsensor — tanzanite 6.12). Пять модулей идут в `vendor_dlkm/`
(`camera_mem`, `camera_rsc_isp6s`, `cmdq-sec-drv`, `devmpu`, `imgsensor_isp6s`), семь —
в `vendor_ramdisk/` (`cmdq_helper_inf`, `cmdq-platform-mt6789`, `device-apc-common`,
`device-apc-mt6789`, `drm_dma_helper`, `mtk-mml`, `mtk_sync`). Стоковые `.ko` для сверки —
`stock-dlkm/lib/modules` и `stock-vramdisk`.

## Состав

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI (op) / эксп. / depends) |
|---|---|---|---|---|
| `camera_mem` | vendor_dlkm | `drivers/misc/mediatek/camera_mem/camera_mem.c` | 48576 / `004d75dfeeb4d607fb3f741a36cd16819437076e66c25693cd80f90b6eaa9461` | OK: 51/51, 19/22 (3, +3 локальных), 0/0, `mtk_sec_heap` |
| `camera_rsc_isp6s` | vendor_dlkm | `.../cameraisp/rsc` (`engine_request.c`, `isp_6s/camera_rsc.c`) | 101192 / `2faebe6e5565f305c856c6fa96118ad3a7a77c79f3ca4e5a4cbf37fe69d884a3` | OK: 94/94, 44/45 (4, +1 локальная), 9/9, `mtk-cmdq-drv-ext,irq-dbg` |
| `cmdq-sec-drv` | vendor_dlkm | `.../cmdq/mailbox` (`cmdq_sec_mtee.c`, `cmdq_sec_pkvm.c`, `cmdq-sec-mailbox.c`, `cmdq-sec-helper.c`) | 136208 / `f8a87d9b48c7c5d68fa8f8a03846dad94b4b8e240bbd76a396fc694c418bf09b` | OK: 111/111, 60/61 (0, +1 локальная), 23/23, `gz_tz_system,mtk-cmdq-drv-ext,mmprofile,aee_aed` |
| `devmpu` | vendor_dlkm | `drivers/soc/mediatek/devmpu/devmpu.c` | 24192 / `194a08898e5143c0a2fa266da395919eac9239960142c1194febaff323850247` | OK: 14/14, 6/6 (0), 2/2, `aee_aed` |
| `imgsensor_isp6s` | vendor_dlkm | tanzanite `imgsensor/src` 6.12 + 12 сенсоров, `imgsensor_sensor_list.c`/`kd_imgsensor.h`/`imgsensor_pwr_seq.c` из emerald510 | 968864 / `7de37832a52c87f79e7fca36969d7d3fd1f462d2170ec188d0ed9a65cab55fc5` | OK: 121/121, 228/262 (5, +34 локальных), 2/2, `clk-common` |
| `cmdq_helper_inf` | vendor_ramdisk | `drivers/misc/mediatek/mdp/cmdq_helper_inf.c` | 19248 / `f15aec095ea187da63f379ae999e78f081ddc0e014e814be52d8f00bcae18734` | OK: 5/5, 8/8 (0), 13/13, `mtk-cmdq-drv-ext` |
| `cmdq-platform-mt6789` | vendor_ramdisk | `.../cmdq/mailbox/cmdq-platform-mt6789.c` | 14008 / `624bd17c001f9f43b828e23ad14a2cfb4cfa8e5312a3023f6244cef13c8afba2` | OK: 2/2, 8/8 (0), 0/0, `mtk-cmdq-drv-ext` |
| `device-apc-common` | vendor_ramdisk | `drivers/soc/mediatek/devapc/devapc-mtk-multi-ao.c` | 87936 / `ccfc76cb83e8d457a977dffe314d2eb61334cac1a147494b112eaba2e9928ad1` | OK: 39/39, 25/27 (2, +2 локальных), 8/8, `aee_aed` |
| `device-apc-mt6789` | vendor_ramdisk | `drivers/soc/mediatek/devapc/devapc-mt6789.c` | 78224 / `465bed6833766c8bff9a9b1cbfe4d94255f00af6cdc203747b1883c8c24eb6bb` | OK: 9/9, 10/10 (0), 0/0, `device-apc-common` |
| `drm_dma_helper` | vendor_ramdisk | XOS `drivers/gpu/drm/{drm_gem_dma_helper,drm_fb_dma_helper}.c` | 32432 / `dd6bcb32bc7cab3ed3c1a6f7a5651da91f086a1682992bef90dc876b6f5129c2` | OK: 39/39, 20/20 (0), 16/16, — |
| `mtk-mml` | vendor_ramdisk | `drivers/gpu/drm/mediatek/mml` (37 объектов + `mtk-mml-mmp.o`) | 2265728 / `bdd672f14b1dac132ab0a6e9b7aad816083fbb74583dee673a92478fe7d07af8` | OK: 268/268, 705/706 (3, +1 локальная), 41/41, `mtk-cmdq-drv-ext,mmprofile,aee_aed,system_heap,mtk-icc-core,mtk-smi,mtk_slbc,mtk_sync` |
| `mtk_sync` | vendor_ramdisk | `drivers/gpu/drm/mediatek/mediatek_v2/mtk_sync.c` | 24408 / `ef98b32eb1f2e4906961b08aa5ac89b054515c36f2436f100b808f8961238570` | OK: 31/31, 14/14 (0), 6/6, — |

Все 12/12 **OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0 (в скобках — отличия
только по опкодам; через запятую — локальные функции, которых в стоке нет), экспортные CRC равны
стоку (`patch_exports_to_stock.py`: `cmdq-sec-drv` 18, `drm_dma_helper` 15, `mtk-mml` 10,
`device-apc-common` 4, `cmdq_helper_inf` 3, `mtk_sync` 1; остальные 0), `depends` совпадает со
стоком.

## Отличия конфигурации и грабли

- **`mtk_sync`:** исходник в `mediatek_v2/mtk_sync.c`, а не в `dummy_drm/mtk_sync.c` (как в
  `status.tsv`): только в `mediatek_v2` есть экспорт `mtk_sync_share_fence_create` (6 экспортов
  стока, в `dummy_drm` 5).
- **`mtk-mml`:** сток собран без V4L2/m2m-пути и без SMMU v3-проверки: `-DCONFIG_MTK_MML_LEGACY=1`
  (убирает `mtk-mml-m2m-adaptor` V4L2-импорты и depends `tinysys-scmi`) и
  `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3` (иначе `smmu_v3_enabled()` из `mtk-smmu-v3.h` тянет
  `of_find_compatible_node`). `mtk-mml-mmp.o` включён (`CONFIG_MMPROFILE=1`, в стоке `mml_mmp_init`);
  `MML_STASH_SUPPORT=1`; `MML_DL_SUPPORT`/`MML_IR_SUPPORT` не заданы (мультимедиа-вариант
  `mgk_internal` отсутствует — сток без `mml_pq_ir_*`). Локальная `get_mm_bw_data_for_mbrain`
  (kCFI +1).
- **`imgsensor_isp6s`:** фреймворк — tanzanite 6.12 (`devm_thermal_of_zone_register`, 32 слота
  `gimgsensor_sensor_list`), сенсоры — из emerald510 (`gc16b3_aac/ofilm`, `ov02b10_aac/truly`,
  `ov08d10_aac/ofilm`, `ov16a1q_aac/ofilm`, `ov64b40_sunny`, `s5khp3_ofilm/samsung`,
  `s5khpx_sunny` — ровно SensorInit-набор стока) вместе с их `imgsensor_sensor_list.c/.h` и
  `kd_imgsensor.h` (ID сенсоров платформы N6; `MAX_NUM_OF_SUPPORT_SENSOR` и enum feature ID —
  из tanzanite `kd_imgsensor_define.h`). **`imgsensor_pwr_seq.c` — из emerald510 (не tanzanite):** в tanzanite
  power-последовательности для сенсоров emerald под другими макросами, `sensor_power_sequence`
  выходил 0x100 байт и сенсоры не поднимались (все `get_imgsensor_id` — i2c ACK error, камера 0
  устройств). С `imgsensor_pwr_seq.c` emerald510 (12 Sequence) `sensor_power_sequence` = 0xd00 =
  сток, `imgsensor_custom_config` 0x548 и `imgsensor_mt8781_config` 0x138 — как в стоке.
  Флаги: `-DCONFIG_CUSTOM_SMARTLDO=1` (`imgsensor_hw_smartldo_open`, `vcama1_gpio`/`vcamd1` в
  стоке) и `-DCONFIG_BUILD_TARGET_TANZANITE=1`, `-UCONFIG_MTK_CCU -UCONFIG_MTK_CCU_RPROC`
  (сток не импортирует `ccu_set_sensor_info`/`ccu_set_current_fps`), `-Wno-strict-prototypes
  -Wno-old-style-definition` (сенсоры 5.10). 34 локальные функции сенсоров в kCFI built-only,
  все 228 общих и 12 `SensorInit` совпадают (real-diff 0).
- **`device-apc-common`:** сток — новый `devapc-mtk-multi-ao.c` (экспорты `mtk_devapc_probe`,
  `devapc_resume_noirq` и др.), не legacy `devapc-mtk-common.c`; `devapc-mt6789.c` идёт в
  `device-apc-mt6789.ko`. Оба с `-DDBG_ENABLE=1`.
- **`cmdq-sec-drv`:** 4 объекта по BUILD.bazel; `-DCMDQ_SECURE_MTEE_SUPPORT -DCMDQ_SECURE_SUPPORT
  -DCMDQ_SECURE_CPR_SUPPORT -DCMDQ_DCACHE_INVAL`. **`cmdq-platform-mt6789`:** `-DCMDQ_SKIP_BY_CMDQ_BUILT`.
  **`cmdq_helper_inf`:** `-DMET_USER_EVENT_SUPPORT -DCMDQ_AEE_READY -DCMDQ_MDP_COLOR
  -DMML_STASH_SUPPORT`. **`camera_rsc_isp6s`:** `engine_request.o` + `isp_6s/camera_rsc.o`.
- **`drm_dma_helper`:** из XOS `drivers/gpu/drm/Makefile`: `drm_gem_dma_helper.o` +
  `drm_fb_dma_helper.o` (`CONFIG_DRM_KMS_HELPER=y`, `CONFIG_DRM_FBDEV_EMULATION` в стоке не задан —
  `drm_fbdev_dma.o` не входит). Заголовки `<drm/*>` — из GKI `include/drm`.

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b12/build.sh
```

`src/` — 500 файлов (`MTK_kernel_device_modules`, `Xiaomi_Kernel_OpenSource` и
`emerald510/kernel/.../imgsensor`), `mk/` — 12 Makefile, `common.mk`/`mgk_defs.mk` (копия
B11 + include-пути B12), `build.sh`. Сборка в юните `emerald-kernel-mod` (~25 с, пик 331 МБ),
выходы — `/mnt/ssd/kernel-src/b12-build/stripped/*.ko`.

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b12-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

12/12 OK (стоковый `vendor_dlkm` или `vendor_ramdisk` — по разделу модуля).

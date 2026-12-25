# b10 — волна B10: 12 модулей connectivity/IOMMU/interconnect из исходников (25.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules`, `MTK_kernel_modules`). Четыре модуля идут в `vendor_dlkm/`
(`bt_drv_connac1x`, `connadp`, `connfem`, `iommu_test`), восемь — в `vendor_ramdisk/`
(`iommu_secure`, `mmqos-common`, `mmqos-mt6789`, `mmqos_wrapper`, `mtk-emi`, `mtk-icc-core`,
`mtk_iommu`, `mtk_iommu_util`). Стоковые `.ko` для сверки — `stock-vramdisk` и
`stock-dlkm/lib/modules`.

## Состав

| Модуль | Раздел | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI (op) / эксп. / depends) |
|---|---|---|---|---|
| `bt_drv_connac1x` | vendor_dlkm | `connectivity/bt/mt66xx/wmt/{stp_chrdev_bt,btmtk_dbg,btmtk_dbg_tp_evt_if,fw_log_bt}.c` | 89592 / `a5feff69ebbb60211831c705c8eb686e1fcfb9e5b5a0ee42ab7c1bfbc9cbe770` | OK: 91/91, 46/46 (1), 0/0, `wmt_drv` |
| `connadp` | vendor_dlkm | `connectivity/common/{connectivity_build_in_adapter,wmt_build_in_adapter}.c` + `connectivity/power_throttling/{adapter,core}.c` | 94728 / `79f2fd2f95339a95ebfdbdb6c12190108bc48de868cf63133216f564a36de5a7` | OK: 57/57, 76/76 (0, +1 локальная), 45/45, `mtk_low_battery_throttling` |
| `connfem` | vendor_dlkm | `connectivity/connfem/*.c` (10 файлов) + `include/*.h` | 188760 / `fe7fbc2c1fe3035968616ac231f2581c404a4006ccae21a36e897e2eb2547860` | OK: 63/63, 94/94 (7, +12 локальных), 8/8, — |
| `iommu_secure` | vendor_ramdisk | `drivers/misc/mediatek/iommu/iommu-secure.c` | 44520 / `9ba62c00492b9119da4ba63ea6683a1ca1ad700b30bb80ba33d561b1055e2ca0` | OK: 6/6, 9/9 (0), 7/7, — |
| `iommu_test` | vendor_dlkm | `drivers/misc/mediatek/iommu/iommu_test.c` | 10864 / `8e453814f05d6d89da0b54a65f379ac67f4515378cb53aeb54713f38b10fb2c6` | OK: 1/1, 2/2 (0), 0/0, — |
| `mmqos-common` | vendor_ramdisk | `drivers/interconnect/mediatek/{mmqos-mtk,mmqos-hrt,mmqos-test}.c` | 300968 / `4493ddeb72925db17a1e6316b092fa0f92c2b5fbd16a530b40b08bec45bf160b` | OK: 131/131, 221/221 (2, +3 локальных), 33/33, `mtk-smi,mrdump,mtk-icc-core,mtk_dramc,emi,mtk-mmdvfs,mtk-mm-monitor-controller,mtk-mmdvfs-debug` |
| `mmqos-mt6789` | vendor_ramdisk | `drivers/interconnect/mediatek/mmqos-mt6789.c` | 24512 / `f486a0c23c8a9d302a6791392b546d05e4d9b24323090fc4b2ae7dd147ee0e6b` | OK: 5/5, 2/2 (0), 0/0, `mmqos-common` |
| `mmqos_wrapper` | vendor_ramdisk | `drivers/misc/mediatek/mmqos/mmqos_wrapper.c` | 34624 / `fa5648fd7aa8a0b31485a37d0e81323c8bd1e234d90d65ef99508101d11d00a8` | OK: 17/17, 15/15 (0), 12/12, `mtk-icc-core,mmqos-common` |
| `mtk-emi` | vendor_ramdisk | `drivers/interconnect/mediatek/mtk-emi.c` | 32600 / `0bb675871c3c25f53605208ecae772a2e4a047b741f443370af902b4ee6c6dde` | OK: 21/21, 7/7 (0), 0/0, `mtk-dvfsrc` |
| `mtk-icc-core` | vendor_ramdisk | `drivers/misc/mediatek/mtk-interconnect/core.c` | 56768 / `25669418546de55af29cb5603d7a577586bb12f8bc03a3702adea4ee39efe504` | OK: 51/51, 39/39 (0, +1 локальная), 16/16, — |
| `mtk_iommu` | vendor_ramdisk | `drivers/iommu/mtk_iommu.c` (`MTK_kernel_device_modules`, sha `68ee8eff…`) | 133312 / `510cfe921a50a4e4b7bbcb2e46d5f93875d0bfbea3f1a641d93cda2caf6e2123` | OK: 103/103, 54/56 (5, +10 локальных, 2 стоковых условных), 3/3, `iommu_secure,mtk_iommu_util,mtk-smi-dbg,iommu_debug` |
| `mtk_iommu_util` | vendor_ramdisk | `drivers/misc/mediatek/iommu/mtk-iommu-util.c` | 13296 / `2c42b73b0423eb36d1570296227f11c120811a54da658f19a40ffa2b1bfb64f7` | OK: 1/1, 5/5 (0), 4/4, — |

Все 12/12 **OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0 (в скобках — отличия только
по опкодам; через запятую — локальные функции, которых в стоке нет), экспортные CRC равны стоку
(`patch_exports_to_stock.py`: `mmqos-common` 9, `mtk-icc-core` 14, `connadp` 4; остальные 0),
`depends` совпадает со стоком.

У `mtk_iommu` в стоке 2 функции (`mtk_dump_reg_for_hang_issue`, `mtk_iommu_isr_record`), которых нет
в сборке; экспорты при этом 3/3, ошибок импорта нет — условные debug-пути tanzanite.

## Отличия конфигурации и грабли

- **`connadp`:** `connectivity_build_in_adapter.c` включает `<kernel/sched/sched.h>` (не
  `<linux/sched.h>`) — в `mk/connadp.mk` добавлен `-I$(srctree)` (как в стоковом Makefile
  connectivity). Без него сборка падает на 13-й строке.
- **`mmqos-common` / `mmqos-mt6789`:** `-UCONFIG_MTK_MMQOS_VCP
  -DCONFIG_INTERCONNECT_MTK_MMQOS_COMMON=1` (сток без VCP: стабы в `mmqos-vcp.h`/`mmqos-mmup.h`;
  `mmqos.h` требует `..._MMQOS_COMMON`, иначе redefinition). VCP-файлы (`mmqos-vcp.c`/`mmqos-mmup.c`)
  в стоке не импортируются/не экспортируются — не собираются.
- **`mmqos_wrapper`:** `-DCONFIG_INTERCONNECT_MTK_MMQOS_COMMON=1`.
- **`connfem`:** `-DCONNFEM_TEST_ENABLED=0 -DCONNFEM_DBG=1 -I$(src)/include` (как в стоке).
- **`bt_drv_connac1x`:** `-DFW_LOG_DEFAULT_ON=0 -DBUILD_QA_DBG=0 -DWMT_IDC_SUPPORT=1
  -DMTK_WCN_WMT_STP_EXP_SYMBOL_ABSTRACT -DCREATE_NODE_DYNAMIC=1 -DENABLE_LOW_POWER_DEBUG=0`,
  include-пути `$(MKM)/connectivity/...` — в `common.mk`.
- **`iommu_secure` / `iommu_test` / `mtk_iommu_util` / `mtk_iommu`:** `-UCONFIG_DEVICE_MODULES_ARM_SMMU_V3`
  (сток собран без ARM SMMU v3; иначе `mtk_iommu.h` тянет smmu-путь). `iommu_secure` и
  `mtk_iommu_util` используют симлинк `drivers/iommu -> $DMP/drivers/iommu` (создаёт `build.sh`).
- **`mtk-icc-core`:** исходник `core.c` лежит в `mtk/interconnect/` и подключает `trace.h`
  относительно `.c`. В `trace.h` `TRACE_INCLUDE_PATH .`; общий `-I$(srctree)/drivers/usb/gadget/udc`
  из `common.mk` при перестановке путей подхватывает USB-gadget `trace.h` — поэтому `-I$(src)` нужен
  **до** `include $(B10)/common.mk` (в текущем однофайловом `mk/mtk_icc_core.mk` обходится без него).
- **Отличия от стока (не влияют на ABI):** в `connadp` локальная `conn_pwr_set_drv_status`
  (kCFI +1), в `connfem` 12 локальных функций (`cfm_*`, kCFI +12), в `mmqos-common` 3 локальные
  (`notify_bw_throttle`, `set_camera_max_bw`, `set_md_hrt_by_scen`), в `mtk-icc-core`
  `get_mm_bw_data_for_mbrain`, в `mtk_iommu` 10 локальных debug-функций и 2 стоковые условные
  отсутствуют. Все общие функции и импорты/экспорты совпадают (real-diff 0).

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b10/build.sh
```

`src/` — 60 файлов из `MTK_kernel_device_modules` и `MTK_kernel_modules` (tanzanite-снимок),
`mk/` — 12 Makefile, `common.mk`/`mgk_defs.mk` (копия B09 + include-пути B10). Сборка в юните
`emerald-kernel-mod` (~14 с), выходы — `/mnt/ssd/kernel-src/b10-build/stripped/*.ko`.

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b10-build/stripped/<модуль>.ko --stock <стоковый .ko>
```

12/12 OK.

# b11 — волна B11: 12 модулей camera/connectivity/wlan из исходников (25.12)

Замена стоковых модулей 305 сборкой из исходников tanzanite 6.12
(`MTK_kernel_device_modules`, `MTK_kernel_modules`) и `Xiaomi_Kernel_OpenSource`
(`net/mac80211`, совпадает с `common/net/mac80211` GKI 6.12.30). Все 12 модулей идут
в `vendor_dlkm/`; стоковые `.ko` для сверки — `stock-dlkm/lib/modules`.

## Состав

| Модуль | Источник | Размер / sha256 (stripped) | verify_mod (имп. / kCFI (op) / эксп. / depends) |
|---|---|---|---|
| `cam_qos` | `drivers/misc/mediatek/cameraisp/src/isp_6s/cam_qos.c` | 49904 / `01d1abf6a6ceced7ff14486532847f15583fb177b990ecb7d52da619dbce08bd` | OK: 23/23, 11/11 (0), 3/3, `mtk-icc-core` |
| `camera_dip_isp6s` | `.../cameraisp/dip/isp_6s/camera_dip.c` | 371632 / `a74024418ba6f0abd9af3e2c27ee2cac3406bd88ad550a6de5221010969b3ad1` | OK: 98/98, 40/47 (5, +7 локальных), 0/0, `cmdq_helper_inf,mtk-cmdq-drv-ext` |
| `camera_fdvt_isp51` | `.../cameraisp/fdvt/5.1/camera_fdvt.c` | 116816 / `a7c994811967b144b4d5e8d80e87179ac6482b832ab9a144bfd8db941523292e` | OK: 108/108, 37/37 (0), 0/0, `system_heap,mtk-cmdq-drv-ext,mtk-icc-core,cmdq-sec-drv,mtk_sec_heap` |
| `camera_isp` | `.../cameraisp/src/isp_6s/camera_isp.c` | 279920 / `cb2edcf191af04bfe7931f4fe9c3327df61896354d175f5c70f7f5f060aebb47` | OK: 91/91, 64/64 (0), 1/1, `cam_qos,mtk-smi-dbg,archcounter_timesync` |
| `fmradio_drv_mt6631_6635` | `connectivity/fmradio` (17 файлов, BUILD.bazel) | 529168 / `1eb5e183c2aa58ed7a4f6280f50ed1523663c1d8b4c4f05aafbb6c36897d0d03` | OK: 97/97, 403/403 (1), 1/1, `wmt_drv` |
| `gps_drv_stp` | `connectivity/gps/gps_stp` (5 файлов + `lna_ctrl`) | 120720 / `90f29c5696a2124eaa0a658a318aef7a0a925839f548b730787b19f3c86ba934` | OK: 76/76, 74/78 (4, +4 локальных), 2/2, `wmt_drv` |
| `gps_pwr` | `connectivity/gps/gps_pwr/gpspwr.c` | 22760 / `ae110986ec78cb92202d8ab5e7d9db8659978224d4f48572d3b5b0fe4f283b8b` | OK: 22/22, 12/13 (0, +1 локальная), 0/0, `connadp` |
| `mac80211` | `Xiaomi_Kernel_OpenSource/net/mac80211` (43 файла, `intree=Y` в стоке) | 1660152 / `17e2cae4a6aff219f63f0e56d9aa03f58b9496ef2df12f6e8a6c3549acbcfae7` | OK: 319/319, 1635/1630 (16), 143/143, `cfg80211,libarc4` |
| `mddp` | `drivers/misc/mediatek/mddp` (`filter/mddp_filter_v4/v6.c` подключаются `#include`-ом) | 198776 / `1d56e2f9c08712132bd95c8790c6a4f3020c3ece7be36700c1bc8df09b4b91a9` | OK: 98/98, 140/140 (1), 3/3, `ccci_md_all` |
| `wlan_drv_gen4m_6789` | `connectivity/wlan/core/gen4m` (126 `.c`, 360 `-D` из `module_variable.bzl`) | 6148960 / `726b2a7b94ff88816b894a9e4c2cc41b9d38b6b48ba1cf5fe37285a4de6d1712` | OK: 373/373, 4947/4952 (3), 0/0, `aee_aed,wmt_chrdev_wifi,cfg80211,mddp,ccci_md_all,wmt_drv,connadp,mtk_disp_notify,pmic_lbat_service,mtk-dvfsrc,emi-mpu` |
| `wmt_chrdev_wifi` | `connectivity/wlan/adaptor/{wmt_cdev_wifi,wifi_pwr_on}.c` (connac1x) | 66696 / `1a31e9d80e71f840d697714d5f8b70c1079b05bfc17776a173099bf513aadb59` | OK: 43/43, 25/25 (0), 15/15, `wmt_drv` |
| `wmt_drv` | `connectivity/common` (56 файлов: common + mt6789 + mt6855) | 1976400 / `49698996ace61f8b86d89c12136ea6a198c998822bd828653198294bd09c94b3` | OK: 247/247, 1385/1393 (4), 111/111, `connadp,aee_aed,btif_drv,mtk_disp_notify,ccci_md_all` |

Все 12/12 **OK**: импорты 100 % (все CRC равны стоку), kCFI real-diff 0 (в скобках — отличия
только по опкодам; через запятую — локальные функции, которых в стоке нет), экспортные CRC равны
стоку (`patch_exports_to_stock.py`: `mac80211` 131, `wmt_chrdev_wifi` 2, `wmt_drv` 2; остальные 0),
`depends` совпадает со стоком.

## Отличия конфигурации и грабли

- **Порядок include-путей (важно):** общий `common.mk` кладёт `-I$(DMP)/sound/soc/codecs/tfa98xx/inc`,
  а там лежит чужой `config.h` — он перехватывал `#include "config.h"` у `gen4m` и ломал сборку
  (`MLD_LINK_MAX`, `MAX_BSSID_NUM` не определены). Поэтому в `mk/wlan_drv_gen4m_6789.mk` и
  `mk/fmradio_drv_mt6631_6635.mk` локальные `-I$(src)/...` добавлены **до** `include $(B11)/common.mk`.
- **`wlan_drv_gen4m_6789`:** ориентир — DDK (`BUILD.bazel` → `module_definition.bzl`/`module_variable.bzl`),
  а не `Kbuild.6789` (там `CONFIG_MTK_WIFI_MDDP_SUPPORT := n`, в стоке `CFG_MTK_MDDP_SUPPORT=1`).
  `srcs` = 118 `common_srcs` + 8 `srcs_6789`; `local_defines_6789` (360 уникальных `-D`, `srcs/` и
  список объектов в `mk/` сгенерированы из `.bzl`); каталог `include/chips/coda` (60 МБ регистров
  PCIe-чипов) не копировался — для 6789/axi не нужен. Доп. флаги против исходной DDK-сборки стока:
  `-DCONFIG_BUILD_TARGET_OBSIDIAN=1` (`include/mgmt/rlm_txpwr_init.h` под его охраной, иначе
  `g_rRlmPowerLimitDefault/Configuration` не определены), `-DCONFIG_MTK_EMI_LEGACY=1`
  (`mtk_emimpu_*` в `os/linux/plat/mt6789/plat_priv.c`, зависит `emi-mpu`) и
  `-UBUILD_QA_DBG -DBUILD_QA_DBG=0` — сток собран как user: с `BUILD_QA_DBG=1` появлялись лишние
  `__trace_bprintk`/`panic` (`tracing_mark_write` и `ASSERT`→`kalBreakPoint()`).
- **`wmt_drv`:** кроме `mt6789.c/_dbg/_pos_gen` нужен и `mt6855.c/_dbg/_pos_gen` — в
  `mgk_defs.mk`/defconfig включены оба `CONFIG_MTK_COMBO_CHIP_CONSYS_6789` и `..._6855`, и сток
  импортирует regulator/regmap API из `mt6855.c` (`devm_regulator_get*`, `regulator_set_mode`,
  `dev_get_regmap`); без них verify RISK (missing 6). `-include $(src)/wmt_def.h` (в нём
  `WMT_IDC_SUPPORT=0`), флаги `CONSYS_PMIC_CTRL_6635=0 ... WMT_UART_RX_MODE_WORK=0` из BUILD.bazel.
- **`mac80211`:** `XOS/net/mac80211` байт-в-байт совпадает с `common/net/mac80211` (GKI 6.12.30);
  `XOS/include/net/{mac80211,cfg80211}.h` также совпадают с GKI. Собираются 43 объекта, как в стоке:
  `pm.o`, `rc80211_minstrel_ht.o`, `wbrf.o`, без `led.o`/`debugfs*`/`mesh*`/KUNIT. Свой `mk` без
  `common.mk`: `-DDEBUG`, `-DCONFIG_MAC80211_RC_MINSTREL=1`,
  `-DCONFIG_MAC80211_RC_DEFAULT='"minstrel_ht"'` (одинарные кавычки в Makefile — иначе `clang` видит
  `\"minstrel_ht\"`), `CFLAGS_trace.o := -I$(src)`. `CONFIG_MAC80211`/`CFG80211` в `out/.config` не
  заданы — `obj-m := mac80211.o` задан в mk напрямую.
- **`mddp`:** стоковый `mddp.ko` — это `DMP/drivers/misc/mediatek/mddp` (`ctrl/*`, `filter/*`,
  `usage/*`, `include/*`), а не `MKM/.../wlan/core/gen4m/mgmt/mddp.c` (тот файл входит в
  `wlan_drv_gen4m_6789`). `filter/mddp_filter_v4.c`/`v6.c` не компилируются отдельно — их включает
  `filter/mddp_filter.c`.
- **Камеры:** `camera_dip.c` подключает `<cmdq-util.h>` — `cmdq/mailbox` есть в его Makefile, но
  отсутствует в `copts` BUILD.bazel; путь добавлен в `common.mk`. `camera_fdvt_isp51` собран без
  `-DCMDQ_MTEE` (`CONFIG_MTK_CAM_SECURE_FD_SUPPORT` в стоке не задан).
- **`fmradio_drv_mt6631_6635`:** 17 объектов из BUILD.bazel (`local_defines`: `MTK_WCN_WMT_STP_EXP_SYMBOL_ABSTRACT`,
  `WMT_IDC_SUPPORT=1`, `CFG_FM_CONNAC2=0`), include-пути `inc`, `chips/mt6631/inc`, `chips/mt6635/inc`,
  `plat/inc`. **`gps_drv_stp`:** 5 объектов + `lna_ctrl/src/gps_lna_drv.o` (`MTK_GENERIC_HAL`,
  `CONFIG_GPSL5_SUPPORT`, `CONFIG_MTK_GPS_EMI`, `SOC_CO_CLOCK_FLAG=1`, `WMT_CREATE_NODE_DYNAMIC=1`,
  `REMOVE_MK_NODE=0`), `gps_mt3337.c` в модуль не входит. **`gps_pwr`/`wmt_chrdev_wifi`:** флаги
  из BUILD.bazel (`wmt_chrdev_wifi`: `CFG_ANDORID_CONNINFRA_SUPPORT=0`,
  `CFG_SUPPORT_CONNAC1X=1`, `CFG_MTK_CONNSYS_DEDICATED_LOG_PATH`, `WMT_IDC_SUPPORT=0`,
  `CREATE_NODE_DYNAMIC=1`; оба `.c` — `wmt_cdev_wifi.c` и `wifi_pwr_on.c`).

## Сборка

```
systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
  -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
  bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b11/build.sh
```

`src/` — 990 файлов `.c/.h` из `MTK_kernel_device_modules`, `MTK_kernel_modules` и
`Xiaomi_Kernel_OpenSource` (tanzanite-снимок), `mk/` — 12 Makefile, `common.mk`/`mgk_defs.mk`
(копия B10 + include-пути B11), `build.sh`. Сборка в юните `emerald-kernel-mod` (~55 с, пик 640 МБ),
выходы — `/mnt/ssd/kernel-src/b11-build/stripped/*.ko`.

## Проверка

```
python3 ~/projects/emerald-build/tools/kernel-mod/verify_mod.py \
  /mnt/ssd/kernel-src/b11-build/stripped/<модуль>.ko --stock /mnt/ssd/kernel-src/stock-dlkm/lib/modules/<модуль>.ko
```

12/12 OK.

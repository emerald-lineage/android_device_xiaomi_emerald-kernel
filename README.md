# emerald-kernel (clean-1)

Prebuilt kernel for Xiaomi emerald, taken unmodified from stock HyperOS 3 Global `OS3.0.305.0.WNFMIXM`.

| File | Source |
|---|---|
| `Image.lz4` | stock `boot.img` kernel; byte-identical to Google GKI `6.12.30-android16-5-g6e872b4863d6`, ci.android.com build 13847919 `kernel_aarch64/Image.lz4` (md5 bf551ed6a18163c862bb278c57d98735) |
| `kernel-uapi-headers.tar.gz` | ci.android.com build 13847919 `kernel_aarch64/kernel-uapi-headers.tar.gz` |
| `dtb/mt6789.dtb` | stock `vendor_boot.img` dtb |
| `dtbo.img` | stock `dtbo.img` |
| `vendor_ramdisk/` | stock `vendor_boot.img` vendor_ramdisk00 `lib/modules` (*.ko, modules.load, modules.load.recovery). Из исходников собраны (`modules/display_stack/`, `modules/panel_n6/`): `mediatek_drm_v1`, `mtk_panel_ext`, `mtk_disp_notify`, `leds-mtk-disp`, `leds-mtk-pwm`, `pwm-mtk-disp`, `clk-mt6789-disp_dsc`, `dbgtop-drm`, `drm_display_helper` и 8 панелей (`panel-n6-41/42`, `panel-alpha-jdi-nt36672e-cphy-vdo`/`vdo-120hz-hfp`, `panel-nt37801-cmd-fhd-10bit`, `panel-samsung-s68fc01-vdo-aod`, `panel-tianma-r66451-cmd-120hz`, `panel-truly-td4330-cmd`) — P2, ABI tanzanite (B130); все 27 charging-модулей волны C (`modules/charging_hq/`: 8 `hq_*`/`xm_adapter_class`, `main_chg`, 18 B01/B02 — прошиты/проверены 25.12); `clk-mt6789-audiosys` из `modules/b02_rest/` (B02); `mtk-afe-external` из `modules/audio_b03/` (B03); `industrialio-triggered-buffer`, `kfifo_buf`, `mt635x-auxadc`, `switch_class` (recovery-копия) из `modules/b04/` (B04); `extdev_io_class`, `leds-mtk`, `mt6358-regulator`, `mt6375-adc`, `mt6375-auxadc`, `mt6577_auxadc`, `mtk-dvfsrc-regulator`, `mtk-pmic-keys`, `regulator-vibrator` из `modules/b05/` (B05); `clk-bringup`, `clk-chk-mt6789`, `clk-common`, `clk-dbg-mt6789`, `clk-fmeter-mt6789`, `clk-mt6789`, `clk-mt6789-bus`, `mtk-pmic-wrap`, `pmic_lbat_service`, `pmic_lvsys_notify`, `rt5133-regulator` из `modules/b06/` (B06); `clk-mt6789-cam`, `clk-mt6789-i2c`, `clk-mt6789-img`, `clk-mt6789-impen`, `clk-mt6789-mfgcfg`, `clk-mt6789-mmsys`, `clk-mt6789-vcodec`, `pd-chk-mt6789`, `cqhci`, `mtk-mmc`, `mtk-mmc-dbg` из `modules/b07/` (B07); `musb_hdrc`, `musb_main`, `phy-mtk-ufs`, `ufs-mediatek-dbg`, `ufs-mediatek-mod` из `modules/b08/` (B08); `iommu_debug`, `pd_dbg_info`, `phy-generic`, `rt_pd_manager`, `rt-regmap`, `tcpc_ba41a`, `tcpc_class`, `tcpci_late_sync`, `tcpc_nu6601`, `tcpc_sc660x`, `usb_meta` из `modules/b09/` (B09); `iommu_secure`, `mmqos-common`, `mmqos-mt6789`, `mmqos_wrapper`, `mtk-emi`, `mtk-icc-core`, `mtk_iommu`, `mtk_iommu_util` из `modules/b10/` (B10); `cmdq_helper_inf`, `cmdq-platform-mt6789`, `device-apc-common`, `device-apc-mt6789`, `drm_dma_helper`, `mtk-mml`, `mtk_sync` из `modules/b12/` (B12); `mt6789_dcm`, `mtk-cmdq-drv-ext`, `mtk_dcm`, `mtk-dvfsrc`, `mtk-mbox`, `mtk-mmdvfs`, `mtk-scpsys`, `mtk-scpsys-bringup`, `mtk-scpsys-mt6789`, `mtk-socinfo` из `modules/b01/` (B01) |
| `vendor_ramdisk/gt9916.ko` | stock `vendor_dlkm.img` `lib/modules`, unmodified; appended to modules.load.recovery only (touchscreen in recovery: Focaltech ft3683g, Goodix gt9916 and their two vendor_dlkm dependencies) |
| `vendor_ramdisk/{clk-mt6789-audiosys,xiaomi}.ko` | из tanzanite 6.12, `modules/b02_rest/` (B02); `xiaomi.ko` — recovery-копия `vendor_dlkm/xiaomi.ko` (ABI 305, `Touch_Mode_NUM=42`) |
| `vendor_ramdisk/ft3683g.ko` | FT3683G из emerald510 (B133), та же сборка, что в `vendor_dlkm/` (recovery-копия) |

vendor_dlkm, system_dlkm and odm_dlkm images are not here: the device tree ships the stock partition images
(`BOARD_PREBUILT_*IMAGE`; vendor_dlkm with 64 modules replaced, see below), so their modules come with them.
Note that zram/zsmalloc exist in both vendor_ramdisk and system_dlkm with different contents (as on stock).

`vendor_dlkm/{soc_temp_lvts,backlight_cooling,mtk_disp_sec,thermal_interface,ft3683g,audio_ipi,mt6358-accdet,ts_scp_common,tui-common,xiaomi,mt6789-mt6366,mtk-btcvsd,mtk-scp-audiocommon,mtk-scp-ultra,mtk-scp-vow,mtk-sp-spk-amp,richtek_spm_cls,snd-soc-audiodsp-common,snd-soc-aw87xxx,snd-soc-mt6366,snd-soc-mt6789-afe,board_temp,ccci_auxadc,md_cooling_all,mi_thermal_message,snd-soc-mtk-common,snd-soc-mtk-scp-ultra,snd-soc-rt5512,snd-soc-tfa98xx,switch_class,pmic_temp,thermal-generic-adc,thermal_trace,clk-disable-unused,fhctl,c2k_usb,c2k_usb_f_via_atc,c2k_usb_f_via_ets,c2k_usb_f_via_modem,mtk_u_ether,mtk_usb_f_rndis,musb_boost,iommu_gz,bt_drv_connac1x,connadp,connfem,iommu_test,cam_qos,camera_dip_isp6s,camera_fdvt_isp51,camera_isp,fmradio_drv_mt6631_6635,gps_drv_stp,gps_pwr,mac80211,mddp,wlan_drv_gen4m_6789,wmt_chrdev_wifi,wmt_drv,camera_mem,camera_rsc_isp6s,cmdq-sec-drv,devmpu,imgsensor_isp6s}.ko`
are modules as built (clang r547379, then `llvm-strip --strip-debug` like the stock modules); device/xiaomi/emerald
patch-images.py puts them into vendor_dlkm.img in place of the stock ones. Sources:
`modules/soc_temp_lvts/` (LVTS: resume fix), `modules/display_stack/` (display stack P2: backlight_cooling,
mtk_disp_sec, B130), `modules/thermal_interface/` (B131), `modules/touch/FT3683G/` (B133: FOD, double tap,
multitouch — tested), `modules/b02_rest/` (B02: `audio_ipi`, `mt6358-accdet`, `ts_scp_common`, `tui-common`,
`xiaomi`), `modules/audio_b03/` (B03 audio wave: `mt6789-mt6366`, `mtk-btcvsd`, `mtk-scp-audiocommon`,
`mtk-scp-ultra`, `mtk-scp-vow`, `mtk-sp-spk-amp`, `richtek_spm_cls`, `snd-soc-audiodsp-common`,
`snd-soc-aw87xxx`, `snd-soc-mt6366`, `snd-soc-mt6789-afe` in vendor_dlkm; `mtk-afe-external` in vendor_ramdisk),
`modules/b04/` (B04 thermal-sensors/audio wave: `board_temp`, `ccci_auxadc`, `md_cooling_all`,
`mi_thermal_message`, `snd-soc-mtk-common`, `snd-soc-mtk-scp-ultra`, `snd-soc-rt5512`, `snd-soc-tfa98xx`,
`switch_class` in vendor_dlkm; `switch_class`, `kfifo_buf`, `industrialio-triggered-buffer`, `mt635x-auxadc`
in vendor_ramdisk), `modules/b05/` (B05 PMIC/regulators/thermal-sensors wave: `pmic_temp`,
`thermal-generic-adc`, `thermal_trace` in vendor_dlkm; `extdev_io_class`, `leds-mtk`, `mt6358-regulator`,
`mt6375-adc`, `mt6375-auxadc`, `mt6577_auxadc`, `mtk-dvfsrc-regulator`, `mtk-pmic-keys`, `regulator-vibrator`
in vendor_ramdisk), `modules/b06/` (B06 clock/pwrap/pmic wave: `clk-disable-unused` in vendor_dlkm;
`clk-bringup`, `clk-chk-mt6789`, `clk-common`, `clk-dbg-mt6789`, `clk-fmeter-mt6789`, `clk-mt6789`,
`clk-mt6789-bus`, `mtk-pmic-wrap`, `pmic_lbat_service`, `pmic_lvsys_notify`, `rt5133-regulator` in vendor_ramdisk),
`modules/b07/` (B07 clock/mmc wave: `fhctl` in vendor_dlkm; `clk-mt6789-cam`, `clk-mt6789-i2c`,
`clk-mt6789-img`, `clk-mt6789-impen`, `clk-mt6789-mfgcfg`, `clk-mt6789-mmsys`, `clk-mt6789-vcodec`,
`pd-chk-mt6789`, `cqhci`, `mtk-mmc`, `mtk-mmc-dbg` in vendor_ramdisk), `modules/b08/` (B08 USB/UFS wave: `c2k_usb`, `c2k_usb_f_via_atc`, `c2k_usb_f_via_ets`, `c2k_usb_f_via_modem`, `mtk_u_ether`, `mtk_usb_f_rndis`, `musb_boost` in vendor_dlkm; `musb_hdrc`, `musb_main`, `phy-mtk-ufs`, `ufs-mediatek-dbg`, `ufs-mediatek-mod` in vendor_ramdisk), `modules/b09/` (B09 IOMMU/TCPC/USB wave: `iommu_gz` in vendor_dlkm; `iommu_debug`, `pd_dbg_info`, `phy-generic`, `rt_pd_manager`, `rt-regmap`, `tcpc_ba41a`, `tcpc_class`, `tcpci_late_sync`, `tcpc_nu6601`, `tcpc_sc660x`, `usb_meta` in vendor_ramdisk), `modules/b10/` (B10 connectivity/IOMMU/interconnect wave: `bt_drv_connac1x`, `connadp`, `connfem`, `iommu_test` in vendor_dlkm; `iommu_secure`, `mmqos-common`, `mmqos-mt6789`, `mmqos_wrapper`, `mtk-emi`, `mtk-icc-core`, `mtk_iommu`, `mtk_iommu_util` in vendor_ramdisk), `modules/b11/` (B11 camera/connectivity/wlan wave: `cam_qos`, `camera_dip_isp6s`, `camera_fdvt_isp51`, `camera_isp`, `fmradio_drv_mt6631_6635`, `gps_drv_stp`, `gps_pwr`, `mac80211`, `mddp`, `wlan_drv_gen4m_6789`, `wmt_chrdev_wifi`, `wmt_drv` in vendor_dlkm), `modules/b12/` (B12 camera/platform-mtk/display wave: `camera_mem`, `camera_rsc_isp6s`, `cmdq-sec-drv`, `devmpu`, `imgsensor_isp6s` in vendor_dlkm; `cmdq_helper_inf`, `cmdq-platform-mt6789`, `device-apc-common`, `device-apc-mt6789`, `drm_dma_helper`, `mtk-mml`, `mtk_sync` in vendor_ramdisk), `modules/b01/` (B01 platform-mtk wave: `mtk-dvfsrc-start`, `mtk-mbox`, `mtk-pm-domain-disable-unused` in vendor_dlkm; the other 10, including `mtk-mbox`, in vendor_ramdisk, packed by the build).

## modules/

| Каталог | Содержимое |
|---|---|
| `display_stack/` | P2 display-стек 6.12 из tanzanite-w-oss: 11 модулей (9 vendor_boot + backlight_cooling + mtk_disp_sec) + 6 панелей + сборка/ABI/проверки (B130) |
| `panel_n6/` | исходники `panel-n6-41/42` (emerald510, B109/B115 в исходнике); для P2 собираются против ABI tanzanite без compat-заголовков |
| `soc_temp_lvts/` | LVTS из tanzanite: suspend/resume fix (B6), `vendor_dlkm/soc_temp_lvts.ko` |
| `gpu_stack/` | 18 GPU/met-модулей из tanzanite (G1, B112) |
| `sched_stack/` | 4 модуля планировщика без metis/mi_schedule (B128) |
| `g2_stack/` | powerhal_cpu_ctrl, mtk_perf_ioctl, mtk_peak_power_budget + ранний G2-стек (B117–B128) |
| `charging_hq/` | волна C: все 27 charging-модулей из исходников (8 class/common, `main_chg`, 12 B01, 6 B02; `build.sh` + `tools/make_vb.py`), прошиты/проверены 25.12; сток — `vendor_ramdisk/*.ko` |
| `b02_rest/` | B02 (остаток): `audio_ipi`, `clk-mt6789-audiosys`, `mt6358-accdet`, `ts_scp_common`, `tui-common`, `xiaomi` из tanzanite (`build.sh` + README); `xiaomi` — с локальным `xiaomi_touch.h` под ABI 305 (как в `touch/FT3683G/`) |
| `audio_b03/` | волна B03 (audio): 12 модулей из исходников — `mt6789-mt6366`, `mtk-afe-external`, `mtk-btcvsd`, `mtk-scp-audiocommon`, `mtk-scp-ultra`, `mtk-scp-vow`, `mtk-sp-spk-amp`, `richtek_spm_cls`, `snd-soc-audiodsp-common`, `snd-soc-aw87xxx`, `snd-soc-mt6366`, `snd-soc-mt6789-afe`; `src/` + патчи под сток 305, `build.sh`, сверка OK (12/12) |
| `b04/` | волна B04 (thermal-sensors/audio): 12 модулей из исходников tanzanite — `board_temp`, `ccci_auxadc`, `md_cooling_all`, `mi_thermal_message`, `mt635x-auxadc`, `kfifo_buf`, `industrialio-triggered-buffer`, `snd-soc-mtk-common`, `snd-soc-mtk-scp-ultra`, `snd-soc-rt5512`, `snd-soc-tfa98xx`, `switch_class`; `src/` + патч под сток 305, `build.sh`, сверка OK (12/12) |
| `b05/` | волна B05 (PMIC/regulators/thermal-sensors): 12 модулей из исходников tanzanite — `extdev_io_class`, `leds-mtk`, `mt6358-regulator`, `mt6375-adc`, `mt6375-auxadc`, `mt6577_auxadc`, `mtk-dvfsrc-regulator`, `mtk-pmic-keys`, `regulator-vibrator`, `pmic_temp`, `thermal-generic-adc`, `thermal_trace`; `src/`, `build.sh`, сверка OK (12/12) |
| `b06/` | волна B06 (clock/pwrap/pmic): 12 модулей из исходников tanzanite — `clk-bringup`, `clk-chk-mt6789`, `clk-common`, `clk-dbg-mt6789`, `clk-disable-unused`, `clk-fmeter-mt6789`, `clk-mt6789`, `clk-mt6789-bus`, `mtk-pmic-wrap`, `pmic_lbat_service`, `pmic_lvsys_notify`, `rt5133-regulator`; `src/`, `build.sh`, сверка OK (12/12) |
| `b07/` | волна B07 (clock/mmc/usb-часть): 12 модулей из исходников tanzanite — `clk-mt6789-cam`, `clk-mt6789-i2c`, `clk-mt6789-img`, `clk-mt6789-impen`, `clk-mt6789-mfgcfg`, `clk-mt6789-mmsys`, `clk-mt6789-vcodec`, `pd-chk-mt6789`, `cqhci`, `mtk-mmc`, `mtk-mmc-dbg`, `fhctl`; `src/`, `build.sh`, сверка 11 OK + `fhctl` RISK только по depends/локальным функциям |
| `b08/` | волна B08 (USB/UFS): 12 модулей из исходников tanzanite — `c2k_usb`, `c2k_usb_f_via_atc`, `c2k_usb_f_via_ets`, `c2k_usb_f_via_modem`, `mtk_u_ether`, `mtk_usb_f_rndis`, `musb_boost`, `musb_hdrc`, `musb_main`, `phy-mtk-ufs`, `ufs-mediatek-dbg`, `ufs-mediatek-mod`; `src/`, `build.sh`, сверка 11 OK + `ufs-mediatek-mod` RISK (лишний `strncpy`, depends порядком, локальные функции; real-diff 0) |
| `b09/` | волна B09 (IOMMU/TCPC/USB): 12 модулей из исходников tanzanite — `iommu_debug`, `iommu_gz`, `pd_dbg_info`, `phy-generic`, `rt_pd_manager`, `rt-regmap`, `tcpc_ba41a`, `tcpc_class`, `tcpci_late_sync`, `tcpc_nu6601`, `tcpc_sc660x`, `usb_meta`; `src/` (+ бэкпорт `tcpci_pd_reset`/`rt1711_pd_reset` из стока), `build.sh`, сверка 12/12 OK |
| `b10/` | волна B10 (connectivity/IOMMU/interconnect): 12 модулей из исходников tanzanite — `bt_drv_connac1x`, `connadp`, `connfem`, `iommu_test` (vendor_dlkm); `iommu_secure`, `mmqos-common`, `mmqos-mt6789`, `mmqos_wrapper`, `mtk-emi`, `mtk-icc-core`, `mtk_iommu`, `mtk_iommu_util` (vendor_ramdisk); `src/`, `build.sh`, сверка 12/12 OK |
| `b11/` | волна B11 (camera/connectivity/wlan): 12 модулей из исходников tanzanite+XOS — `cam_qos`, `camera_dip_isp6s`, `camera_fdvt_isp51`, `camera_isp`, `fmradio_drv_mt6631_6635`, `gps_drv_stp`, `gps_pwr`, `mac80211`, `mddp`, `wlan_drv_gen4m_6789`, `wmt_chrdev_wifi`, `wmt_drv` (все vendor_dlkm); `src/`, `build.sh`, сверка 12/12 OK |
| `b01/` | волна B01 (platform-mtk): 12 модулей из исходников tanzanite — `mt6789_dcm`, `mtk-cmdq-drv-ext`, `mtk_dcm`, `mtk-dvfsrc`, `mtk-mbox`, `mtk-mmdvfs`, `mtk-scpsys`, `mtk-scpsys-bringup`, `mtk-scpsys-mt6789`, `mtk-socinfo` (vendor_ramdisk), `mtk-dvfsrc-start`, `mtk-mbox`, `mtk-pm-domain-disable-unused` (vendor_dlkm); `src/`, `build.sh`, сверка 11 OK + `mtk-cmdq-drv-ext` RISK только по depends |
| `b12/` | волна B12 (camera/platform-mtk/display): 12 модулей из исходников tanzanite+XOS+emerald510 (сенсоры imgsensor) — `camera_mem`, `camera_rsc_isp6s`, `cmdq-sec-drv`, `devmpu`, `imgsensor_isp6s` (vendor_dlkm); `cmdq_helper_inf`, `cmdq-platform-mt6789`, `device-apc-common`, `device-apc-mt6789`, `drm_dma_helper`, `mtk-mml`, `mtk_sync` (vendor_ramdisk); `src/`, `build.sh`, сверка 12/12 OK |
| `touch/` | FT3683G из emerald510 (B133, прошит/проверен: FOD, дабл-тап, мультитач); GT9916 из tanzanite — WIP, не тестировался |
| `mali_stack/` | скрипты сборки/сверки Mali трио r54p0/r54p1 (B108) |
| `tools/` | ko_exports.py, cmp_mod.py, cmp_cfi.py, make_symvers.py и др. |

Stock vendor_boot bootconfig (for reference): `kernel.rcu_nocbs=all kernel.rcutree.enable_rcu_lazy=1
kernel.rcupdate.rcu_cpu_stall_cputime=1`; vendor cmdline `bootopt=64S3,32N2,64N2 bootconfig`.

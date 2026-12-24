# Compat-заголовки стока 305 для panel-n6 на 6.12

Построены поверх tanzanite MTK_kernel_device_modules (drivers/gpu/drm/mediatek/mediatek_v2).
`overlay/mediatek` в стенде — симлинк-ферма на tanzanite, три файла заменены копиями из
`compat/mediatek_v2/`:

- `mtk_panel_ext.h`: `MAX_TX_CMD_NUM=20` (mtk_ddic_dsi_msg как сток 305), `dynamic_fps_params`
  (4 поля + data_rate_khz + dfps table[20]), `mtk_panel_dsc_ext_pps_cfg` без counts,
  `mtk_panel_params` переносит bl_sync_enable/aod_delay_enable в конец, `mtk_panel_funcs`
  без get_sn_info/set_gray_by_temperature и одного поля, хвост под сток (0x3d8);
- `v1/mtk_dsi.h`: `struct mtk_dsi` с padding на offset-ы стока (`panel` 0x10d0,
  `local_hbm_enabled` 0x15cf, `lhbm_en` 0x15d0, ready_delay_frame 0x15e4/0x15e8,
  `display_type` 0x16a8); поля, которые использует только наш модуль, — в `struct lcm`
  из tanzanite (ядро его не читает);
- `v1/mi_disp/mi_dsi_panel.h`: `struct mi_dsi_panel_cfg` под те же offset-ы.

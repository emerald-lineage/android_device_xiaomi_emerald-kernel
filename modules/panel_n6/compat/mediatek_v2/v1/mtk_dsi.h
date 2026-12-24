
/* SPDX-License-Identifier: GPL-2.0 */
/*
 * Copyright (c) 2021 MediaTek Inc.
 */

#ifndef __MTK_DSI_H__
#define __MTK_DSI_H__

#include <linux/platform_device.h>
#include <linux/phy/phy.h>
#include <linux/clk.h>
#include <drm/drm_mipi_dsi.h>
#include <drm/drm_encoder.h>
#include <drm/drm_connector.h>
#include <drm/drm_panel.h>
#include <drm/drm_bridge.h>
#include <video/videomode.h>
#include "mtk_drm_crtc.h"
#include "mtk_drm_ddp_comp.h"
#include "mtk_panel_ext.h"
#ifndef DRM_CMDQ_DISABLE
#include <linux/soc/mediatek/mtk-cmdq-ext.h>
#else
#include "mtk-cmdq-ext.h"
#endif

struct t_condition_wq {
	wait_queue_head_t wq;
	atomic_t condition;
};

#ifdef CONFIG_MI_DISP
#include "mi_disp/mi_dsi_panel.h"
#include "mi_disp/mi_dsi_panel_count.h"
#endif

enum DSI_N_Version {
	VER_N12 = 0,
	VER_N7,
	VER_N6,
	VER_N5,
	VER_N4,
	VER_N3,
};

enum PREURGENT_MODE {
	PREURGENT_NOT_SUPPORT = 0,
	PREURGENT_SUPPORT_VDO,
	PREURGENT_SUPPORT_CMD,
	PREURGENT_SUPPORT_ALL,
};

struct mtk_dsi_driver_data {
	const u32 reg_cmdq0_ofs;
	const u32 reg_cmdq1_ofs;
	const u32 reg_vm_cmd_con_ofs;
	const u32 reg_vm_cmd_data0_ofs;
	const u32 reg_vm_cmd_data10_ofs;
	const u32 reg_vm_cmd_data20_ofs;
	const u32 reg_vm_cmd_data30_ofs;
	const u32 reg_dsi_input_dbg_ofs;
	const u32 reg_shadow_ofs;
	s32 (*poll_for_idle)(struct mtk_dsi *dsi, struct cmdq_pkt *handle);
	irqreturn_t (*irq_handler)(int irq, void *dev_id);
/*O6 code for HQ-392826 by zhaobeidou at 2024/07/11 start*/
#ifdef CONFIG_MI_ESD_SUPPORT
	char *mi_esd_eint_compat;
#endif
/*O6 code for HQ-392826 by zhaobeidou at 2024/07/11 end*/
	char *esd_eint_compat;
	bool support_shadow;
	bool need_bypass_shadow;
	bool need_wait_fifo;
	bool new_rst_dsi;
	const u32 buffer_unit;
	const u32 sram_unit;
	const u32 urgent_lo_fifo_us;
	const u32 urgent_hi_fifo_us;
	const u32 output_valid_fifo_us;
	bool dsi_buffer;
	bool smi_dbg_disable;
	bool require_phy_reset; /* reset phy before trigger DSI */
	bool keep_hs_eotp; /* keep HS eotp */
	bool support_rd_cmdq;
	enum PREURGENT_MODE support_pre_urgent;
	bool non_block_urgent_wa;
	bool disable_te_timeout_by_set_cnt;
	bool vm_rgb_time_interval; /* RGB or HBP interval */
	u32 max_vfp;
	void (*mmclk_by_datarate)(struct mtk_dsi *dsi,
		struct mtk_drm_crtc *mtk_crtc, unsigned int en);
	const unsigned int bubble_rate;
	const enum DSI_N_Version n_verion;
	const u32 reg_phy_base;
	const u32 reg_20_ofs;
	const u32 reg_30_ofs;
	const u32 reg_40_ofs;
	const u32 reg_100_ofs;
	const u32 dsi_size_con;
	const u32 dsi_vfp_early_stop;
	const u32 dsi_lfr_con;
	const u32 dsi_cmdq_con;
	const u32 dsi_type1_hs;
	const u32 dsi_hstx_ckl_wc;
	const u32 dsi_mem_conti;
	const u32 dsi_time_con;
	const u32 dsi_reserved;
	const u32 dsi_state_dbg6;
	const u32 dsi_dbg_sel;
	const u32 dsi_shadow_dbg;
	const u32 dsi_scramble_con;
	const u32 dsi_target_nl;
	const u32 dsi_buf_con_base;
	const u32 dsi_phy_syncon;
	//vdo ltpo
	const u32 dsi_ltpo_vdo_con;
	const u32 dsi_ltpo_vdo_sq0;
	bool support_bl_at_te;
	bool dsi_cmd_v2_en;
	const u32 dsi_rx_trig_sta;
	const u32 dsi_rx_con;
	const u32 con_offset;
	const u32 dsi_cmdq_size;
	const u32 dsi_cmdq_page;
	bool dsi_irq_ts_debug;
	const u32 dsi_cmdq_rd_max_sz_cpu;
	const u32 dsi_cmdq_rd_max_sz_gce;
	const u32 dsi_rx_data_rd_max_sz;
	bool support_pu_con;
	bool support_frame_tb_v5;
};

struct mtk_dsi {
	/* stock 305 compat: only fields accessed by panel modules */
	unsigned char _pad_to_panel[0x10d0];
	struct drm_panel *panel;
	unsigned char _pad_to_mi_cfg[0x15c0 - 0x10d0 - sizeof(struct drm_panel *)];
	struct mi_dsi_panel_cfg mi_cfg;
	unsigned char _pad_to_display_type[0x16a8 - 0x15c0 - sizeof(struct mi_dsi_panel_cfg)];
	const char *display_type;
};

#if CONFIG_MI_DISP
struct lcm {
	struct device *dev;
	struct drm_panel panel;
	struct backlight_device *backlight;
	struct gpio_desc *reset_gpio;
	struct gpio_desc *bias_pos;
	struct gpio_desc *dvdd_gpio;
	struct gpio_desc *cam_gpio;
	struct gpio_desc *leden_gpio;
	struct gpio_desc *vddio18_gpio;
	struct gpio_desc *vci30_gpio;

	struct gpio_desc *vddi_gpio;
	struct gpio_desc *vdd_gpio;
	struct gpio_desc *vci_gpio;
	int pmode_id;
	struct list_head probed_modes;
	struct mutex lhbm_lock;
	enum doze_brightness_state doze_brightness;

	bool prepared;
	bool enabled;
	bool hbm_en;
	bool wqhd_en;
	bool dc_status;
	bool hbm_enabled;
	bool lhbm_en;
	bool doze_suspend;

	int error;
	const char *panel_info;
	int dynamic_fps;
	u32 doze_brightness_state;
	u32 doze_state;

	struct pinctrl *pinctrl_gpios;
	struct pinctrl_state *err_flag_irq;
	struct drm_connector *connector;

	u32 max_brightness_clone;
	u32 factory_max_brightness;
	struct mutex panel_lock;
	struct mi_dsi_panel_count mi_count;
	int bl_max_level;
	int gir_status;
	int spr_status;
	int crc_level;
	int mode_index;
	unsigned int gate_ic;
	int panel_id;
	int gray_level;

	/* DDIC auto update gamma */
	u32 last_refresh_rate;
	bool need_auto_update_gamma;
	ktime_t last_mode_switch_time;
	int peak_hdr_status;
};
#endif

enum dsi_porch_type;
extern int dsi_cmd_v2_dbg[DSI_CMD_V2_SCN_NUM];
extern int esd_flush_fail_flag;

s32 mtk_dsi_poll_for_idle(struct mtk_dsi *dsi, struct cmdq_pkt *handle);
irqreturn_t mtk_dsi_irq_status(int irq, void *dev_id);
void mtk_dsi_set_mmclk_by_datarate_V1(struct mtk_dsi *dsi,
	struct mtk_drm_crtc *mtk_crtc, unsigned int en);
void mtk_dsi_set_mmclk_by_datarate_V2(struct mtk_dsi *dsi,
	struct mtk_drm_crtc *mtk_crtc, unsigned int en);
int mtk_dsi_get_virtual_width(struct mtk_dsi *dsi,
	struct drm_crtc *crtc);
int mtk_dsi_get_virtual_heigh(struct mtk_dsi *dsi,
	struct drm_crtc *crtc);
unsigned int mtk_dsi_default_rate(struct mtk_dsi *dsi);
struct mtk_panel_ext *mtk_dsi_get_panel_ext(struct mtk_ddp_comp *comp);
void mtk_disp_mutex_trigger(struct mtk_disp_mutex *mutex, void *handle);
void mtk_output_bdg_enable(struct mtk_dsi *dsi, int force_lcm_update);
unsigned int _dsi_get_pcw(unsigned long data_rate,
	unsigned int pcw_ratio);
int mtk_dsi_porch_setting(struct mtk_ddp_comp *comp, struct cmdq_pkt *handle,
			  enum dsi_porch_type type, unsigned int value);
void mtk_dsi_porch_config(struct mtk_dsi *dsi, struct cmdq_pkt *handle);
int mtk_drm_dummy_cmd_on_ioctl(struct drm_device *dev, void *data,
		struct drm_file *file_priv);
unsigned long long mtk_get_cur_backlight(struct drm_crtc *crtc);
int mtk_mipi_dsi_cmd(void *dsi, void *handle, struct mtk_dsi_cmd_option *cmd_opt, const struct mtk_dsi_cmd_msg *cmd_msg);
enum dsi_cmd_verion mtk_dsi_cmd_version(void);

unsigned int mtk_dsi_get_line_time_vdo(struct mtk_drm_crtc *mtk_crtc,
	struct mtk_dsi *dsi, unsigned int ps_wc);
unsigned int mtk_dsi_get_dsc_compress_rate(struct mtk_dsi *dsi);


#endif

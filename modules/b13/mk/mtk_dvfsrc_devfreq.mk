obj-m := mtk-dvfsrc-devfreq.o
include $(B13)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/mtk-dvfsrc-devfreq.ko (vendor_ramdisk, 16984 Б,
# sha256 d3777e7d…), depends mtk-dvfsrc, импорты 15, экспортов 0,
# description "MTK DVFSRC devfreq driver", author Arvin wang
# <arvin.wang@mediatek.com>.
# Источник: drivers/devfreq/mtk-dvfsrc-devfreq.c; BUILD.bazel
# define_mgk_ddk_ko mtk-dvfsrc-devfreq: srcs ["mtk-dvfsrc-devfreq.c"],
# ko_deps mtk-dvfsrc → 1 объект mtk-dvfsrc-devfreq.o.
# CONFIG-веток в .c нет. mgk_defs.mk задаёт CONFIG_MTK_DVFSRC=1 → в
# <linux/soc/mediatek/mtk_dvfsrc.h> активны прототипы
# mtk_dvfsrc_send_request/mtk_dvfsrc_query_info (импорты стока; провайдер
# mtk-dvfsrc.ko есть в stock-vramdisk и в stock.symvers.all).
# <linux/soc/mediatek/mtk_dvfsrc.h> и mtk_sip_svc.h — из $(DMP)/include.

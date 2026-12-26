obj-m := teeperf.o
teeperf-y := main.o user.o
include $(B16)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src)
# Сток: stock-vramdisk/teeperf.ko (vendor_ramdisk, 23968 Б, sha256
# e2ea363175bacc3f94a6758549176f6fca3dfc34181ec3b0d94880c9f83e6c83),
# depends —, импортов 27 (__versions), экспортов 0, modinfo name=teeperf,
# author Jackson Chang <jackson-kt.chang@mediatek.com>, description "TEE perf
# driver", license GPL v2, alias platform:mediatek,teeperf (в of_match_table).
# Источник: MTK_kernel_device_modules/drivers/tee/teeperf/{main.c,user.c,
# user.h}; BUILD.bazel define_mgk_ddk_ko teeperf: srcs glob **/*.c/**/*.h,
# includes ["."]; Makefile teeperf-y := main.o user.o,
# obj-$(CONFIG_TEE_PERF_SUPPORT) += teeperf.o. 2 объекта main.o user.o.
# CONFIG_TEE_PERF_SUPPORT=1 (mgk_defs); CONFIG_COMPAT=y, CONFIG_PROC_FS=y
# (out/.config): в user.c есть compat_ioctl и proc_create("teeperf_dbg").
# Штатный kstrtol() на arm64 inline сводится к kstrtoll() (как импорт стока).
# Головные include — common/include; своего исходного каталога вне user.h нет.

obj-m := perf_common_v.o
perf_common_v-y := perf_common_main.o perf_common_api_cfi_only.o \
  perf_common_hook_cfi_only.o
include $(B14)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) \
  -I$(DMP)/drivers/misc/mediatek/include \
  -I$(DMP)/drivers/misc/mediatek/sched/eas
# Регистрация .cmd для предсобранных объектов: при CONFIG_MODVERSIONS=y
# (out/.config: CONFIG_MODVERSIONS=y, CONFIG_EXTENDED_MODVERSIONS=y) modpost
# (modpost.c mod_set_crcs → extract_crcs_for_object / sumversion.c) читает
# dir/.<obj>.o.cmd для каждого объекта из perf_common_v.mod; без него —
# "No such file or directory" и падение MODPOST. Правило kbuild
# $(obj)/%: $(src)/%_shipped (scripts/Makefile.lib:304) копирует для always-y
# `.cmd` из `.cmd_shipped` (как в штатном Kbuild tanzanite:
# always-y += src/.perf_common_hook.o.cmd / .perf_common_api.o.cmd).
# Файлы .cmd_shipped в tanzanite пустые (0 Б): экспортов в этих объектах нет,
# записей #SYMVER для CRC нет — modpost читает пустой файл и не ищет символы.
# .o_shipped → .o копируются тем же правилом (COPY в логе сборки).
always-y += .perf_common_api_cfi_only.o.cmd .perf_common_hook_cfi_only.o.cmd
# Сток: stock-dlkm/lib/modules/perf_common_v.ko (vendor_dlkm, 13256 Б,
# sha256 85a26241…), depends mtk_perf_common, импорты 3: _printk, snprintf,
# format_sbin_data_hook (mtk_perf_common); ЭКСПОРТОВ НЕТ (в стоке нет
# __ksymtab_*; format_sbin_data и init_perf_common_hook — обычные глобальные
# T-символы); license Proprietary, description "MediaTek perf_common_v",
# author "MediaTek Inc.", modinfo name=perf_common_v.
# Источник: MTK_kernel_modules/perf_common_cus/src/. BUILD.bazel
# define_mgk_ddk_ko perf_common_cus (out=perf_common_v.ko): при
# CONFIG_ARM64_AND_MTK_PERF_COMMON_AND_CFI_CLANG srcs = perf_common_main.c +
# *_cfi_only.o_shipped (+ .cmd_shipped); при ..._NO_CFI_CLANG — *_no_cfi.o_shipped;
# при выключенном CONFIG_ARM64_AND_MTK_PERF_COMMON — perf_common_main_shell.c.
# CFI: в out/.config CONFIG_CFI_CLANG=y и в стоке есть
# __kcfi_typeid_format_sbin_data=0xc8190337 (совпадает с
# perf_common_hook_cfi_only.o_shipped) → берём cfi_only-объекты.
# Исходников perf_common_api.c/perf_common_hook.c в tanzanite нет (только
# .h и предсобранные .o_shipped), поэтому в src/ и prepare() переносятся
# perf_common_main.c, perf_common_ko.h, perf_common_api.h,
# perf_common_{api,hook}_cfi_only.o_shipped и
# .perf_common_{api,hook}_cfi_only.o.cmd_shipped (исключение из правила
# «только .c/.h»); kbuild копирует их в .o/.cmd правилом
# $(obj)/%: $(src)/%_shipped (scripts/Makefile.lib:304).
# 3 объекта: perf_common_main.o (собирается из .c), perf_common_api_cfi_only.o,
# perf_common_hook_cfi_only.o. Include-пути из BUILD.bazel copts;
# format_sbin_data_hook есть в stock.symvers.all (mtk_perf_common), поэтому
# depends=mtk_perf_common.

obj-m := cfg80211.o
cfg80211-y := core.o sysfs.o radiotap.o util.o reg.o scan.o nl80211.o \
  mlme.o ibss.o sme.o chan.o ethtool.o mesh.o ap.o trace.o ocb.o pmsr.o of.o \
  shipped-certs.o
CFLAGS_trace.o := -I$(src)
# Свой mk без common.mk (как mac80211 в b11): общий INCS не нужен, а лишние
# MTK include-пути могут перехватить локальные "core.h"/"trace.h".
# Глобальные заголовки (<net/cfg80211.h>, <linux/nl80211.h>) берутся из
# $(srctree)/include (common/include, байт-в-байт с XOS/include).
ccflags-y += -I$(src)
# Сток stock-dlkm/cfg80211.ko (net/wireless, depends rfkill):
#  - CONFIG_CFG80211=1, CONFIG_NL80211_TESTMODE=1 (в mgk_defs; в стоке
#    nl80211_testmode_dump и NL80211_MCGRP_TESTMODE);
#  - CONFIG_CFG80211_REQUIRE_SIGNED_REGDB=1 (в стоке load_builtin_regdb_keys,
#    verify_pkcs7_signature, строка "Loading compiled-in X.509 certificates...");
#  - CONFIG_CFG80211_USE_KERNEL_REGDB_KEYS=1 (в стоке shipped_regdb_certs*);
#  - CONFIG_CFG80211_CRDA_SUPPORT=1 (в стоке crda_timeout_work);
#  - CONFIG_CFG80211_DEFAULT_PS=1 (default y в Kconfig, CFG80211_CERTIFICATION_ONUS не задан).
# Не заданы (в стоке нет): CFG80211_DEBUGFS (нет cfg80211_debugfs_rdev_add/
# wiphy_locked_debugfs_*), CFG80211_WEXT (нет wext_*), EXTRA_REGDB_KEYDIR
# (нет extra_regdb_certs), REG_CELLULAR_HINTS.
# of.o — CONFIG_OF=y из out/.config (в стоке wiphy_read_of_freq_limits).
ccflags-y += -DCONFIG_CFG80211=1
ccflags-y += -DCONFIG_NL80211_TESTMODE=1
ccflags-y += -DCONFIG_CFG80211_REQUIRE_SIGNED_REGDB=1
ccflags-y += -DCONFIG_CFG80211_USE_KERNEL_REGDB_KEYS=1
ccflags-y += -DCONFIG_CFG80211_CRDA_SUPPORT=1
ccflags-y += -DCONFIG_CFG80211_DEFAULT_PS=1

$(obj)/shipped-certs.c: $(sort $(wildcard $(src)/certs/*.hex))
	@$(kecho) "  GEN     $@"
	$(Q)(echo '#include "reg.h"'; \
	  echo 'const u8 shipped_regdb_certs[] = {'; \
	  echo | cat - $^ ; \
	  echo '};'; \
	  echo 'unsigned int shipped_regdb_certs_len = sizeof(shipped_regdb_certs);'; \
	 ) > $@

clean-files += shipped-certs.c

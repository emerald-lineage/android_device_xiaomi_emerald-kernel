obj-m := mac80211.o
mac80211-y := main.o status.o driver-ops.o sta_info.o wep.o aead_api.o wpa.o \
  scan.o offchannel.o ht.o agg-tx.o agg-rx.o vht.o he.o s1g.o ibss.o iface.o link.o \
  rate.o michael.o tkip.o aes_cmac.o aes_gmac.o fils_aead.o cfg.o ethtool.o rx.o \
  spectmgmt.o tx.o key.o util.o parse.o wme.o chan.o trace.o mlme.o tdls.o ocb.o \
  airtime.o eht.o pm.o wbrf.o rc80211_minstrel_ht.o
CFLAGS_trace.o := -I$(src)
ccflags-y += -DDEBUG
ccflags-y += -DCONFIG_MAC80211_RC_MINSTREL=1
ccflags-y += -DCONFIG_MAC80211_RC_DEFAULT='"minstrel_ht"'

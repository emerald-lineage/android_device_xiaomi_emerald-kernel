#!/bin/bash
# B15 sub-batch 1 (4 modules, other, all vendor_ramdisk):
#   pinctrl_mtk_v2 (pinctrl-mtk-v2.ko, drivers/pinctrl/mediatek,
#     3 objects: mtk-eint.o, pinctrl-mtk-common-v2.o, pinctrl-paris.o, dep —),
#   pinctrl_mt6789 (pinctrl-mt6789.ko, dep pinctrl-mtk-v2),
#   pinctrl_mtk_common_v2_debug (pinctrl-mtk-common-v2_debug.ko,
#     dep pinctrl-mtk-v2),
#   reset_ti_syscon (reset-ti-syscon.ko, dep —).
# B15 sub-batch 2 (4 modules, other):
#   reboot_mode (reboot-mode.ko, vendor_dlkm+vendor_ramdisk, dep —;
#     stock .ko identical in both sections, verified against stock-vramdisk),
#   syscon_reboot_mode (syscon-reboot-mode.ko, vendor_dlkm+vendor_ramdisk,
#     dep reboot-mode; stock .ko identical in both sections),
#   rtc_mt6397 (rtc-mt6397.ko, vendor_ramdisk, dep —; MTK variant of source),
#   sec_rng (sec-rng.ko, vendor_ramdisk, dep —).
# B15 sub-batch 3 (4 modules, other):
#   rpmb (rpmb.ko, vendor_ramdisk, dep —; core.c only, CONFIG_RPMB_INTF_DEV off),
#   rpmb_mtk (rpmb-mtk.ko, vendor_ramdisk, dep mcDrvModule,ufs-mediatek-mod,rpmb),
#   spi_mt65xx (spi-mt65xx.ko, vendor_ramdisk, dep irq-dbg; MTK variant of source),
#   snd_soc_fs1815 (snd-soc-fs1815.ko, vendor_dlkm, dep —; emerald510 source
#     adapted to 6.12).
# Default (no args) builds sub-batch 3 only; sub-batch 1-2 modules stay
# available when passed as arguments (all 12 mk files/sources are prepared).
# Build from the sources in src/, patch exported CRCs to the stock 305 values,
# reorder modinfo depends to stock, strip debug info and verify each .ko.
# Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b15/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b15-build).
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b15-build}
mkdir -p "$B"
LOG=${LOG:-$B/build-$(date +%Y%m%d).log}
exec > >(tee "$LOG") 2>&1
echo "=== $(date '+%F %T') b15 sub3 build"
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
MKM=${MKM:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_modules}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
STOCK_RAMDISK=${STOCK_RAMDISK:-/mnt/ssd/kernel-src/stock-vramdisk}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
TOOLS=${TOOLS:-$HERE/../tools}
VERIFY=${VERIFY:-/home/ramdll/projects/emerald-build/tools/kernel-mod/verify_mod.py}
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
export B15=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
XOS=$SRC/Xiaomi_Kernel_OpenSource
E510=$SRC/emerald510/kernel
ALL="rpmb rpmb_mtk spi_mt65xx snd_soc_fs1815"
OLD_ALL="pinctrl_mtk_v2 pinctrl_mt6789 pinctrl_mtk_common_v2_debug reset_ti_syscon reboot_mode syscon_reboot_mode rtc_mt6397 sec_rng"
MK_ALL="$ALL $OLD_ALL"
MODS=${@:-$ALL}

module_dir() { case $1 in
  pinctrl_mtk_v2|pinctrl_mt6789|pinctrl_mtk_common_v2_debug) echo "$1/MTK_kernel_device_modules/drivers/pinctrl/mediatek" ;;
  reset_ti_syscon) echo "reset_ti_syscon/MTK_kernel_device_modules/drivers/reset" ;;
  reboot_mode) echo "reboot_mode/Xiaomi_Kernel_OpenSource/drivers/power/reset" ;;
  syscon_reboot_mode) echo "syscon_reboot_mode/Xiaomi_Kernel_OpenSource/drivers/power/reset" ;;
  rtc_mt6397) echo "rtc_mt6397/MTK_kernel_device_modules/drivers/rtc" ;;
  sec_rng) echo "sec_rng/MTK_kernel_device_modules/drivers/char/hw_random" ;;
  rpmb|rpmb_mtk) echo "$1/MTK_kernel_device_modules/drivers/char/rpmb" ;;
  spi_mt65xx) echo "spi_mt65xx/MTK_kernel_device_modules/drivers/spi" ;;
  snd_soc_fs1815) echo "snd_soc_fs1815/emerald510/kernel/sound/soc/codecs/fs1815" ;;
esac; }

stock_dir() { case $1 in
  # reboot_mode/syscon_reboot_mode: stock .ko sha256 identical in stock-vramdisk
  # and stock-dlkm; verified once against stock-vramdisk.
  pinctrl_mtk_v2|pinctrl_mt6789|pinctrl_mtk_common_v2_debug|reset_ti_syscon) echo "$STOCK_RAMDISK" ;;
  reboot_mode|syscon_reboot_mode|rtc_mt6397|sec_rng|rpmb|rpmb_mtk|spi_mt65xx) echo "$STOCK_RAMDISK" ;;
  snd_soc_fs1815) echo "$STOCK_DLKM" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped" "$B/verify"; mkdir -p "$B/mods" "$B/stripped" "$B/verify"
  local d

  d=$B/mods/$(module_dir pinctrl_mtk_v2); mkdir -p "$d"
  cp "$MD/drivers/pinctrl/mediatek/"{mtk-eint.c,pinctrl-mtk-common-v2.c,pinctrl-paris.c,mtk-eint.h,pinctrl-mtk-common-v2.h,pinctrl-paris.h} "$d/"

  d=$B/mods/$(module_dir pinctrl_mt6789); mkdir -p "$d"
  cp "$MD/drivers/pinctrl/mediatek/"{pinctrl-mt6789.c,pinctrl-mtk-mt6789.h,pinctrl-paris.h,pinctrl-mtk-common-v2.h,mtk-eint.h} "$d/"

  d=$B/mods/$(module_dir pinctrl_mtk_common_v2_debug); mkdir -p "$d"
  cp "$MD/drivers/pinctrl/mediatek/"{pinctrl-mtk-common-v2_debug.c,pinctrl-paris.h,pinctrl-mtk-common-v2.h,mtk-eint.h} "$d/"

  d=$B/mods/$(module_dir reset_ti_syscon); mkdir -p "$d"
  cp "$MD/drivers/reset/reset-ti-syscon.c" "$d/"

  d=$B/mods/$(module_dir reboot_mode); mkdir -p "$d"
  cp "$XOS/drivers/power/reset/reboot-mode.c" "$d/"

  d=$B/mods/$(module_dir syscon_reboot_mode); mkdir -p "$d"
  cp "$XOS/drivers/power/reset/syscon-reboot-mode.c" "$d/"

  d=$B/mods/$(module_dir rtc_mt6397); mkdir -p "$d"
  cp "$MD/drivers/rtc/rtc-mt6397.c" "$d/"

  d=$B/mods/$(module_dir sec_rng); mkdir -p "$d"
  cp "$MD/drivers/char/hw_random/sec-rng.c" "$d/"

  d=$B/mods/$(module_dir rpmb); mkdir -p "$d"
  cp "$MD/drivers/char/rpmb/"{core.c,rpmb-cdev.h} "$d/"

  d=$B/mods/$(module_dir rpmb_mtk); mkdir -p "$d/drrpmb_gp/public"
  cp "$MD/drivers/char/rpmb/"{rpmb-mtk.c,rpmb-mtk.h} "$d/"
  cp "$MD/drivers/char/rpmb/drrpmb_gp/public/"{dci.h,drrpmb_Api.h,drrpmb_gp_Api.h} \
    "$d/drrpmb_gp/public/"

  d=$B/mods/$(module_dir spi_mt65xx); mkdir -p "$d"
  cp "$MD/drivers/spi/spi-mt65xx.c" "$d/"

  d=$B/mods/$(module_dir snd_soc_fs1815); mkdir -p "$d"
  cp "$E510/sound/soc/codecs/fs1815/"{fs1815.c,fsm_core.c,fsm_i2c.c,fsm_firmware.c,fsm_misc.c,fsm_sysfs.c,fsm-dev.h,fsm_public.h} "$d/"

  for m in $MK_ALL; do
    cp "$HERE/mk/$m.mk" "$B/mods/$(module_dir $m)/Makefile"
  done
}

build_one() {
  local m=$1 M=$B/mods/$(module_dir $1)
  echo "=== $m"
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$M" \
    DEVICE_MODULES_PATH="$DMP" MTK_PLATFORM=mt6789 DMP="$DMP" MKM="$MKM" \
    KBUILD_EXTRA_SYMBOLS="$SYMVERS" NOSTDINC_FLAGS="-nostdinc -I$DMP/include" clean >/dev/null 2>&1 || true
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$M" \
    DEVICE_MODULES_PATH="$DMP" MTK_PLATFORM=mt6789 DMP="$DMP" MKM="$MKM" \
    KBUILD_EXTRA_SYMBOLS="$SYMVERS" NOSTDINC_FLAGS="-nostdinc -I$DMP/include" modules -j4
}

prepare
for m in $MODS; do build_one "$m"; done

# Rewrite modinfo 'depends' to the stock module's string when the token set
# matches but the order differs (mt6789/debug: depends pinctrl-mtk-v2).
declare -A KO=( [pinctrl_mtk_v2]=pinctrl-mtk-v2 [pinctrl_mt6789]=pinctrl-mt6789 [pinctrl_mtk_common_v2_debug]=pinctrl-mtk-common-v2_debug [reset_ti_syscon]=reset-ti-syscon [reboot_mode]=reboot-mode [syscon_reboot_mode]=syscon-reboot-mode [rtc_mt6397]=rtc-mt6397 [sec_rng]=sec-rng [rpmb]=rpmb [rpmb_mtk]=rpmb-mtk [spi_mt65xx]=spi-mt65xx [snd_soc_fs1815]=snd-soc-fs1815 )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  stock=$(stock_dir $m)/$n.ko
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  python3 "$HERE/patch_depends_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done

# --- verify every .ko against the stock 305 module
echo
echo "=== verify_mod"
VJ=$B/verify; mkdir -p "$VJ"
ok=0; total=0
for m in $MODS; do
  n=${KO[$m]}
  vstock=$(stock_dir $m)/$n.ko
  total=$((total + 1))
  python3 "$VERIFY" "$B/stripped/$n.ko" --stock "$vstock" --json > "$VJ/$n.json" || true
  verdict=''; row=''
  read -r verdict row < <(python3 - "$VJ/$n.json" "$n" <<'PY'
import json, sys
name = sys.argv[2]
try:
    r = json.load(open(sys.argv[1]))
except Exception as ex:
    print('FAIL', f"{name}: FAIL (verify_mod: {ex})")
    sys.exit(0)
i, k, e = r['imports'], r['kcfi'], r['exports']
imp = f"{i['common']}/{i['stock']}"
if i['crc_diff'] or i['missing'] or i['extra']:
    imp += f" (crc-diff {len(i['crc_diff'])}, missing {len(i['missing'])}, extra {len(i['extra'])})"
kc = f"{k['common']}/{k['stock']} real-diff {len(k['real_diff'])}"
exp = f"{e['common']}/{e['stock']}"
if e['crc_diff'] or e['missing'] or e['extra']:
    exp += f" (crc-diff {len(e['crc_diff'])}, missing {len(e['missing'])}, extra {len(e['extra'])})"
ds, db = r['depends']['stock'], r['depends']['built']
dep = db or '—'
if ds != db:
    dep = f"'{db}' != stock '{ds}'"
print(r['verdict'], f"{name}: {r['verdict']} (имп. {imp}, kCFI {kc}, эксп. {exp}, depends {dep})")
PY
)
  echo "$row"
  if [ "$verdict" = OK ]; then ok=$((ok + 1)); fi
done
echo "ИТОГ: $ok/$total OK"
echo BUILD_OK

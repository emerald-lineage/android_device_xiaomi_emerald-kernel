#!/bin/bash
# B07 mtk-misc (12 modules total): build from the sources in src/, patch exported
# CRCs to the stock 305 values, strip debug info and verify each .ko.
# Batch 1 (5 of 12): mtk_cm_mgr_mt6789, mtk_composite, mtk_cpu_power_throttling,
#   mtk_dvfsrc_helper, mtk_dynamic_loading_throttling.
# Batch 2 (5 of 12): mtk_low_battery_throttling, mtk_ioctl_powerhal, mtk_ioctl_touch_boost,
#   mtk_irtx_pwm, mtk_lpm_legacy.
# Batch 3 (2 of 12): mtk_lpm_dbg_common_v1_legacy, mtk_lpm_dbg_mt6789_legacy.
# Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b07_misc/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b07-misc-build):
#   vendor_dlkm: mtk_cm_mgr_mt6789, mtk-composite (module mtk_composite),
#     mtk_cpu_power_throttling, mtk_dynamic_loading_throttling,
#     mtk_low_battery_throttling, mtk_ioctl_powerhal, mtk_ioctl_touch_boost,
#     mtk_irtx_pwm, mtk-lpm-legacy (module mtk_lpm_legacy),
#     mtk-lpm-dbg-common-v1-legacy, mtk-lpm-dbg-mt6789-legacy
#   vendor_ramdisk: mtk-dvfsrc-helper (module mtk_dvfsrc_helper)
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b07-misc-build}
mkdir -p "$B"
LOG=${LOG:-$B/build-$(date +%Y%m%d).log}
exec > >(tee "$LOG") 2>&1
echo "=== $(date '+%F %T') b07_misc build"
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
export B07=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="mtk_cm_mgr_mt6789 mtk_composite mtk_cpu_power_throttling mtk_dvfsrc_helper mtk_dynamic_loading_throttling mtk_low_battery_throttling mtk_ioctl_powerhal mtk_ioctl_touch_boost mtk_irtx_pwm mtk_lpm_legacy mtk_lpm_dbg_common_v1_legacy mtk_lpm_dbg_mt6789_legacy"
MODS=${@:-$ALL}

module_dir() { case $1 in
  mtk_cm_mgr_mt6789) echo "mtk_cm_mgr_mt6789/drivers/misc/mediatek/cm_mgr_legacy_v1" ;;
  mtk_composite) echo "mtk_composite/drivers/misc/mediatek/flashlight" ;;
  mtk_cpu_power_throttling|mtk_dynamic_loading_throttling) echo "$1/drivers/misc/mediatek/power_throttling" ;;
  mtk_dvfsrc_helper) echo "mtk_dvfsrc_helper/drivers/misc/mediatek/dvfsrc" ;;
  mtk_low_battery_throttling) echo "$1/drivers/misc/mediatek/power_throttling" ;;
  mtk_ioctl_powerhal|mtk_ioctl_touch_boost) echo "$1/drivers/misc/mediatek/performance/perf_ioctl" ;;
  mtk_irtx_pwm) echo "$1/drivers/misc/mediatek/irtx" ;;
  mtk_lpm_legacy|mtk_lpm_dbg_common_v1_legacy|mtk_lpm_dbg_mt6789_legacy) echo "$1/drivers/misc/mediatek/lpm_legacy" ;;
esac; }

src_subtree() { case $1 in
  mtk_cm_mgr_mt6789) echo drivers/misc/mediatek/cm_mgr_legacy_v1 ;;
  mtk_composite) echo drivers/misc/mediatek/flashlight ;;
  mtk_cpu_power_throttling|mtk_dynamic_loading_throttling) echo drivers/misc/mediatek/power_throttling ;;
  mtk_dvfsrc_helper) echo drivers/misc/mediatek/dvfsrc ;;
  mtk_low_battery_throttling) echo drivers/misc/mediatek/power_throttling ;;
  mtk_ioctl_powerhal|mtk_ioctl_touch_boost) echo drivers/misc/mediatek/performance/perf_ioctl ;;
  mtk_irtx_pwm) echo drivers/misc/mediatek/irtx ;;
  mtk_lpm_legacy|mtk_lpm_dbg_common_v1_legacy|mtk_lpm_dbg_mt6789_legacy) echo drivers/misc/mediatek/lpm_legacy ;;
esac; }

stock_dir() { case $1 in
  mtk_cm_mgr_mt6789|mtk_composite|mtk_cpu_power_throttling|mtk_dynamic_loading_throttling|mtk_low_battery_throttling|mtk_ioctl_powerhal|mtk_ioctl_touch_boost|mtk_irtx_pwm|mtk_lpm_legacy|mtk_lpm_dbg_common_v1_legacy|mtk_lpm_dbg_mt6789_legacy) echo "$STOCK_DLKM" ;;
  *) echo "$STOCK_RAMDISK" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped" "$B/verify"; mkdir -p "$B/mods" "$B/stripped" "$B/verify"
  for m in $ALL; do
    local d=$B/mods/$(module_dir $m)
    mkdir -p "$d"
    cp -a "$MD/$(src_subtree $m)/." "$d/"
    cp "$HERE/mk/$m.mk" "$d/Makefile"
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

declare -A KO=( [mtk_cm_mgr_mt6789]=mtk_cm_mgr_mt6789 [mtk_composite]=mtk-composite [mtk_cpu_power_throttling]=mtk_cpu_power_throttling [mtk_dvfsrc_helper]=mtk-dvfsrc-helper [mtk_dynamic_loading_throttling]=mtk_dynamic_loading_throttling [mtk_low_battery_throttling]=mtk_low_battery_throttling [mtk_ioctl_powerhal]=mtk_ioctl_powerhal [mtk_ioctl_touch_boost]=mtk_ioctl_touch_boost [mtk_irtx_pwm]=mtk_irtx_pwm [mtk_lpm_legacy]=mtk-lpm-legacy [mtk_lpm_dbg_common_v1_legacy]=mtk-lpm-dbg-common-v1-legacy [mtk_lpm_dbg_mt6789_legacy]=mtk-lpm-dbg-mt6789-legacy )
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

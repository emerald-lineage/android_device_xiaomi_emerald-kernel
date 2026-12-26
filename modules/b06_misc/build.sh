#!/bin/bash
# B06 mtk-misc (12 modules total): build from the sources in src/, patch exported
# CRCs to the stock 305 values, strip debug info and verify each .ko.
# Batch 1 (5 of 12): mi_rmap_efficiency, miev, mkp, mm_monitor_platform_mt6789, mmprofile.
# Batch 2 (5 of 12): mrdump, monitor_hang, mtk_bp_thl, mtk_battery_oc_throttling,
#   mtk_apu_power_throttling.
# Batch 3 (2 of 12): mtk_cm_ipi_legacy_v1, mtk_cm_mgr_legacy_v1.
# Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b06_misc/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b06-misc-build):
#   vendor_dlkm: mi_rmap_efficiency, mtk_bp_thl, mtk_battery_oc_throttling,
#     mtk_apu_power_throttling, mtk_cm_ipi_legacy_v1, mtk_cm_mgr_legacy_v1
#   vendor_ramdisk: miev, mkp, mm-monitor-platform-mt6789, mmprofile, mrdump, monitor_hang
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b06-misc-build}
mkdir -p "$B"
LOG=${LOG:-$B/build-$(date +%Y%m%d).log}
exec > >(tee "$LOG") 2>&1
echo "=== $(date '+%F %T') b06_misc build"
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
export B06=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="mi_rmap_efficiency miev mkp mm_monitor_platform_mt6789 mmprofile mrdump monitor_hang mtk_bp_thl mtk_battery_oc_throttling mtk_apu_power_throttling mtk_cm_ipi_legacy_v1 mtk_cm_mgr_legacy_v1"
MODS=${@:-$ALL}

module_dir() { case $1 in
  mi_rmap_efficiency) echo "mi_rmap_efficiency/drivers/misc/mediatek/mi_rmap_efficiency" ;;
  miev) echo "miev/drivers/misc/xiaomi/miev" ;;
  mkp) echo "mkp/drivers/misc/mediatek/mkp" ;;
  mm_monitor_platform_mt6789) echo "mm_monitor_platform_mt6789/drivers/misc/mediatek/mm_monitor" ;;
  mmprofile) echo "mmprofile/drivers/misc/mediatek/mmp" ;;
  mrdump) echo "mrdump/drivers/misc/mediatek/aee/mrdump" ;;
  monitor_hang) echo "monitor_hang/drivers/misc/mediatek/monitor_hang" ;;
  mtk_bp_thl|mtk_battery_oc_throttling|mtk_apu_power_throttling) echo "$1/drivers/misc/mediatek/power_throttling" ;;
  mtk_cm_ipi_legacy_v1|mtk_cm_mgr_legacy_v1) echo "$1/drivers/misc/mediatek/cm_mgr_legacy_v1" ;;
esac; }

src_subtree() { case $1 in
  mi_rmap_efficiency) echo drivers/misc/mediatek/mi_rmap_efficiency ;;
  miev) echo drivers/misc/xiaomi/miev ;;
  mkp) echo drivers/misc/mediatek/mkp ;;
  mm_monitor_platform_mt6789) echo drivers/misc/mediatek/mm_monitor ;;
  mmprofile) echo drivers/misc/mediatek/mmp ;;
  mrdump) echo drivers/misc/mediatek/aee/mrdump ;;
  monitor_hang) echo drivers/misc/mediatek/monitor_hang ;;
  mtk_bp_thl|mtk_battery_oc_throttling|mtk_apu_power_throttling) echo drivers/misc/mediatek/power_throttling ;;
  mtk_cm_ipi_legacy_v1|mtk_cm_mgr_legacy_v1) echo drivers/misc/mediatek/cm_mgr_legacy_v1 ;;
esac; }

stock_dir() { case $1 in
  mi_rmap_efficiency|mtk_bp_thl|mtk_battery_oc_throttling|mtk_apu_power_throttling|mtk_cm_ipi_legacy_v1|mtk_cm_mgr_legacy_v1) echo "$STOCK_DLKM" ;;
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

declare -A KO=( [mi_rmap_efficiency]=mi_rmap_efficiency [miev]=miev [mkp]=mkp [mm_monitor_platform_mt6789]=mm-monitor-platform-mt6789 [mmprofile]=mmprofile [mrdump]=mrdump [monitor_hang]=monitor_hang [mtk_bp_thl]=mtk_bp_thl [mtk_battery_oc_throttling]=mtk_battery_oc_throttling [mtk_apu_power_throttling]=mtk_apu_power_throttling [mtk_cm_ipi_legacy_v1]=mtk_cm_ipi_legacy_v1 [mtk_cm_mgr_legacy_v1]=mtk_cm_mgr_legacy_v1 )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  stock=$(stock_dir $m)/$n.ko
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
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

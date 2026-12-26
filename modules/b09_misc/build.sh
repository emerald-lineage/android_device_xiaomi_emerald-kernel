#!/bin/bash
# B09 mtk-misc (12 modules total): build from the sources in src/, patch exported
# CRCs to the stock 305 values, strip debug info and verify each .ko.
# Batch 1 (5 of 12): mtk_slbc, mtk_smi_dbg, mtk_ssc, mtk_ssc_dbg_v2, mtk_swpm_legacy.
# Batch 2 (5 of 12): mtk_swpm_perf_arm_pmu_legacy, mtk_swpm_dbg_common_v1_legacy,
#   mtk_vow, nfc_i2c, perf_helper.
# Batch 3 (2 of 12): pidmap, rps_perf.
# Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b09_misc/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b09-misc-build):
#   vendor_ramdisk: mtk_slbc, mtk-smi-dbg (module mtk_smi_dbg),
#     mtk-swpm-perf-arm-pmu-legacy (module mtk_swpm_perf_arm_pmu_legacy)
#   vendor_dlkm: mtk-ssc (module mtk_ssc), mtk-ssc-dbg-v2 (module mtk_ssc_dbg_v2),
#     mtk-swpm-legacy (module mtk_swpm_legacy), mtk-swpm-dbg-common-v1-legacy
#     (module mtk_swpm_dbg_common_v1_legacy), mtk-vow (module mtk_vow), nfc_i2c,
#     perf_helper (also vendor_ramdisk, same .ko), rps_perf
#   vendor_ramdisk (also): pidmap
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b09-misc-build}
mkdir -p "$B"
LOG=${LOG:-$B/build-$(date +%Y%m%d).log}
exec > >(tee "$LOG") 2>&1
echo "=== $(date '+%F %T') b09_misc build"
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
export B09=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="mtk_slbc mtk_smi_dbg mtk_ssc mtk_ssc_dbg_v2 mtk_swpm_legacy mtk_swpm_perf_arm_pmu_legacy mtk_swpm_dbg_common_v1_legacy mtk_vow nfc_i2c perf_helper pidmap rps_perf"
MODS=${@:-$ALL}

module_dir() { case $1 in
  mtk_slbc) echo "$1/drivers/misc/mediatek/slbc" ;;
  mtk_smi_dbg) echo "$1/drivers/misc/mediatek/smi" ;;
  mtk_ssc|mtk_ssc_dbg_v2) echo "$1/drivers/misc/mediatek/ssc" ;;
  mtk_swpm_legacy|mtk_swpm_perf_arm_pmu_legacy|mtk_swpm_dbg_common_v1_legacy) echo "$1/drivers/misc/mediatek/swpm_legacy_v2" ;;
  mtk_vow) echo "$1/drivers/misc/mediatek/vow" ;;
  nfc_i2c) echo "$1/drivers/misc/mediatek/nfc/nxp-nfc" ;;
  perf_helper) echo "$1/drivers/misc/perfhelper" ;;
  pidmap) echo "$1/drivers/misc/mediatek/pidmap" ;;
  rps_perf) echo "$1/drivers/misc/mediatek/rps" ;;
esac; }

src_subtree() { case $1 in
  mtk_slbc) echo drivers/misc/mediatek/slbc ;;
  mtk_smi_dbg) echo drivers/misc/mediatek/smi ;;
  mtk_ssc|mtk_ssc_dbg_v2) echo drivers/misc/mediatek/ssc ;;
  mtk_swpm_legacy|mtk_swpm_perf_arm_pmu_legacy|mtk_swpm_dbg_common_v1_legacy) echo drivers/misc/mediatek/swpm_legacy_v2 ;;
  mtk_vow) echo drivers/misc/mediatek/vow ;;
  nfc_i2c) echo drivers/misc/mediatek/nfc/nxp-nfc ;;
  perf_helper) echo drivers/misc/perfhelper ;;
  pidmap) echo drivers/misc/mediatek/pidmap ;;
  rps_perf) echo drivers/misc/mediatek/rps ;;
esac; }

stock_dir() { case $1 in
  mtk_ssc|mtk_ssc_dbg_v2|mtk_swpm_legacy|mtk_swpm_dbg_common_v1_legacy|mtk_vow|nfc_i2c|perf_helper|rps_perf) echo "$STOCK_DLKM" ;;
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

declare -A KO=( [mtk_slbc]=mtk_slbc [mtk_smi_dbg]=mtk-smi-dbg [mtk_ssc]=mtk-ssc [mtk_ssc_dbg_v2]=mtk-ssc-dbg-v2 [mtk_swpm_legacy]=mtk-swpm-legacy [mtk_swpm_perf_arm_pmu_legacy]=mtk-swpm-perf-arm-pmu-legacy [mtk_swpm_dbg_common_v1_legacy]=mtk-swpm-dbg-common-v1-legacy [mtk_vow]=mtk-vow [nfc_i2c]=nfc_i2c [perf_helper]=perf_helper [pidmap]=pidmap [rps_perf]=rps_perf )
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

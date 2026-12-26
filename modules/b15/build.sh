#!/bin/bash
# B15 sub-batch 1 (4 modules, other, all vendor_ramdisk):
#   pinctrl_mtk_v2 (pinctrl-mtk-v2.ko, drivers/pinctrl/mediatek,
#     3 objects: mtk-eint.o, pinctrl-mtk-common-v2.o, pinctrl-paris.o, dep —),
#   pinctrl_mt6789 (pinctrl-mt6789.ko, dep pinctrl-mtk-v2),
#   pinctrl_mtk_common_v2_debug (pinctrl-mtk-common-v2_debug.ko,
#     dep pinctrl-mtk-v2),
#   reset_ti_syscon (reset-ti-syscon.ko, dep —).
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
echo "=== $(date '+%F %T') b15 sub1 build"
OUT=${OUT:-/mnt/ssd/kernel-src/out}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
MKM=${MKM:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_modules}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/stock305/stock.symvers.all}
STOCK_RAMDISK=${STOCK_RAMDISK:-/mnt/ssd/kernel-src/stock-vramdisk}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
TOOLS=${TOOLS:-$HERE/../tools}
VERIFY=${VERIFY:-/home/ramdll/projects/emerald-build/tools/kernel-mod/verify_mod.py}
export PATH=/home/ramdll/lineage/prebuilts/clang/host/linux-x86/clang-r547379/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export B15=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="pinctrl_mtk_v2 pinctrl_mt6789 pinctrl_mtk_common_v2_debug reset_ti_syscon"
MODS=${@:-$ALL}

module_dir() { case $1 in
  pinctrl_mtk_v2|pinctrl_mt6789|pinctrl_mtk_common_v2_debug) echo "$1/MTK_kernel_device_modules/drivers/pinctrl/mediatek" ;;
  reset_ti_syscon) echo "reset_ti_syscon/MTK_kernel_device_modules/drivers/reset" ;;
esac; }

stock_dir() { case $1 in
  pinctrl_mtk_v2|pinctrl_mt6789|pinctrl_mtk_common_v2_debug|reset_ti_syscon) echo "$STOCK_RAMDISK" ;;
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

  for m in $ALL; do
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
declare -A KO=( [pinctrl_mtk_v2]=pinctrl-mtk-v2 [pinctrl_mt6789]=pinctrl-mt6789 [pinctrl_mtk_common_v2_debug]=pinctrl-mtk-common-v2_debug [reset_ti_syscon]=reset-ti-syscon )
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

#!/bin/bash
# B16 (4 modules, other, all source):
#   system_heap (system_heap.ko, vendor_ramdisk, dep —; MTK variant of source,
#     5 objects: mtk-deferred-free-helper.o mtk_cache_pool.o
#     mtk_dmabuf_monitor.o mtk_page_pool.o mtk_system_heap.o),
#   teeperf (teeperf.ko, vendor_ramdisk, dep —; main.o user.o),
#   timer_mediatek (timer-mediatek.ko, vendor_ramdisk, dep —; MTK variant of
#     source, 1 object timer-mediatek.o),
#   xiaomi_spi_tee (xiaomi_spi_tee.ko, vendor_dlkm, dep
#     mtk_disp_notify,spi-mt65xx; fp_driver.o fp_netlink.o fp_platform.o,
#     -DCONFIG_FP_MTK_PLATFORM).
# Build from the sources in src/, patch exported CRCs to the stock 305 values,
# reorder modinfo depends to stock, strip debug info and verify each .ko.
# Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b16/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b16-build).
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b16-build}
mkdir -p "$B"
LOG=${LOG:-$B/build-$(date +%Y%m%d).log}
exec > >(tee "$LOG") 2>&1
echo "=== $(date '+%F %T') b16 build"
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
export B16=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="system_heap teeperf timer_mediatek xiaomi_spi_tee"
MK_ALL="$ALL"
MODS=${@:-$ALL}

module_dir() { case $1 in
  system_heap) echo "$1/MTK_kernel_device_modules/drivers/dma-buf/heaps" ;;
  teeperf) echo "$1/MTK_kernel_device_modules/drivers/tee/teeperf" ;;
  timer_mediatek) echo "$1/MTK_kernel_device_modules/drivers/clocksource" ;;
  xiaomi_spi_tee) echo "$1/MTK_kernel_device_modules/drivers/input/fingerprint/xiaomi_fp" ;;
esac; }

stock_dir() { case $1 in
  system_heap|teeperf|timer_mediatek) echo "$STOCK_RAMDISK" ;;
  xiaomi_spi_tee) echo "$STOCK_DLKM" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped" "$B/verify"; mkdir -p "$B/mods" "$B/stripped" "$B/verify"
  local d

  d=$B/mods/$(module_dir system_heap); mkdir -p "$d"
  cp "$MD/drivers/dma-buf/heaps/"{mtk-deferred-free-helper.c,mtk-deferred-free-helper.h,mtk_cache_pool.c,mtk_dmabuf_monitor.c,mtk_dmabuf_events.h,mtk_page_pool.c,mtk_page_pool.h,mtk_heap.h,mtk_heap_priv.h,mtk_system_heap.c} "$d/"

  d=$B/mods/$(module_dir teeperf); mkdir -p "$d"
  cp "$MD/drivers/tee/teeperf/"{main.c,user.c,user.h} "$d/"

  d=$B/mods/$(module_dir timer_mediatek); mkdir -p "$d"
  cp "$MD/drivers/clocksource/"{timer-mediatek.c,timer-mediatek-trace.h} "$d/"

  d=$B/mods/$(module_dir xiaomi_spi_tee); mkdir -p "$d"
  cp "$MD/drivers/input/fingerprint/xiaomi_fp/"{fp_driver.c,fp_driver.h,fp_netlink.c,fp_platform.c} "$d/"
  cp "$MD/drivers/input/fingerprint/fp_power_ctrl/fp_power_ctrl.h" "$d/"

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
# matches but the order differs.
declare -A KO=( [system_heap]=system_heap [teeperf]=teeperf [timer_mediatek]=timer-mediatek [xiaomi_spi_tee]=xiaomi_spi_tee )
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

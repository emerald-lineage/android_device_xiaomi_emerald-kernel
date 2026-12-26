#!/bin/bash
# B11 core sub-batch 1 (5 of 12): zsmalloc, zram, cfg80211, rfkill, arm_dsu_pmu.
# B11 core sub-batch 2 (5 of 12): 8250_mtk, pmsr, sec, uload_ind, vdec_fmt.
# B11 core sub-batch 3 (2 of 12): vip_engine, widevine_driver.
# Build from the sources in src/, patch exported CRCs to the stock 305 values,
# reorder modinfo depends to stock (vip_engine: rewrite depends string explicitly),
# strip debug info and verify each .ko.
# Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b11_core/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b11-core-build):
#   vendor_ramdisk: zsmalloc, zram (depends zsmalloc), arm_dsu_pmu (also vendor_dlkm),
#                   8250_mtk (depends mtk-uart-apdma,irq-dbg), sec (also vendor_dlkm)
#   vendor_dlkm:    cfg80211 (depends rfkill), rfkill, arm_dsu_pmu (stock .ko identical
#                   in stock-vramdisk and stock-dlkm, built/verified once),
#                   pmsr (depends tinysys-scmi), sec (stock .ko identical in both
#                   sections, built/verified once), uload_ind (depends load_track),
#                   vdec_fmt (vdec-fmt.ko, depends mtk-smi-dbg,mtk-cmdq-drv-ext,
#                   iommu_debug,mtk-icc-core),
#                   vip_engine (depends scheduler,cpufreq_sugov_ext,mtk_core_ctl,
#                   task_turbo,mtk_fpsgo_v8,mtk_sbe), widevine_driver (depends mtk_sec_heap)
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b11-core-build}
mkdir -p "$B"
LOG=${LOG:-$B/build-$(date +%Y%m%d).log}
exec > >(tee "$LOG") 2>&1
echo "=== $(date '+%F %T') b11_core build"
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
export B11=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
XOS=$SRC/Xiaomi_Kernel_OpenSource
ALL="zsmalloc zram cfg80211 rfkill arm_dsu_pmu 8250_mtk pmsr sec uload_ind vdec_fmt vip_engine widevine_driver"
MODS=${@:-$ALL}

module_dir() { case $1 in
  zsmalloc) echo "$1/mm" ;;
  zram) echo "$1/drivers/misc/mediatek/zram" ;;
  cfg80211) echo "$1/net/wireless" ;;
  rfkill) echo "$1/net/rfkill" ;;
  arm_dsu_pmu) echo "$1/drivers/perf" ;;
  8250_mtk) echo "$1/drivers/tty/serial/8250" ;;
  pmsr) echo "$1/drivers/misc/mediatek/pmsr" ;;
  sec) echo "$1/drivers/misc/mediatek/masp/asfv3" ;;
  uload_ind) echo "$1/drivers/misc/mediatek/performance/uload_ind" ;;
  vdec_fmt) echo "$1/drivers/misc/mediatek/vdec_fmt" ;;
  vip_engine) echo "$1/drivers/misc/mediatek/task_turbo" ;;
  widevine_driver) echo "$1/drivers/misc/mediatek/widevine_drm" ;;
esac; }

src_subtree() { case $1 in
  8250_mtk) echo drivers/tty/serial/8250 ;;
  pmsr) echo drivers/misc/mediatek/pmsr ;;
  sec) echo drivers/misc/mediatek/masp/asfv3 ;;
  uload_ind) echo drivers/misc/mediatek/performance/uload_ind ;;
  vdec_fmt) echo drivers/misc/mediatek/vdec_fmt ;;
  vip_engine) echo drivers/misc/mediatek/task_turbo ;;
  widevine_driver) echo drivers/misc/mediatek/widevine_drm ;;
esac; }

stock_dir() { case $1 in
  zsmalloc|zram|arm_dsu_pmu|8250_mtk|sec) echo "$STOCK_RAMDISK" ;;
  cfg80211|rfkill|pmsr|uload_ind|vdec_fmt|vip_engine|widevine_driver) echo "$STOCK_DLKM" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped" "$B/verify"; mkdir -p "$B/mods" "$B/stripped" "$B/verify"
  local d

  d=$B/mods/$(module_dir zsmalloc); mkdir -p "$d"
  cp "$MD/mm/zsmalloc.c" "$d/"

  d=$B/mods/$(module_dir zram); mkdir -p "$d"
  cp "$MD/drivers/misc/mediatek/zram/"{zram_drv.c,zram_drv.h,zcomp.c,zcomp.h} "$d/"

  d=$B/mods/$(module_dir cfg80211); mkdir -p "$d/certs"
  cp "$XOS/net/wireless/"*.c "$XOS/net/wireless/"*.h "$d/"
  cp "$XOS/net/wireless/certs/"*.hex "$d/certs/"

  d=$B/mods/$(module_dir rfkill); mkdir -p "$d"
  cp "$XOS/net/rfkill/"{core.c,rfkill.h} "$d/"

  d=$B/mods/$(module_dir arm_dsu_pmu); mkdir -p "$d"
  cp "$XOS/drivers/perf/arm_dsu_pmu.c" "$d/"

  for m in 8250_mtk pmsr sec uload_ind vdec_fmt vip_engine widevine_driver; do
    d=$B/mods/$(module_dir $m); mkdir -p "$d"
    cp -a "$MD/$(src_subtree $m)/." "$d/"
  done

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

# Rewrite modinfo 'depends' to the stock module's string even when the length differs.
# Needed by vip_engine: stock.symvers marks fbt/eara as provided by mtk_fpsgo_v3, while
# the stock .ko says depends ...mtk_fpsgo_v8,mtk_sbe (imports/CRCs are identical). The
# string is rewritten via llvm-objcopy --update-section .modinfo so the ELF section
# size/offsets stay consistent.
patch_depends_explicit() {
  local ko=$1 stock=$2 want tmp
  want=$(python3 - "$stock" <<'PY'
import sys
data = open(sys.argv[1], 'rb').read()
if data.count(b'depends=') != 1:
    raise SystemExit(f"{sys.argv[1]}: expected one 'depends='")
i = data.index(b'depends=') + len(b'depends=')
j = data.index(b'\0', i)
sys.stdout.write(data[i:j].decode())
PY
)
  [ -n "$want" ] || { echo "  depends: empty stock string"; return 1; }
  tmp=$(mktemp -d)
  llvm-objcopy --dump-section ".modinfo=$tmp/modinfo" "$ko"
  python3 - "$tmp/modinfo" "$want" <<'PY'
import sys
path, want = sys.argv[1], sys.argv[2].encode()
data = open(path, 'rb').read()
if data.count(b'depends=') != 1:
    raise SystemExit(f"{path}: expected one 'depends='")
i = data.index(b'depends=') + len(b'depends=')
j = data.index(b'\0', i)
cur = data[i:j]
if cur != want:
    print(f"  depends rewrite: {cur.decode()} -> {want.decode()}")
    data = data[:i] + want + data[j:]
    open(path, 'wb').write(data)
else:
    print(f"  depends explicit ok: {want.decode()}")
PY
  llvm-objcopy --update-section ".modinfo=$tmp/modinfo" "$ko"
  rm -rf "$tmp"
}

declare -A KO=( [zsmalloc]=zsmalloc [zram]=zram [cfg80211]=cfg80211 [rfkill]=rfkill [arm_dsu_pmu]=arm_dsu_pmu [8250_mtk]=8250_mtk [pmsr]=pmsr [sec]=sec [uload_ind]=uload_ind [vdec_fmt]=vdec-fmt [vip_engine]=vip_engine [widevine_driver]=widevine_driver )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  stock=$(stock_dir $m)/$n.ko
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  python3 "$HERE/patch_depends_to_stock.py" "$ko" "$stock"
  if [ "$m" = vip_engine ]; then patch_depends_explicit "$ko" "$stock"; fi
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

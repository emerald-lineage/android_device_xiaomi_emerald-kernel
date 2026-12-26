#!/bin/bash
# B10 mtk-misc (12 modules total): build from the sources in src/, patch exported
# CRCs to the stock 305 values, strip debug info and verify each .ko.
# Batch 1 (5 of 12): rt4831a_drv, scp, sensorhub, simtray, sspm_v3.
# Batch 2 added (5 of 12): sub2af, subaf, tinysys_scmi, touch_boost, trusted_mem.
# Batch 3 added (2 of 12): tms_device_modules, trace_mmstat.
# Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b10_misc/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b10-misc-build):
#   vendor_ramdisk: rt4831a_drv, tinysys-scmi
#   vendor_dlkm: scp, sensorhub, simtray, sspm_v3, sub2af, subaf, touch_boost, trusted_mem,
#                tms_device_modules, trace_mmstat
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b10-misc-build}
mkdir -p "$B"
LOG=${LOG:-$B/build-$(date +%Y%m%d).log}
exec > >(tee "$LOG") 2>&1
echo "=== $(date '+%F %T') b10_misc build"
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
export B10=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="rt4831a_drv scp sensorhub simtray sspm_v3 sub2af subaf tinysys_scmi touch_boost trusted_mem tms_device_modules trace_mmstat"
MODS=${@:-$ALL}

module_dir() { case $1 in
  rt4831a_drv) echo "$1/drivers/misc/mediatek/gate_ic" ;;
  scp) echo "$1/drivers/misc/mediatek/scp" ;;
  sensorhub) echo "$1/drivers/misc/mediatek/sensor/2.0/sensorhub" ;;
  simtray) echo "$1/drivers/misc/mediatek/simtray" ;;
  sspm_v3) echo "$1/drivers/misc/mediatek/sspm/v3" ;;
  sub2af) echo "$1/drivers/misc/mediatek/lens/vcm/proprietary/sub2" ;;
  subaf) echo "$1/drivers/misc/mediatek/lens/vcm/proprietary/sub" ;;
  tinysys_scmi) echo "$1/drivers/misc/mediatek/tinysys_scmi" ;;
  touch_boost) echo "$1/drivers/misc/mediatek/performance/touch_boost" ;;
  trusted_mem) echo "$1/drivers/misc/mediatek/trusted_mem" ;;
  tms_device_modules) echo "$1/drivers/misc/mediatek/nfc/tmsdrv" ;;
  trace_mmstat) echo "$1/drivers/misc/mediatek/mmstat" ;;
esac; }

src_subtree() { case $1 in
  rt4831a_drv) echo drivers/misc/mediatek/gate_ic ;;
  scp) echo drivers/misc/mediatek/scp ;;
  sensorhub) echo drivers/misc/mediatek/sensor/2.0/sensorhub ;;
  simtray) echo drivers/misc/mediatek/simtray ;;
  sspm_v3) echo drivers/misc/mediatek/sspm/v3 ;;
  sub2af) echo drivers/misc/mediatek/lens/vcm/proprietary/sub2 ;;
  subaf) echo drivers/misc/mediatek/lens/vcm/proprietary/sub ;;
  tinysys_scmi) echo drivers/misc/mediatek/tinysys_scmi ;;
  touch_boost) echo drivers/misc/mediatek/performance/touch_boost ;;
  trusted_mem) echo drivers/misc/mediatek/trusted_mem ;;
  tms_device_modules) echo drivers/misc/mediatek/nfc/tmsdrv ;;
  trace_mmstat) echo drivers/misc/mediatek/mmstat ;;
esac; }

stock_dir() { case $1 in
  rt4831a_drv|tinysys_scmi) echo "$STOCK_RAMDISK" ;;
  *) echo "$STOCK_DLKM" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped" "$B/verify"; mkdir -p "$B/mods" "$B/stripped" "$B/verify"
  # trusted_mem: in stock 305 the .ko depends on mcDrvModule-ffa, while the module
  # actually shipped (vendor_ramdisk/mcDrvModule.ko, name=mcDrvModule) exports the
  # same teec_* symbols/CRCs (stock.symvers.all attributes them to mcDrvModule).
  # Stock trusted_mem.ko was built against the kleaf target mcDrvModule-ffa (ko_deps
  # of tmem_ffa), so its modinfo depends carries the target name (artifact, as with
  # mtk-mm-monitor-controller in B08). modpost takes the provider name from
  # Module.symvers -> retarget those lines in a per-build copy used only for
  # trusted_mem; CRCs/symbols are unchanged and the runtime provider stays
  # mcDrvModule.ko (loaded earlier from vendor_ramdisk).
  if [ "${GKI122:-0}" != 1 ]; then python3 - "$SYMVERS" "$B/trusted_mem.symvers" <<'PY'
import sys
src, dst = sys.argv[1], sys.argv[2]
n = 0
out = []
for line in open(src):
    f = line.rstrip('\n').split('\t')
    if len(f) >= 3 and f[2] == 'mcDrvModule':
        f[2] = 'mcDrvModule-ffa'
        n += 1
    out.append('\t'.join(f))
if n == 0:
    sys.exit(f"no mcDrvModule lines in {src}")
open(dst, 'w').write('\n'.join(out) + '\n')
print(f"symvers: {n} mcDrvModule symbols retargeted mcDrvModule -> mcDrvModule-ffa ({dst})")
PY
  fi
  for m in $ALL; do
    local d=$B/mods/$(module_dir $m)
    mkdir -p "$d"
    cp -a "$MD/$(src_subtree $m)/." "$d/"
    cp "$HERE/mk/$m.mk" "$d/Makefile"
  done
}

build_one() {
  local m=$1 M=$B/mods/$(module_dir $1)
  local sv=$SYMVERS
  [ "$m" = trusted_mem ] && [ "${GKI122:-0}" != 1 ] && sv=$B/trusted_mem.symvers
  echo "=== $m"
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$M" \
    DEVICE_MODULES_PATH="$DMP" MTK_PLATFORM=mt6789 DMP="$DMP" MKM="$MKM" \
    KBUILD_EXTRA_SYMBOLS="$sv" NOSTDINC_FLAGS="-nostdinc -I$DMP/include" clean >/dev/null 2>&1 || true
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$M" \
    DEVICE_MODULES_PATH="$DMP" MTK_PLATFORM=mt6789 DMP="$DMP" MKM="$MKM" \
    KBUILD_EXTRA_SYMBOLS="$sv" NOSTDINC_FLAGS="-nostdinc -I$DMP/include" modules -j4
}

prepare
for m in $MODS; do build_one "$m"; done

declare -A KO=( [rt4831a_drv]=rt4831a_drv [scp]=scp [sensorhub]=sensorhub [simtray]=simtray [sspm_v3]=sspm_v3 [sub2af]=sub2af [subaf]=subaf [tinysys_scmi]=tinysys-scmi [touch_boost]=touch_boost [trusted_mem]=trusted_mem [tms_device_modules]=tms_device_modules [trace_mmstat]=trace_mmstat )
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

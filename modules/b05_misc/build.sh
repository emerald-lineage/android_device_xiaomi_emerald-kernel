#!/bin/bash
# B05 mtk-misc (12 modules, wave of 3 batches): build from the sources in src/,
# patch exported CRCs to the stock 305 values and strip debug info.
# Batch 2 added: load_track, log_store, main2af, main3af, mainaf.
# Batch 3 added: mcupm, mdp_drv_mt6789.
# Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b05_misc/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b05-misc-build):
#   vendor_ramdisk: hqsys_pcba, hqsysfs, irq-dbg, log_store
#   vendor_dlkm: iorap2, lm3643, load_track, main2af, main3af, mainaf,
#     mcupm, mdp_drv_mt6789
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b05-misc-build}
mkdir -p "$B"
LOG=${LOG:-$B/build-$(date +%Y%m%d).log}
exec > >(tee "$LOG") 2>&1
echo "=== $(date '+%F %T') b05_misc build"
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
export B05=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="hqsys_pcba hqsysfs iorap2 irq_dbg lm3643 load_track log_store main2af main3af mainaf mcupm mdp_drv_mt6789"
MODS=${@:-$ALL}

module_dir() { case $1 in
  hqsys_pcba|hqsysfs) echo "$1/drivers/misc/hqsysfs" ;;
  iorap2) echo "iorap2/drivers/misc/xiaomi/iorap2" ;;
  irq_dbg) echo "irq_dbg/drivers/misc/mediatek/sda" ;;
  lm3643) echo "lm3643/drivers/misc/mediatek/flashlight/v4l2" ;;
  load_track) echo "load_track/drivers/misc/mediatek/performance/load_track" ;;
  log_store) echo "log_store/drivers/misc/mediatek/log_store" ;;
  main2af) echo "main2af/drivers/misc/mediatek/lens/vcm/proprietary/main2" ;;
  main3af) echo "main3af/drivers/misc/mediatek/lens/vcm/proprietary/main3" ;;
  mainaf) echo "mainaf/drivers/misc/mediatek/lens/vcm/proprietary/main" ;;
  mcupm) echo "mcupm/drivers/misc/mediatek/mcupm" ;;
  mdp_drv_mt6789) echo "mdp_drv_mt6789/drivers/misc/mediatek/mdp" ;;
esac; }

src_subtree() { case $1 in
  hqsys_pcba|hqsysfs) echo drivers/misc/hqsysfs ;;
  iorap2) echo drivers/misc/xiaomi/iorap2 ;;
  irq_dbg) echo drivers/misc/mediatek/sda ;;
  lm3643) echo drivers/misc/mediatek/flashlight/v4l2 ;;
  load_track) echo drivers/misc/mediatek/performance/load_track ;;
  log_store) echo drivers/misc/mediatek/log_store ;;
  main2af) echo drivers/misc/mediatek/lens/vcm/proprietary/main2 ;;
  main3af) echo drivers/misc/mediatek/lens/vcm/proprietary/main3 ;;
  mainaf) echo drivers/misc/mediatek/lens/vcm/proprietary/main ;;
  mcupm) echo drivers/misc/mediatek/mcupm ;;
  mdp_drv_mt6789) echo drivers/misc/mediatek/mdp ;;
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

declare -A KO=( [hqsys_pcba]=hqsys_pcba [hqsysfs]=hqsysfs [iorap2]=iorap2 [irq_dbg]=irq-dbg [lm3643]=lm3643 [load_track]=load_track [log_store]=log_store [main2af]=main2af [main3af]=main3af [mainaf]=mainaf [mcupm]=mcupm [mdp_drv_mt6789]=mdp_drv_mt6789 )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  case $m in
    hqsys_pcba|hqsysfs|irq_dbg|log_store) stock=$STOCK_RAMDISK/$n.ko ;;
    *) stock=$STOCK_DLKM/$n.ko ;;
  esac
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
  case $m in
    hqsys_pcba|hqsysfs|irq_dbg|log_store) vstock=$STOCK_RAMDISK/$n.ko ;;
    *) vstock=$STOCK_DLKM/$n.ko ;;
  esac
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

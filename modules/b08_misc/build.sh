#!/bin/bash
# B08 mtk-misc (12 modules total): build from the sources in src/, patch exported
# CRCs to the stock 305 values, strip debug info and verify each .ko.
# Batch 1 (5 of 12): mtk_lpm_plat_v1_legacy, mtk_md_power_throttling, mtk_mdpm,
#   mtk_mm_monitor_controller, mtk_mmdebug_vcp_stub.
# Batch 2 (5 of 12): mtk_mmdvfs_debug, mtk_mmdvfs_ftrace, mtk_printk_ctrl,
#   mtk_pwm, mtk_qos.
# Batch 3 (2 of 12): mtk_pbm, mtk_perf_common.
# Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b08_misc/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b08-misc-build):
#   vendor_dlkm: mtk-lpm-plat-v1-legacy (module mtk_lpm_plat_v1_legacy),
#     mtk_md_power_throttling, mtk_mdpm, mtk-pwm (module mtk_pwm), mtk_qos,
#     mtk_pbm, mtk_perf_common
#   vendor_ramdisk: mtk-mm-monitor-controller (module mtk_mm_monitor_controller),
#     mtk-mmdebug-vcp-stub (module mtk_mmdebug_vcp_stub), mtk-mmdvfs-debug
#     (module mtk_mmdvfs_debug), mtk-mmdvfs-ftrace (module mtk_mmdvfs_ftrace),
#     mtk_printk_ctrl
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b08-misc-build}
mkdir -p "$B"
LOG=${LOG:-$B/build-$(date +%Y%m%d).log}
exec > >(tee "$LOG") 2>&1
echo "=== $(date '+%F %T') b08_misc build"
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
export B08=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
ALL="mtk_lpm_plat_v1_legacy mtk_md_power_throttling mtk_mdpm mtk_mm_monitor_controller mtk_mmdebug_vcp_stub mtk_mmdvfs_debug mtk_mmdvfs_ftrace mtk_printk_ctrl mtk_pwm mtk_qos mtk_pbm mtk_perf_common"
MODS=${@:-$ALL}

module_dir() { case $1 in
  mtk_lpm_plat_v1_legacy) echo "$1/drivers/misc/mediatek/lpm_legacy" ;;
  mtk_md_power_throttling) echo "$1/drivers/misc/mediatek/power_throttling" ;;
  mtk_mdpm) echo "$1/drivers/misc/mediatek/mdpm" ;;
  mtk_mm_monitor_controller) echo "$1/drivers/misc/mediatek/mm_monitor" ;;
  mtk_mmdebug_vcp_stub) echo "$1/drivers/misc/mediatek/mmdebug" ;;
  mtk_mmdvfs_debug|mtk_mmdvfs_ftrace) echo "$1/drivers/misc/mediatek/mmdvfs" ;;
  mtk_printk_ctrl) echo "$1/drivers/misc/mediatek/mtprintk" ;;
  mtk_pwm) echo "$1/drivers/misc/mediatek/pwm" ;;
  mtk_qos) echo "$1/drivers/misc/mediatek/qos" ;;
  mtk_pbm) echo "$1/drivers/misc/mediatek/pbm" ;;
  mtk_perf_common) echo "$1/drivers/misc/mediatek/perf_common" ;;
esac; }

src_subtree() { case $1 in
  mtk_lpm_plat_v1_legacy) echo drivers/misc/mediatek/lpm_legacy ;;
  mtk_md_power_throttling) echo drivers/misc/mediatek/power_throttling ;;
  mtk_mdpm) echo drivers/misc/mediatek/mdpm ;;
  mtk_mm_monitor_controller) echo drivers/misc/mediatek/mm_monitor ;;
  mtk_mmdebug_vcp_stub) echo drivers/misc/mediatek/mmdebug ;;
  mtk_mmdvfs_debug|mtk_mmdvfs_ftrace) echo drivers/misc/mediatek/mmdvfs ;;
  mtk_printk_ctrl) echo drivers/misc/mediatek/mtprintk ;;
  mtk_pwm) echo drivers/misc/mediatek/pwm ;;
  mtk_qos) echo drivers/misc/mediatek/qos ;;
  mtk_pbm) echo drivers/misc/mediatek/pbm ;;
  mtk_perf_common) echo drivers/misc/mediatek/perf_common ;;
esac; }

stock_dir() { case $1 in
  mtk_lpm_plat_v1_legacy|mtk_md_power_throttling|mtk_mdpm|mtk_pwm|mtk_qos|mtk_pbm|mtk_perf_common) echo "$STOCK_DLKM" ;;
  *) echo "$STOCK_RAMDISK" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped" "$B/verify"; mkdir -p "$B/mods" "$B/stripped" "$B/verify"
  # mtk_mm_monitor_controller: in stock 305 the .ko depends on
  # mm-monitor-platform-mt6993, while stock.symvers.all of the device attributes the
  # shared platform symbols (get_mmmc_subsys_max, get_freq_from_mux_id, ...) to
  # mm-monitor-platform-mt6789 (the platform module actually shipped in vendor_boot).
  # The source has no CONFIG for the platform module (all mm-monitor-platform-*.c
  # export the same symbols); modpost takes the module name from Module.symvers, so
  # retarget those lines in a per-build copy used only for this module.
  if [ "${GKI122:-0}" != 1 ]; then python3 - "$SYMVERS" "$B/mtk-mm-monitor-controller.symvers" <<'PY'
import sys
src, dst = sys.argv[1], sys.argv[2]
n = 0
out = []
for line in open(src):
    f = line.rstrip('\n').split('\t')
    if len(f) >= 3 and f[2] == 'mm-monitor-platform-mt6789':
        f[2] = 'mm-monitor-platform-mt6993'
        n += 1
    out.append('\t'.join(f))
if n == 0:
    sys.exit(f"no mm-monitor-platform-mt6789 lines in {src}")
open(dst, 'w').write('\n'.join(out) + '\n')
print(f"symvers: {n} mm-monitor-platform symbols retargeted mt6789 -> mt6993 ({dst})")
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
  [ "$m" = mtk_mm_monitor_controller ] && [ "${GKI122:-0}" != 1 ] && sv=$B/mtk-mm-monitor-controller.symvers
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

declare -A KO=( [mtk_lpm_plat_v1_legacy]=mtk-lpm-plat-v1-legacy [mtk_md_power_throttling]=mtk_md_power_throttling [mtk_mdpm]=mtk_mdpm [mtk_mm_monitor_controller]=mtk-mm-monitor-controller [mtk_mmdebug_vcp_stub]=mtk-mmdebug-vcp-stub [mtk_mmdvfs_debug]=mtk-mmdvfs-debug [mtk_mmdvfs_ftrace]=mtk-mmdvfs-ftrace [mtk_printk_ctrl]=mtk_printk_ctrl [mtk_pwm]=mtk-pwm [mtk_qos]=mtk_qos [mtk_pbm]=mtk_pbm [mtk_perf_common]=mtk_perf_common )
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

#!/bin/bash
# B12 other (группа other, 12 модулей):
#   sub-batch 1 (5 modules): libarc4, binder_prio, mi_wmark, i2c_mt65xx,
#     mediatek_cpufreq_hw (built, 5/5 OK);
#   sub-batch 2 (4 modules): emi, emi_mpu, haptic, fshaptic_o (built,
#     2 OK + 2 RISK; see prep-sub2.md);
#   sub-batch 3 (3 modules): mcDrvModule, mitee, mi_memory (prepared,
#     not built yet; see prep-sub3.md).
# Build from the sources in src/, patch exported CRCs to the stock 305 values,
# reorder modinfo depends to stock, strip debug info and verify each .ko.
# Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b12_other/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b12-other-build):
#   sub1 vendor_dlkm:    libarc4 (libarc4.ko, dep —), binder_prio (binder_prio.ko,
#                        dep —), mi_wmark (mi_wmark.ko, dep —)
#   sub1 vendor_ramdisk: i2c_mt65xx (i2c-mt65xx.ko, dep pinctrl-mtk-common-v2_debug),
#                        mediatek_cpufreq_hw (mediatek-cpufreq-hw.ko, dep —)
#   sub2 vendor_ramdisk: emi (emi.ko, dep emi-mpu), emi_mpu (emi-mpu.ko, dep aee_aed),
#                        haptic (haptic.ko, stock dep miev), fshaptic_o (fshaptic_o.ko,
#                        stock dep miev)
#   sub3 vendor_ramdisk: mcDrvModule (mcDrvModule.ko, dep —), mitee (mitee.ko, dep —),
#                        mi_memory (mi_memory.ko, dep ufs-mediatek-mod)
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b12-other-build}
mkdir -p "$B"
LOG=${LOG:-$B/build-$(date +%Y%m%d).log}
exec > >(tee "$LOG") 2>&1
echo "=== $(date '+%F %T') b12_other sub1+sub2+sub3 build"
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
export B12=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
XOS=$SRC/Xiaomi_Kernel_OpenSource
MD_MC=$SRC/mcDrvModule/MTK_kernel_device_modules
MD_MT=$SRC/mitee/MTK_kernel_device_modules
SRC_MAL=$SRC/mi_memory/MiCode_malachite
ALL="libarc4 binder_prio mi_wmark i2c_mt65xx mediatek_cpufreq_hw emi emi_mpu haptic fshaptic_o mcDrvModule mitee mi_memory"
MODS=${@:-$ALL}

module_dir() { case $1 in
  libarc4) echo "libarc4/Xiaomi_Kernel_OpenSource/lib/crypto" ;;
  binder_prio) echo "binder_prio/MTK_kernel_device_modules/drivers/staging/binder_prio" ;;
  mi_wmark) echo "mi_wmark/MTK_kernel_device_modules/drivers/staging/mi_wmark" ;;
  i2c_mt65xx) echo "i2c_mt65xx/MTK_kernel_device_modules/drivers/i2c/busses" ;;
  mediatek_cpufreq_hw) echo "mediatek_cpufreq_hw/MTK_kernel_device_modules/drivers/cpufreq" ;;
  emi) echo "emi/MTK_kernel_device_modules/drivers/memory/mediatek/emi_legacy/emi_legacy_v2" ;;
  emi_mpu) echo "emi_mpu/MTK_kernel_device_modules/drivers/memory/mediatek/emi_legacy/emi_legacy_v2" ;;
  haptic) echo "haptic/MTK_kernel_device_modules/drivers/input/haptic_86224" ;;
  fshaptic_o) echo "fshaptic_o/MTK_kernel_device_modules/drivers/input/fs3xxx_haptic_31" ;;
  mcDrvModule) echo "mcDrvModule/MTK_kernel_device_modules/drivers/tee/gud/700/MobiCoreDriver" ;;
  mitee) echo "mitee/MTK_kernel_device_modules/drivers/tee/mitee" ;;
  mi_memory) echo "mi_memory/MiCode_malachite/drivers/misc/xiaomi/mi_memory" ;;
esac; }

stock_dir() { case $1 in
  libarc4|binder_prio|mi_wmark) echo "$STOCK_DLKM" ;;
  i2c_mt65xx|mediatek_cpufreq_hw) echo "$STOCK_RAMDISK" ;;
  emi|emi_mpu|haptic|fshaptic_o) echo "$STOCK_RAMDISK" ;;
  mcDrvModule|mitee|mi_memory) echo "$STOCK_RAMDISK" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped" "$B/verify"; mkdir -p "$B/mods" "$B/stripped" "$B/verify"
  local d

  d=$B/mods/$(module_dir libarc4); mkdir -p "$d"
  cp "$XOS/lib/crypto/arc4.c" "$d/"

  d=$B/mods/$(module_dir binder_prio); mkdir -p "$d"
  cp "$MD/drivers/staging/binder_prio/binder_prio.c" "$d/"

  d=$B/mods/$(module_dir mi_wmark); mkdir -p "$d"
  cp "$MD/drivers/staging/mi_wmark/"{mi_wmark.c,mi_wmark.h} "$d/"

  d=$B/mods/$(module_dir i2c_mt65xx); mkdir -p "$d"
  cp "$MD/drivers/i2c/busses/i2c-mt65xx.c" "$d/"

  d=$B/mods/$(module_dir mediatek_cpufreq_hw); mkdir -p "$d"
  cp "$MD/drivers/cpufreq/"{mediatek-cpufreq-hw_main.c,mediatek-cpufreq-hw_fdvfs.c,mediatek-cpufreq-hw_fdvfs.h} "$d/"

  d=$B/mods/$(module_dir emi); mkdir -p "$d"
  cp "$MD/drivers/memory/mediatek/emi_legacy/emi_legacy_v2/"{emi-cen.c,emi-isu.c,emi-dbg.c} "$d/"

  d=$B/mods/$(module_dir emi_mpu); mkdir -p "$d"
  cp "$MD/drivers/memory/mediatek/emi_legacy/emi_legacy_v2/mtk-emi-mpu.c" \
     "$MD/drivers/memory/mediatek/emi_mpu.h" "$d/"

  d=$B/mods/$(module_dir haptic); mkdir -p "$d"
  cp "$MD/drivers/input/haptic_86224/"{aw_haptic.c,aw8622x.c,aw8624.c,haptic.h,aw8622x.h,aw8622x_reg.h,aw8624.h,aw8624_reg.h,aw8624_params.h,aw8624_config.h} "$d/"

  d=$B/mods/$(module_dir fshaptic_o); mkdir -p "$d"
  cp "$MD/drivers/input/fs3xxx_haptic_31/"{fshaptic.c,fshaptic3001.c,fshaptic.h,fshaptic3001.h,fshaptic3001_reg.h} "$d/"

  d=$B/mods/$(module_dir mcDrvModule); mkdir -p "$d/mci" "$d/public/GP"
  cp "$MD_MC/drivers/tee/gud/700/MobiCoreDriver/"*.c "$MD_MC/drivers/tee/gud/700/MobiCoreDriver/"*.h "$d/"
  cp "$MD_MC/drivers/tee/gud/700/MobiCoreDriver/mci/"*.h "$d/mci/"
  cp "$MD_MC/drivers/tee/gud/700/MobiCoreDriver/public/"*.h "$d/public/"
  cp "$MD_MC/drivers/tee/gud/700/MobiCoreDriver/public/GP/"*.h "$d/public/GP/"

  d=$B/mods/$(module_dir mitee); mkdir -p "$d/src/tee" "$d/include/tee"
  cp "$MD_MT/drivers/tee/mitee/src/"*.c "$d/src/"
  cp "$MD_MT/drivers/tee/mitee/src/tee/"*.c "$d/src/tee/"
  cp "$MD_MT/drivers/tee/mitee/include/"*.h "$d/include/"
  cp "$MD_MT/drivers/tee/mitee/include/tee/"*.h "$d/include/tee/"

  d=$B/mods/$(module_dir mi_memory); mkdir -p "$d"
  cp "$SRC_MAL/drivers/misc/xiaomi/mi_memory/"{mi_memory_sysfs.c,mi_memory_sysfs.h,dram_info.c,dram_info.h,ufs_info.c,ufs_info.h} "$d/"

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

declare -A KO=( [libarc4]=libarc4 [binder_prio]=binder_prio [mi_wmark]=mi_wmark [i2c_mt65xx]=i2c-mt65xx [mediatek_cpufreq_hw]=mediatek-cpufreq-hw [emi]=emi [emi_mpu]=emi-mpu [haptic]=haptic [fshaptic_o]=fshaptic_o [mcDrvModule]=mcDrvModule [mitee]=mitee [mi_memory]=mi_memory )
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

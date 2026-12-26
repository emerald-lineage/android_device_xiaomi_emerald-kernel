#!/bin/bash
# B14 sub-batch 1 (5 modules, other):
#   mtk_wdt (watchdog), nvmem_mt635x_efuse (nvmem), nvmem_mtk_devinfo (nvmem),
#   phy_mtk_tphy (phy/mediatek), mtk_uart_apdma (dma/mediatek).
# B14 sub-batch 2 (5 modules, other):
#   mtk_smi (memory, vendor_ramdisk),
#   mtk_vcodec_common (media/platform/mtk-vcodec, vendor_dlkm),
#   mtk_vcodec_sys_api (media/platform/mtk-vcodec, vendor_dlkm),
#   perf_common_v (MTK_kernel_modules/perf_common_cus, vendor_dlkm),
#   mtk_vcu (media/platform/mtk-vcu, vendor_dlkm).
# B14 sub-batch 3 (2 modules, other):
#   mtk_vcodec_dec (media/platform/mtk-vcodec, vendor_dlkm),
#   mtk_vcodec_enc (media/platform/mtk-vcodec, vendor_dlkm).
# Default (no args) builds sub-batch 3 only; the other 10 modules stay
# available when passed as arguments (all 12 mk files/sources are prepared).
# Build from the sources in src/, patch exported CRCs to the stock 305 values,
# reorder modinfo depends to stock, strip debug info and verify each .ko.
# Run inside the protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/b14/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b14-build).
# Sub-batch 2:
#   mtk_smi (mtk-smi.ko, vendor_ramdisk, dep aee_aed,clk-common)
#   mtk_vcodec_common (mtk-vcodec-common.ko, vendor_dlkm, dep —)
#   mtk_vcodec_sys_api (mtk-vcodec-sys-api.ko, vendor_dlkm,
#     dep mtk-vcodec-common,vip_engine)
#   perf_common_v (perf_common_v.ko, vendor_dlkm, dep mtk_perf_common)
#   mtk_vcu (mtk-vcu.ko, vendor_dlkm,
#     dep aee_aed,mtk-vcodec-common,mtk-cmdq-drv-ext,cmdq-sec-drv,iommu_gz,mtk_sec_heap)
# Sub-batch 3:
#   mtk_vcodec_dec (mtk-vcodec-dec.ko, vendor_dlkm,
#     dep mtk-vcodec-common,iommu_gz,system_heap,mtk_sec_heap,mtk-smi-dbg,
#     iommu_debug,mtk_slbc,thermal_interface,mtk-icc-core)
#   mtk_vcodec_enc (mtk-vcodec-enc.ko, vendor_dlkm,
#     dep mtk-vcodec-common,iommu_gz,system_heap,mtk_sec_heap,mtk_slbc,
#     mtk-smi,mtk-smi-dbg,iommu_debug,thermal_interface,mtk-icc-core)
# Sub-batches 1-2 (pass names as args):
#   mtk_wdt (mtk_wdt.ko, vendor_ramdisk, dep —)
#   nvmem_mt635x_efuse (nvmem-mt635x-efuse.ko, modinfo name nvmem_mt635x_efuse, dep —)
#   nvmem_mtk_devinfo (nvmem_mtk-devinfo.ko, modinfo name nvmem_mtk_devinfo, dep —)
#   phy_mtk_tphy (phy-mtk-tphy.ko, vendor_ramdisk, dep —)
#   mtk_uart_apdma (mtk-uart-apdma.ko, vendor_ramdisk, dep irq-dbg)
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b14-build}
mkdir -p "$B"
LOG=${LOG:-$B/build-$(date +%Y%m%d).log}
exec > >(tee "$LOG") 2>&1
echo "=== $(date '+%F %T') b14 sub1 build"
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
export B14=$HERE DMP MKM DEVICE_MODULES_PATH=$DMP

MD=$SRC/MTK_kernel_device_modules
MKMSRC=$SRC/MTK_kernel_modules
ALL="mtk_vcodec_dec mtk_vcodec_enc"
OLD_ALL="mtk_smi mtk_vcodec_common mtk_vcodec_sys_api perf_common_v mtk_vcu mtk_wdt nvmem_mt635x_efuse nvmem_mtk_devinfo phy_mtk_tphy mtk_uart_apdma"
MK_ALL="$ALL $OLD_ALL"
MODS=${@:-$ALL}

module_dir() { case $1 in
  mtk_wdt) echo "mtk_wdt/MTK_kernel_device_modules/drivers/watchdog" ;;
  nvmem_mt635x_efuse) echo "nvmem_mt635x_efuse/MTK_kernel_device_modules/drivers/nvmem" ;;
  nvmem_mtk_devinfo) echo "nvmem_mtk_devinfo/MTK_kernel_device_modules/drivers/nvmem" ;;
  phy_mtk_tphy) echo "phy_mtk_tphy/MTK_kernel_device_modules/drivers/phy/mediatek" ;;
  mtk_uart_apdma) echo "mtk_uart_apdma/MTK_kernel_device_modules/drivers/dma/mediatek" ;;
  mtk_smi) echo "mtk_smi/MTK_kernel_device_modules/drivers/memory" ;;
  mtk_vcodec_common) echo "mtk_vcodec_common/MTK_kernel_device_modules/drivers/media/platform/mtk-vcodec" ;;
  mtk_vcodec_sys_api) echo "mtk_vcodec_sys_api/MTK_kernel_device_modules/drivers/media/platform/mtk-vcodec" ;;
  mtk_vcodec_dec) echo "mtk_vcodec_dec/MTK_kernel_device_modules/drivers/media/platform/mtk-vcodec" ;;
  mtk_vcodec_enc) echo "mtk_vcodec_enc/MTK_kernel_device_modules/drivers/media/platform/mtk-vcodec" ;;
  perf_common_v) echo "perf_common_v/MTK_kernel_modules/perf_common_cus" ;;
  mtk_vcu) echo "mtk_vcu/MTK_kernel_device_modules/drivers/media/platform/mtk-vcu" ;;
esac; }

stock_dir() { case $1 in
  mtk_wdt|nvmem_mt635x_efuse|nvmem_mtk_devinfo|phy_mtk_tphy|mtk_uart_apdma) echo "$STOCK_RAMDISK" ;;
  mtk_smi) echo "$STOCK_RAMDISK" ;;
  mtk_vcodec_common|mtk_vcodec_sys_api|mtk_vcodec_dec|mtk_vcodec_enc|perf_common_v|mtk_vcu) echo "$STOCK_DLKM" ;;
esac; }

prepare() {
  rm -rf "$B/mods" "$B/stripped" "$B/verify"; mkdir -p "$B/mods" "$B/stripped" "$B/verify"
  local d

  d=$B/mods/$(module_dir mtk_wdt); mkdir -p "$d"
  cp "$MD/drivers/watchdog/mtk_wdt.c" "$d/"

  d=$B/mods/$(module_dir nvmem_mt635x_efuse); mkdir -p "$d"
  cp "$MD/drivers/nvmem/mt635x-efuse.c" "$d/"

  d=$B/mods/$(module_dir nvmem_mtk_devinfo); mkdir -p "$d"
  cp "$MD/drivers/nvmem/mtk-devinfo.c" "$d/"

  d=$B/mods/$(module_dir phy_mtk_tphy); mkdir -p "$d"
  cp "$MD/drivers/phy/mediatek/"{phy-mtk-tphy.c,phy-mtk-io.h} "$d/"

  d=$B/mods/$(module_dir mtk_uart_apdma); mkdir -p "$d"
  cp "$MD/drivers/dma/mediatek/mtk-uart-apdma.c" "$d/"

  d=$B/mods/$(module_dir mtk_smi); mkdir -p "$d"
  cp "$MD/drivers/memory/mtk-smi.c" "$d/"

  d=$B/mods/$(module_dir mtk_vcodec_common); mkdir -p "$d"
  cp "$MD/drivers/media/platform/mtk-vcodec/"{mtk_vcodec_util.c,mtk_vcodec_util_api.c,mtk_vcodec_intr.c,mtk_vcodec_fence.c} "$d/"
  cp "$MD/drivers/media/platform/mtk-vcodec/"*.h "$d/"

  d=$B/mods/$(module_dir mtk_vcodec_sys_api); mkdir -p "$d"
  cp "$MD/drivers/media/platform/mtk-vcodec/"{mtk_vcodec_sys_api.c,mtk_vcodec_sys_api.h,mtk_vcodec_util_api.h} "$d/"

  d=$B/mods/$(module_dir mtk_vcodec_dec); mkdir -p "$d/vdec" "$d/vdvfs_vqos"
  cp "$MD/drivers/media/platform/mtk-vcodec/"{mtk_vcodec_dec_drv.c,mtk_vcodec_dec.c,mtk_vcodec_dec_pm.c,mtk_vcodec_dec_slc.c,vdec_drv_if.c} "$d/"
  cp "$MD/drivers/media/platform/mtk-vcodec/vdec/"{vdec_common_if.c,vdec_vcu_if.c} "$d/vdec/"
  cp "$MD/drivers/media/platform/mtk-vcodec/vdvfs_vqos/"{mtk_vcodec_dec_pm_plat.c,vcodec_dvfs.c} "$d/vdvfs_vqos/"
  cp "$MD/drivers/media/platform/mtk-vcodec/"*.h "$d/"

  d=$B/mods/$(module_dir mtk_vcodec_enc); mkdir -p "$d/venc" "$d/vdvfs_vqos"
  cp "$MD/drivers/media/platform/mtk-vcodec/"{mtk_vcodec_enc_drv.c,mtk_vcodec_enc.c,mtk_vcodec_enc_pm.c,venc_drv_if.c} "$d/"
  cp "$MD/drivers/media/platform/mtk-vcodec/venc/"{venc_common_if.c,venc_vcu_if.c} "$d/venc/"
  cp "$MD/drivers/media/platform/mtk-vcodec/vdvfs_vqos/"{mtk_vcodec_enc_pm_plat.c,vcodec_dvfs.c} "$d/vdvfs_vqos/"
  cp "$MD/drivers/media/platform/mtk-vcodec/"*.h "$d/"

  d=$B/mods/$(module_dir mtk_vcu); mkdir -p "$d"
  cp "$MD/drivers/media/platform/mtk-vcu/"{mtk_vcu.c,mtk_vcodec_mem.c,mtk_vcu.h,mtk_vcodec_mem.h} "$d/"

  d=$B/mods/$(module_dir perf_common_v); mkdir -p "$d"
  cp "$MKMSRC/perf_common_cus/"{perf_common_main.c,perf_common_ko.h,perf_common_api.h,perf_common_api_cfi_only.o_shipped,perf_common_hook_cfi_only.o_shipped,.perf_common_api_cfi_only.o.cmd_shipped,.perf_common_hook_cfi_only.o.cmd_shipped} "$d/"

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

# Rewrite modinfo 'depends' to the stock module's string even when the length differs
# not needed for B14 sub-batch 1: none of the 5 modules has an unmatched depends token.

declare -A KO=( [mtk_wdt]=mtk_wdt [nvmem_mt635x_efuse]=nvmem-mt635x-efuse [nvmem_mtk_devinfo]=nvmem_mtk-devinfo [phy_mtk_tphy]=phy-mtk-tphy [mtk_uart_apdma]=mtk-uart-apdma [mtk_smi]=mtk-smi [mtk_vcodec_common]=mtk-vcodec-common [mtk_vcodec_sys_api]=mtk-vcodec-sys-api [mtk_vcodec_dec]=mtk-vcodec-dec [mtk_vcodec_enc]=mtk-vcodec-enc [perf_common_v]=perf_common_v [mtk_vcu]=mtk-vcu )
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

#!/bin/bash
# B03 (audio, 12 modules): build from the sources in src/ (tanzanite 6.12 + emerald510
# awinic), apply the stock-305 patches, patch exported CRCs to the stock values and strip.
# Run inside the memory-protected unit:
#
#   systemd-run --user --unit=emerald-kernel-mod --wait --collect --pipe \
#     -p OOMScoreAdjust=800 -p MemoryHigh=11G -p OOMPolicy=continue -p Nice=10 \
#     bash /home/ramdll/lineage/device/xiaomi/emerald-kernel/modules/audio_b03/build.sh
#
# Outputs build/stripped/*.ko (default BUILD=/mnt/ssd/kernel-src/b03-build):
#   vendor_dlkm: 11 modules (all except mtk-afe-external.ko)
#   vendor_ramdisk: mtk-afe-external.ko
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$HERE/src
B=${BUILD:-/mnt/ssd/kernel-src/b03-build}
OUT=${OUT:-/mnt/ssd/kernel-src/out-122-rel}
DMP=${DMP:-/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules}
SYMVERS=${SYMVERS:-/mnt/ssd/kernel-src/out-122-rel/ext-modules.symvers}
STOCK_RAMDISK=${STOCK_RAMDISK:-/mnt/ssd/kernel-src/stock-vramdisk}
STOCK_DLKM=${STOCK_DLKM:-/mnt/ssd/kernel-src/stock-dlkm/lib/modules}
TOOLS=${TOOLS:-$HERE/../tools}
export PATH=/mnt/ssd/kernel-src/clang-r536225/bin:/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin:$PATH
export KBUILD_GENDWARFKSYMS_STABLE=1
export GKI122=1
export AUDIO_B03=$HERE DMP DEVICE_MODULES_PATH=$DMP

CODECS=$SRC/MTK_kernel_device_modules/sound/soc/codecs
MEDIA=$SRC/MTK_kernel_device_modules/sound/soc/mediatek
AWINIC=$SRC/emerald510/kernel/sound/soc/codecs/awinic

link() { ln -sfn "$1" "$2"; }
module_dir() { case $1 in
  mt6789_mt6366) echo mt6789_mt6366/sound/soc/mediatek/mt6789 ;;
  mtk_afe_external) echo mtk_afe_external/sound/soc/mediatek/common ;;
  mtk_btcvsd) echo mtk_btcvsd/sound/soc/mediatek/common ;;
  mtk_scp_audiocommon) echo mtk_scp_audiocommon/sound/soc/mediatek/audio_scp ;;
  mtk_scp_ultra) echo mtk_scp_ultra/sound/soc/mediatek/ultrasound/ultra_common ;;
  mtk_scp_vow) echo mtk_scp_vow/sound/soc/mediatek/vow ;;
  mtk_sp_spk_amp) echo mtk_sp_spk_amp/sound/soc/mediatek/common ;;
  richtek_spm_cls) echo richtek_spm_cls/sound/soc/codecs/richtek ;;
  snd_soc_audiodsp_common) echo snd_soc_audiodsp_common/sound/soc/mediatek/audio_dsp ;;
  snd_soc_aw87xxx) echo snd_soc_aw87xxx/sound/soc/codecs/awinic ;;
  snd_soc_mt6366) echo snd_soc_mt6366/sound/soc/codecs ;;
  snd_soc_mt6789_afe) echo snd_soc_mt6789_afe/sound/soc/mediatek/mt6789 ;;
esac; }
apply_patch() { patch -s --no-backup-if-mismatch "$1" < "$HERE/patches/$2"; }

prepare() {
  rm -rf "$B/mods" "$B/stripped"; mkdir -p "$B/mods" "$B/stripped"
  # mt6789_mt6366
  local d=$B/mods/mt6789_mt6366/sound/soc/mediatek/mt6789
  mkdir -p "$d"; cp -a "$MEDIA/mt6789/." "$d/"
  apply_patch "$d/mt6789-mt6366.c" 0002-mt6789-mt6366-stock305.patch
  link "$MEDIA/common" "$B/mods/mt6789_mt6366/sound/soc/mediatek/common"
  link "$CODECS" "$B/mods/mt6789_mt6366/sound/soc/codecs"
  # common-based modules
  for m in mtk_afe_external mtk_btcvsd mtk_sp_spk_amp; do
    d=$B/mods/$m/sound/soc/mediatek/common; mkdir -p "$d" "$B/mods/$m/sound/soc/mediatek"
    cp "$MEDIA/common/"*.h "$d/"
    link "$MEDIA/audio_dsp" "$B/mods/$m/sound/soc/mediatek/audio_dsp"
    link "$MEDIA/audio_scp" "$B/mods/$m/sound/soc/mediatek/audio_scp"
    link "$MEDIA/ultrasound" "$B/mods/$m/sound/soc/mediatek/ultrasound"
    link "$CODECS" "$B/mods/$m/sound/soc/codecs"
  done
  cp "$MEDIA/common/mtk-afe-external.c" "$B/mods/mtk_afe_external/sound/soc/mediatek/common/"
  cp "$MEDIA/common/mtk-btcvsd.c" "$B/mods/mtk_btcvsd/sound/soc/mediatek/common/"
  cp "$MEDIA/common/mtk-sp-spk-amp.c" "$B/mods/mtk_sp_spk_amp/sound/soc/mediatek/common/"
  # mtk_scp_audiocommon
  d=$B/mods/mtk_scp_audiocommon/sound/soc/mediatek/audio_scp; mkdir -p "$d"; cp -a "$MEDIA/audio_scp/." "$d/"
  link "$MEDIA/common" "$B/mods/mtk_scp_audiocommon/sound/soc/mediatek/common"
  # mtk_scp_ultra
  d=$B/mods/mtk_scp_ultra/sound/soc/mediatek/ultrasound/ultra_common; mkdir -p "$d"; cp -a "$MEDIA/ultrasound/ultra_common/." "$d/"
  link "$MEDIA/ultrasound/ultra_scp" "$B/mods/mtk_scp_ultra/sound/soc/mediatek/ultrasound/ultra_scp"
  link "$MEDIA/common" "$B/mods/mtk_scp_ultra/sound/soc/mediatek/common"
  # mtk_scp_vow
  d=$B/mods/mtk_scp_vow/sound/soc/mediatek/vow; mkdir -p "$d"; cp -a "$MEDIA/vow/." "$d/"
  link "$MEDIA/common" "$B/mods/mtk_scp_vow/sound/soc/mediatek/common"
  # richtek_spm_cls
  d=$B/mods/richtek_spm_cls/sound/soc/codecs/richtek; mkdir -p "$d" "$B/mods/richtek_spm_cls/sound/soc/mediatek"
  cp "$CODECS/richtek/richtek_spm_cls.c" "$CODECS/richtek/richtek_spm_cls.h" "$d/"
  link "$MEDIA/common" "$B/mods/richtek_spm_cls/sound/soc/mediatek/common"
  link "$MEDIA/audio_dsp" "$B/mods/richtek_spm_cls/sound/soc/mediatek/audio_dsp"
  # snd_soc_audiodsp_common
  d=$B/mods/snd_soc_audiodsp_common/sound/soc/mediatek/audio_dsp; mkdir -p "$d"; cp -a "$MEDIA/audio_dsp/." "$d/"
  rm -f "$d/mtk-soc-offload-common.c" "$d/mtk-dsp-platform-driver-auto.c"
  link "$MEDIA/common" "$B/mods/snd_soc_audiodsp_common/sound/soc/mediatek/common"
  # snd_soc_aw87xxx (emerald510 + 6.12 adaptation patch)
  d=$B/mods/snd_soc_aw87xxx/sound/soc/codecs/awinic; mkdir -p "$d"; cp -a "$AWINIC/." "$d/"
  apply_patch "$d/aw87xxx.c" 0003-snd-soc-aw87xxx-6.12-adapt.patch
  # snd_soc_mt6366
  d=$B/mods/snd_soc_mt6366/sound/soc/codecs; mkdir -p "$d"
  cp "$CODECS/mt6358.c" "$CODECS/mt6358.h" "$CODECS/mt6358-accdet.h" "$d/"
  apply_patch "$d/mt6358.c" 0001-snd-soc-mt6366-stock305.patch
  link "$CODECS/awinic" "$d/awinic"
  # snd_soc_mt6789_afe
  d=$B/mods/snd_soc_mt6789_afe/sound/soc/mediatek/mt6789; mkdir -p "$d"
  cp "$MEDIA/mt6789/"*.c "$MEDIA/mt6789/"*.h "$d/"; rm -f "$d/mt6789-mt6366.c"
  link "$MEDIA/common" "$B/mods/snd_soc_mt6789_afe/sound/soc/mediatek/common"
  link "$MEDIA/ultrasound" "$B/mods/snd_soc_mt6789_afe/sound/soc/mediatek/ultrasound"
  link "$MEDIA/audio_scp" "$B/mods/snd_soc_mt6789_afe/sound/soc/mediatek/audio_scp"
  link "$CODECS" "$B/mods/snd_soc_mt6789_afe/sound/soc/codecs"
  # per-module Makefile from mk/
  for m in mt6789_mt6366 mtk_afe_external mtk_btcvsd mtk_scp_audiocommon mtk_scp_ultra \
           mtk_scp_vow mtk_sp_spk_amp richtek_spm_cls snd_soc_audiodsp_common \
           snd_soc_aw87xxx snd_soc_mt6366 snd_soc_mt6789_afe; do
    cp "$HERE/mk/$m.mk" "$B/mods/$(module_dir $m)/Makefile"
  done
}

build_one() {
  local m=$1 M=$B/mods/$(module_dir $1)
  echo "=== $m"
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$M" \
    DEVICE_MODULES_PATH="$DMP" MTK_PLATFORM=mt6789 DMP="$DMP" \
    KBUILD_EXTRA_SYMBOLS="$SYMVERS" NOSTDINC_FLAGS="-nostdinc -I$DMP/include" clean >/dev/null 2>&1 || true
  make -C "$OUT" ARCH=arm64 LLVM=1 HOSTCC=gcc HOSTLD=ld M="$M" \
    DEVICE_MODULES_PATH="$DMP" MTK_PLATFORM=mt6789 DMP="$DMP" \
    KBUILD_EXTRA_SYMBOLS="$SYMVERS" NOSTDINC_FLAGS="-nostdinc -I$DMP/include" modules -j4
}

prepare
MODS=${@:-mtk_afe_external mtk_btcvsd mtk_sp_spk_amp mtk_scp_ultra mtk_scp_vow mtk_scp_audiocommon richtek_spm_cls snd_soc_aw87xxx snd_soc_mt6366 snd_soc_audiodsp_common snd_soc_mt6789_afe mt6789_mt6366}
for m in $MODS; do build_one "$m"; done

# Patch exported CRCs to stock values and strip debug info.
declare -A KO=( [mt6789_mt6366]=mt6789-mt6366 [mtk_afe_external]=mtk-afe-external [mtk_btcvsd]=mtk-btcvsd \
  [mtk_scp_audiocommon]=mtk-scp-audiocommon [mtk_scp_ultra]=mtk-scp-ultra [mtk_scp_vow]=mtk-scp-vow \
  [mtk_sp_spk_amp]=mtk-sp-spk-amp [richtek_spm_cls]=richtek_spm_cls \
  [snd_soc_audiodsp_common]=snd-soc-audiodsp-common [snd_soc_aw87xxx]=snd-soc-aw87xxx \
  [snd_soc_mt6366]=snd-soc-mt6366 [snd_soc_mt6789_afe]=snd-soc-mt6789-afe )
for m in $MODS; do
  n=${KO[$m]}; ko=$B/mods/$(module_dir $m)/$n.ko
  if [ "$n" = mtk-afe-external ]; then stock=$STOCK_RAMDISK/$n.ko; else stock=$STOCK_DLKM/$n.ko; fi
  python3 "$TOOLS/patch_exports_to_stock.py" "$ko" "$stock"
  cp "$ko" "$B/stripped/$n.ko"
  llvm-strip --strip-debug "$B/stripped/$n.ko"
done
echo BUILD_OK

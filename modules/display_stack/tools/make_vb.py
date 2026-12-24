#!/usr/bin/env python3
"""Build test vendor_boot with source-built n6-41/n6-42 panel modules.

Base: release 2.27 vendor_boot.img (identical to installed vendor_boot_a on phone).
Replaces only lib/modules/panel-n6-{41,42}*.ko inside vendor_ramdisk00 (newc cpio,
recompressed lz4 -l -12 --favor-decSpeed with the prebuilt lz4 that reproduces the
release stream byte-for-byte). DTB, bootconfig, recovery fragment (vendor_ramdisk01)
untouched; AVB hash footer recomputed with avbtool 1.4.0 (same salt/props/flags).
"""
import os, struct, subprocess, sys, shutil, tempfile, shlex

BASE_VB = '/mnt/hdd/emerald-release/emerald-lineage-24.0-2.27/images/vendor_boot.img'
MODS = {
    'lib/modules/mediatek_drm_v1.ko': '/mnt/ssd/kernel-src/display-stack/stripped/mediatek_drm_v1.ko',
    'lib/modules/mtk_panel_ext.ko': '/mnt/ssd/kernel-src/display-stack/stripped/mtk_panel_ext.ko',
    'lib/modules/mtk_disp_notify.ko': '/mnt/ssd/kernel-src/display-stack/stripped/mtk_disp_notify.ko',
    'lib/modules/leds-mtk-disp.ko': '/mnt/ssd/kernel-src/display-stack/stripped/leds-mtk-disp.ko',
    'lib/modules/leds-mtk-pwm.ko': '/mnt/ssd/kernel-src/display-stack/stripped/leds-mtk-pwm.ko',
    'lib/modules/pwm-mtk-disp.ko': '/mnt/ssd/kernel-src/display-stack/stripped/pwm-mtk-disp.ko',
    'lib/modules/clk-mt6789-disp_dsc.ko': '/mnt/ssd/kernel-src/display-stack/stripped/clk-mt6789-disp_dsc.ko',
    'lib/modules/dbgtop-drm.ko': '/mnt/ssd/kernel-src/display-stack/stripped/dbgtop-drm.ko',
    'lib/modules/drm_display_helper.ko': '/mnt/ssd/kernel-src/display-stack/stripped/drm_display_helper.ko',
    'lib/modules/panel-n6-41-02-0b-dsc-vdo.ko': '/mnt/ssd/kernel-src/display-stack/stripped/panel-n6-41-02-0b-dsc-vdo.ko',
    'lib/modules/panel-n6-42-0d-0a-dsc-vdo.ko': '/mnt/ssd/kernel-src/display-stack/stripped/panel-n6-42-0d-0a-dsc-vdo.ko',
    'lib/modules/panel-alpha-jdi-nt36672e-cphy-vdo.ko': '/mnt/ssd/kernel-src/display-stack/stripped/panel-alpha-jdi-nt36672e-cphy-vdo.ko',
    'lib/modules/panel-alpha-jdi-nt36672e-vdo-120hz-hfp.ko': '/mnt/ssd/kernel-src/display-stack/stripped/panel-alpha-jdi-nt36672e-vdo-120hz-hfp.ko',
    'lib/modules/panel-nt37801-cmd-fhd-10bit.ko': '/mnt/ssd/kernel-src/display-stack/stripped/panel-nt37801-cmd-fhd-10bit.ko',
    'lib/modules/panel-samsung-s68fc01-vdo-aod.ko': '/mnt/ssd/kernel-src/display-stack/stripped/panel-samsung-s68fc01-vdo-aod.ko',
    'lib/modules/panel-tianma-r66451-cmd-120hz.ko': '/mnt/ssd/kernel-src/display-stack/stripped/panel-tianma-r66451-cmd-120hz.ko',
    'lib/modules/panel-truly-td4330-cmd.ko': '/mnt/ssd/kernel-src/display-stack/stripped/panel-truly-td4330-cmd.ko',
}
OUTDIR = '/mnt/ssd/kernel-src/display-stack-image'
WORK = os.path.join(OUTDIR, 'work')
OUT = os.path.join(OUTDIR, 'vendor_boot-display.img')
LZ4 = '/home/ramdll/lineage/prebuilts/kernel-build-tools/linux-x86/bin/lz4'
SALT = 'a2e97899e923dbe28f4e966a64d8d211bec97aa0c95665767b20ff1bf2cedf28'
FP = 'Redmi/lineage_emerald/emerald:17/CP2A.260605.016/eng.root:userdebug/release-keys'
MBK = '/usr/bin/mkbootimg'
UNPACK = '/usr/bin/unpack_bootimg'
AVB = '/usr/bin/avbtool'

def parse_cpio(raw):
    off = 0; ents = []
    while True:
        assert raw[off:off+6] == b'070701', hex(off)
        hdr = raw[off:off+110]
        fields = [int(hdr[6+8*i:6+8*(i+1)], 16) for i in range(13)]
        fsize = fields[6]; namesize = fields[11]
        name = raw[off+110:off+110+namesize-1].decode()
        hdrlen = 110 + namesize
        doff = off + ((hdrlen + 3) // 4) * 4
        data = raw[doff:doff+fsize]
        end = doff + ((fsize + 3) // 4) * 4
        ents.append({'off': off, 'hdr': hdr, 'name': name, 'fsize': fsize,
                     'data': data, 'next': end, 'hdrblock': raw[off:doff]})
        if name == 'TRAILER!!!':
            break
        off = end
    return ents

def patch_header_fsize(hdr, size):
    b = bytearray(hdr)
    b[6+8*6:6+8*7] = b'%08x' % size
    return bytes(b)

def main():
    os.makedirs(WORK, exist_ok=True)
    base = os.path.join(WORK, 'base.img')
    shutil.copyfile(BASE_VB, base)
    for f in ('dtb', 'bootconfig', 'vendor_ramdisk00', 'vendor_ramdisk01'):
        p = os.path.join(WORK, f)
        if os.path.exists(p): os.remove(p)
    subprocess.run([UNPACK, '--boot_img', base, '--out', WORK], check=True,
                   stdout=subprocess.DEVNULL)
    cpio = os.path.join(WORK, 'ramdisk00.cpio')
    subprocess.run(['/usr/bin/lz4', '-d', '-f', os.path.join(WORK, 'vendor_ramdisk00'), cpio],
                   check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    raw = open(cpio, 'rb').read()
    ents = parse_cpio(raw)
    assert ents[-1]['name'] == 'TRAILER!!!'
    total = len(raw)
    seen = set()
    out = bytearray()
    for e in ents:
        name = e['name']
        if name in MODS:
            data = open(MODS[name], 'rb').read()
            hdrblock = patch_header_fsize(e['hdr'], len(data)) + e['hdrblock'][110:]
            out += hdrblock
            out += data
            out += b'\0' * ((4 - (len(data) % 4)) % 4)
            seen.add(name)
        else:
            # copy header+name+pad and data+pad verbatim
            out += raw[e['off']:e['next']]
    assert seen == set(MODS), seen
    # pad to original cpio size (multiple of 512), preserving trailing zero padding
    assert total % 512 == 0
    if len(out) > total: raise SystemExit('new cpio larger than original')
    out += b'\0' * (total - len(out))
    newcpio = os.path.join(WORK, 'ramdisk00-display.cpio')
    open(newcpio, 'wb').write(out)
    # verify
    ents2 = parse_cpio(bytes(out))
    assert [e['name'] for e in ents2] == [e['name'] for e in ents]
    for a, b in zip(ents, ents2):
        if a['name'] in MODS:
            assert b['data'] == open(MODS[a['name']], 'rb').read()
        else:
            assert a['data'] == b['data'], a['name']
    print('cpio entries', len(ents2), 'size', len(out), 'modules replaced:', sorted(seen))
    lz4out = os.path.join(WORK, 'vendor_ramdisk00-display.lz4')
    subprocess.run([LZ4, '-f', '-l', '-12', '--favor-decSpeed', newcpio, lz4out], check=True,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    # unpack args to rebuild
    args = subprocess.run([UNPACK, '--boot_img', base, '--out', WORK, '--format=mkbootimg'],
                          check=True, capture_output=True, text=True).stdout
    args = shlex.split(args)
    # replace vendor_ramdisk00 fragment path with new lz4 file
    args = [lz4out if os.path.abspath(a) == os.path.abspath(os.path.join(WORK, 'vendor_ramdisk00')) else a
            for a in args]
    img = os.path.join(WORK, 'vendor_boot-display-nofooter.img')
    if os.path.exists(img): os.remove(img)
    subprocess.run([MBK] + args + ['--vendor_boot', img], check=True)
    shutil.copyfile(img, OUT)
    subprocess.run([AVB, 'add_hash_footer', '--image', OUT,
                    '--partition_size', '67108864', '--partition_name', 'vendor_boot',
                    '--salt', SALT,
                    '--prop', 'com.android.build.vendor_boot.fingerprint:' + FP], check=True)
    print('image:', OUT, os.path.getsize(OUT))

if __name__ == '__main__':
    main()

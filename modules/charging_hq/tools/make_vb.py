#!/usr/bin/env python3
"""Build test vendor_boot with the 27 source-built charging modules (wave C).

Base: installed vendor_boot_a 66105e90... (2.27 + display stack P2 + B132).
Replaces the 27 charging modules inside lib/modules of vendor_ramdisk00 (newc cpio,
recompressed lz4 -l -12 --favor-decSpeed with the prebuilt lz4 that reproduces the
release stream byte-for-byte). DTB, bootconfig, recovery fragment (vendor_ramdisk01)
untouched; AVB hash footer recomputed with avbtool 1.4.0 (same salt/props/flags).
Modules are taken from device/xiaomi/emerald-kernel/vendor_ramdisk/.
"""
import os, struct, subprocess, sys, shutil, tempfile, shlex

BASE_VB = '/mnt/hdd/emerald-backups/chg-20261225/vendor_boot-current-installed.img'
HERE = os.path.dirname(os.path.abspath(__file__))
VENDOR_RAMDISK = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(HERE))), 'vendor_ramdisk')
MODULES = [
    'hq_adapter_class', 'hq_charger_class', 'hq_cp_class', 'hq_fg_class',
    'hq_led_class', 'hq_notify', 'hq_voter', 'xm_adapter_class',
    'bq28z610', 'hq_cp_policy', 'hq_pd_adapter', 'hq_qc_policy', 'main_chg',
    'mt6358_battery', 'mtk_battery_manager', 'mtk_chg_type_det', 'nu2115',
    'sc8541_charger', 'soft_bc12', 'subpmic_base', 'subpmic_charger',
    'subpmic_chargerpump', 'subpmic_cid', 'subpmic_nu', 'subpmic',
    'xm_chg_dfs', 'xm_pd_adapter',
]
MODS = {'lib/modules/%s.ko' % m: os.path.join(VENDOR_RAMDISK, '%s.ko' % m) for m in MODULES}
OUTDIR = '/mnt/ssd/kernel-src/chg-wave/image'
WORK = os.path.join(OUTDIR, 'work')
OUT = os.path.join(OUTDIR, 'vendor_boot-chg27.img')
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
    newcpio = os.path.join(WORK, 'ramdisk00-chg27.cpio')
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
    lz4out = os.path.join(WORK, 'vendor_ramdisk00-chg27.lz4')
    subprocess.run([LZ4, '-f', '-l', '-12', '--favor-decSpeed', newcpio, lz4out], check=True,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    # unpack args to rebuild
    args = subprocess.run([UNPACK, '--boot_img', base, '--out', WORK, '--format=mkbootimg'],
                          check=True, capture_output=True, text=True).stdout
    args = shlex.split(args)
    # replace vendor_ramdisk00 fragment path with new lz4 file
    args = [lz4out if os.path.abspath(a) == os.path.abspath(os.path.join(WORK, 'vendor_ramdisk00')) else a
            for a in args]
    img = os.path.join(WORK, 'vendor_boot-chg27-nofooter.img')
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

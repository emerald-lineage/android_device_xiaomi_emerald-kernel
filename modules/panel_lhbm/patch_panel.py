#!/usr/bin/env python3
"""Patch stock panel_n6_41/n6_42 vendor_ramdisk modules (B109, B115).

Symptom: waking the screen with the fingerprint reader sometimes leaves it black
while touch works.  lcm_setbacklight_cmdq(level=0) on screen-off overwrote
last_bl_level=0; on wake the mi_disp LHBM FOD thread runs panel_set_lhbm_fod()
before the backlight update and sends local_hbm_normal_off with brightness 0
(0x51 0x00 0x00), which wins over the following 0x51 <brightness> command.

Fix (B109): in lcm_setbacklight_cmdq do not overwrite last_bl_level with 0, so
panel_set_lhbm_fod uses the last non-zero brightness during the wake race.
(Both the normal and the lhbm_flag/calibration skip path share this store.)

Second bug (B115, n6-42 only): with last_bl_level > 326 panel_set_lhbm_fod
takes the lhbm_enter_1200nit_max branch, which never sends the 0x51 local-HBM
enable command, so the fingerprint area stays dark and the HAL fails with
GF_ERROR_PREPROCESS_FAILED.  Force the normal white branch (0x51 + full table)
for every brightness.

Usage: patch_panel.py <stock-modules-dir> <output-dir>
"""
import os
import struct
import sys

ORIG_SHA256 = {
    'panel-n6-41-02-0b-dsc-vdo.ko': 'da483dc928fd2cb7f5c66002b45f8bc12bf3da76115bf95610331342a6b8dbe8',
    'panel-n6-42-0d-0a-dsc-vdo.ko': 'dcab4fb5bd0ce4bc59ff5aca09d46343246d2cf43acca4e6ed5572e776f8d07d',
}
PATCHED_SHA256 = {
    'panel-n6-41-02-0b-dsc-vdo.ko': '5da6f9328bf17fb944d0a4743b3c28db6d31b8c05fbfd865ed4a18cd88b7b09b',
    'panel-n6-42-0d-0a-dsc-vdo.ko': '94e25232e24d8136c56177e2decee08153413268e61313ceb2db7a3a6c0f80a7',
}
# Symbol offsets in .text (from nm / llvm-objdump):
# S = lcm_setbacklight_cmdq success path (mov w0,wzr; str w19,[x24]; b epilogue)
#     S+12 is start of the skip/printk block; skip branches target S+12.
CONF = {
    'panel-n6-41-02-0b-dsc-vdo.ko': dict(S=0x1d14, EPI=0x1c6c, skip1=0x1cc4, skip2=0x1cd4),
    'panel-n6-42-0d-0a-dsc-vdo.ko': dict(S=0x1c20, EPI=0x1b78, skip1=0x1bd0, skip2=0x1be0,
                                       fod_branch=0x2b20, fod_else=0x2bf0),
}


def enc_b(pc, target):
    off = (target - pc) // 4
    assert -2**25 <= off < 2**25
    return 0x14000000 | (off & 0x03ffffff)


def enc_cbz_w(rt, pc, target):
    off = (target - pc) // 4
    assert 0 <= off < 2**19
    return 0x34000000 | ((off & 0x7ffff) << 5) | rt


def patch(path, out, name, expected_sha256):
    import hashlib
    data = bytearray(open(path, 'rb').read())
    sha = hashlib.sha256(data).hexdigest()
    assert sha == ORIG_SHA256[name], f'{name}: unexpected source sha256 {sha}'

    e_shoff, = struct.unpack_from('<Q', data, 0x28)
    e_shentsize, e_shnum, e_shstrndx = struct.unpack_from('<HHH', data, 0x3a)
    shstr_off, = struct.unpack_from('<Q', data, e_shoff + e_shstrndx * e_shentsize + 0x18)

    def sec(i):
        return struct.unpack_from('<IIQQQQIIQQ', data, e_shoff + i * e_shentsize)

    text_off = rela_off = rela_size = None
    for i in range(e_shnum):
        nm_off, = struct.unpack_from('<I', data, e_shoff + i * e_shentsize)
        end = data.index(b'\0', shstr_off + nm_off)
        nm = bytes(data[shstr_off + nm_off:end]).decode()
        if nm == '.text':
            s = sec(i)
            assert s[3] == 0
            text_off = s[4]
        elif nm == '.rela.text':
            s = sec(i)
            rela_off, rela_size = s[4], s[5]
    assert text_off is not None and rela_off is not None

    c = CONF[name]
    S, EPI, sk1, sk2 = c['S'], c['EPI'], c['skip1'], c['skip2']

    def get_insn(a):
        return struct.unpack_from('<I', data, text_off + a)[0]

    def put_insn(a, v):
        struct.pack_into('<I', data, text_off + a, v)

    assert get_insn(S) == 0x2a1f03e0         # mov w0, wzr
    assert get_insn(S + 4) == 0xb9000313     # str w19, [x24]
    assert get_insn(S + 8) in (0x17ffffd4, 0x17ffff73)  # b epilogue

    put_insn(S, enc_cbz_w(19, S, S + 8))     # cbz w19, S+8 (skip store if level==0)
    # S+4 str w19,[x24] unchanged (keeps its relocation)
    put_insn(S + 8, 0x2a1f03e0)              # mov w0, wzr
    put_insn(S + 12, enc_b(S + 12, EPI))     # b epilogue

    # Retarget the lhbm_flag/calibration skip branches from S+12 to S (-3 insns)
    v = get_insn(sk1)
    assert v == 0x370002e8, hex(v)          # tbnz w8,#0, skip
    imm14 = (v >> 5) & 0x3fff
    assert sk1 + imm14 * 4 == S + 12
    imm14 -= 3
    put_insn(sk1, (v & ~(0x3fff << 5)) | (imm14 << 5))

    v = get_insn(sk2)
    assert (v & 0xff00001f) == 0x54000000, hex(v)  # b.eq skip
    imm19 = (v >> 5) & 0x7ffff
    assert sk2 + imm19 * 4 == S + 12
    imm19 -= 3
    put_insn(sk2, (v & ~(0x7ffff << 5)) | (imm19 << 5))

    # The dropped skip-block string adrp at S+12 had a relocation: neutralize it.
    found = False
    for off in range(rela_off, rela_off + rela_size, 24):
        r_offset, r_info, _ = struct.unpack_from('<QQq', data, off)
        if r_offset == S + 12:
            sym = r_info >> 32
            rtype = r_info & 0xffffffff
            assert rtype in (0x112, 0x113), hex(rtype)
            struct.pack_into('<QQq', data, off, r_offset, sym << 32, 0)  # R_AARCH64_NONE
            found = True
    assert found

    if 'fod_branch' in c:
        br = c['fod_branch']
        assert get_insn(br) == 0x5400068b, hex(get_insn(br))  # b.lt fod_else (bl < 327)
        put_insn(br, enc_b(br, c['fod_else']))  # always take the 0x51 white branch

    out_sha = hashlib.sha256(data).hexdigest()
    assert out_sha == PATCHED_SHA256[name], f'{name}: unexpected output sha256 {out_sha}'
    open(out, 'wb').write(data)
    print(f'{name}: {sha[:12]} -> {out_sha[:12]} ({out})')


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    srcdir, outdir = sys.argv[1], sys.argv[2]
    os.makedirs(outdir, exist_ok=True)
    for name in CONF:
        patch(os.path.join(srcdir, name), os.path.join(outdir, name), name,
              ORIG_SHA256[name])

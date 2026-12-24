#!/usr/bin/env python3
# Test vendor_dlkm image = installed nometis (2.27) + source-built display dlkm modules
import hashlib, importlib.util, os, shutil, struct
SRC = '/home/ramdll/lineage/device/xiaomi/emerald/patch-images.py'
BASE = '/mnt/ssd/kernel-src/mod-kit/nometis-image/vendor_dlkm-nometis.img'
STR = '/mnt/ssd/kernel-src/display-stack/stripped'
OUT = '/mnt/ssd/kernel-src/display-stack-image'
spec = importlib.util.spec_from_file_location('patch_images', SRC)
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
def sha(p):
    h = hashlib.sha256(); h.update(open(p, 'rb').read()); return h.hexdigest()
os.makedirs(OUT, exist_ok=True)
shutil.copyfile(BASE, os.path.join(OUT, 'vendor_dlkm.img'))
open(os.path.join(OUT, 'images.sha256'), 'w').write(f"{sha(BASE)}  vendor_dlkm.img\n")
for f in ('images-patched.sha256',):
    p = os.path.join(OUT, f)
    if os.path.exists(p): os.remove(p)
_orig_replace = m.replace_file
def _replace_inline(image, path, content):
    inline = m.inline_data(image, path)
    if inline:
        pos, size = inline
        if pos < m.BLOCK: m.die(f"{path}: inline data in block 0")
        if len(content) > size: m.die(f"{path}: new inline content {len(content)} > old {size}")
        old = m.cat(image, path)
        with open(image, 'r+b') as f:
            f.seek(pos)
            if f.read(size) != old: m.die(f"{path}: inline data is not at {pos}")
            f.seek(pos)
            f.write(content + bytes(size - len(content)))
            nid = m.nid_of(image, path)
            sb = m.read_sb(f)
            meta, _ = struct.unpack_from('<II', sb, 40)
            ipos = meta * m.BLOCK + nid * 32
            f.seek(ipos + 8)
            f.write(struct.pack('<I', len(content)))
        print(f"  {path}: {len(content)} bytes inline at {pos} (old {size})")
        return [(pos, pos + size), (ipos + 8, ipos + 12)]
    return _orig_replace(image, path, content)
m.replace_file = _replace_inline
m.MY_DIR = OUT; m.IMAGES_DIR = OUT; m.ANDROID_ROOT = '/home/ramdll/lineage'
patches = []
for n in ('backlight_cooling', 'mtk_disp_sec', 'thermal_interface'):
    p = os.path.join(STR, n + '.ko')
    patches.append(('file', '/lib/modules/' + n + '.ko', p, sha(p)))
assert len(patches) == 3
m.PATCHES = {'vendor_dlkm.img': ('vendor_dlkm-display.img', patches)}
m.main()

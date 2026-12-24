#!/usr/bin/env python3
import hashlib, importlib.util, os, shutil, sys
src='/home/ramdll/lineage/device/xiaomi/emerald/patch-images.py'
spec=importlib.util.spec_from_file_location('patch_images',src)
m=importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
tmp='/mnt/ssd/kernel-src/gpu-test-image'
os.makedirs(tmp, exist_ok=True)
stock_src='/home/ramdll/lineage/vendor/xiaomi/emerald-images/vendor_dlkm.img'
shutil.copyfile(stock_src, os.path.join(tmp,'vendor_dlkm.img'))
def sha(p):
    h=hashlib.sha256(); h.update(open(p,'rb').read()); return h.hexdigest()
open(os.path.join(tmp,'images.sha256'),'w').write(f"{sha(stock_src)}  vendor_dlkm.img\n")
m.MY_DIR=tmp
m.IMAGES_DIR=tmp
m.ANDROID_ROOT='/home/ramdll/lineage'
lvts='device/xiaomi/emerald-kernel/vendor_dlkm/soc_temp_lvts.ko'
lvts_hash=sha(os.path.join(m.ANDROID_ROOT,lvts))
g='/tmp/opencode/gpu-test'
m.PATCHES={'vendor_dlkm.img': ('vendor_dlkm-gputest.img', [
  ('file','/lib/modules/soc_temp_lvts.ko', lvts, lvts_hash),
  ('file','/lib/modules/mali_kbase_mt6789_a16w_jm.ko', g+'/mali_kbase_mt6789_a16w_jm.ko', sha(g+'/mali_kbase_mt6789_a16w_jm.ko')),
  ('file','/lib/modules/mali_mgm_mt6789_a16w_jm.ko', g+'/mali_mgm_mt6789_a16w_jm.ko', sha(g+'/mali_mgm_mt6789_a16w_jm.ko')),
  ('file','/lib/modules/mali_prot_alloc_mt6789_a16w_jm.ko', g+'/mali_prot_alloc_mt6789_a16w_jm.ko', sha(g+'/mali_prot_alloc_mt6789_a16w_jm.ko')),
])}
m.main()

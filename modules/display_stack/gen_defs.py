#!/usr/bin/env python3
import re
defcf='/mnt/ssd/kernel-src/tanzanite/MTK_kernel_device_modules/arch/arm64/configs/mgk_64_k612_defconfig'
exclude=set('CONFIG_MTK_MMINFRA CONFIG_MTK_MMINFRA_VCP CONFIG_MTK_TINYSYS_VCP_SUPPORT'.split())
extra=['CONFIG_LEDS_MTK_MODULE','CONFIG_INTERCONNECT_MTK_EXTENSION']
en=[]
for l in open(defcf):
    m=re.match(r'(CONFIG_\w+)=([ym])$',l.strip())
    if m and m.group(1) not in exclude: en.append(f'-D{m.group(1)}=1')
for x in extra: en.append(f'-D{x}=1')
open('/mnt/ssd/kernel-src/display-stack/mgk_defs.mk','w').write('MGK_DEFS := \\\n  ' + ' \\\n  '.join(en) + '\n')
print(len(en),'defs')

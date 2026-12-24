#!/usr/bin/env python3
import sys, os
STACK={'mediatek_drm_v1','mtk_panel_ext','mtk_disp_notify','leds-mtk-disp','leds-mtk-pwm',
 'pwm-mtk-disp','clk-mt6789-disp_dsc','dbgtop-drm','drm_display_helper','backlight_cooling',
 'met_backlight_api','mtk_disp_sec'}
BASE='/mnt/ssd/kernel-src/stock305/stock.symvers.all'
OUT='/mnt/ssd/kernel-src/display-stack/display.symvers'
def read(path):
    rows=[]
    for l in open(path):
        f=l.rstrip('\n').split('\t')
        if len(f)>=4 and f[0].startswith('0x'):
            rows.append((f[0],f[1],os.path.basename(f[2]),f[3]))
    return rows
def write(path, rows):
    seen={}
    for crc,sym,mod,t in rows:
        if sym in seen:
            assert seen[sym]==crc, f'CRC conflict {sym}: {seen[sym]} vs {crc}'
            continue
        seen[sym]=crc
    with open(path,'w') as f:
        for sym in sorted(seen):
            crc=seen[sym]
            mod=next((r[2] for r in rows if r[1]==sym), '?')
            t=next((r[3] for r in rows if r[1]==sym), 'EXPORT_SYMBOL')
            f.write(f'{crc}\t{sym}\t{mod}\t{t}\t\n')
    return len(seen)
if sys.argv[1]=='init':
    rows=[r for r in read(BASE) if r[2] not in STACK]
    print('base rows',len(read(BASE)),'after stack removal',len(rows))
    write(OUT,rows)
elif sys.argv[1]=='add':
    rows=read(OUT)
    for p in sys.argv[2:]:
        rs=read(p)
        mod=os.path.basename(os.path.dirname(p))
        # normalize module names
        for crc,sym,m,t in rs:
            if m.endswith('.o'): m=m[:-2]
            rows.append((crc,sym,m,t))
    print('total symbols',write(OUT,rows))

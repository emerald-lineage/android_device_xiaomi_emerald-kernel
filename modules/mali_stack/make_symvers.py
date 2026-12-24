#!/usr/bin/env python3
# Build Module.symvers for out-of-tree module from real stock modules' exports + vmlinux.symvers.
import os, re, struct, subprocess, sys
def readelf_secs(ko):
    data=open(ko,'rb').read()
    secs={}; idx={}
    for l in subprocess.run(['readelf','-SW',ko],capture_output=True,text=True,check=True).stdout.splitlines():
        m=re.match(r"\s*\[\s*(\d+)\]\s+(\S+)\s+\S+\s+[0-9a-f]+\s+([0-9a-f]+)\s+([0-9a-f]+)",l)
        if m:
            idx[int(m.group(1))]=m.group(2); secs[m.group(2)]=(int(m.group(3),16),int(m.group(4),16))
    return data,secs,idx
def exports(ko):
    data,secs,idx=readelf_secs(ko)
    out={}
    for l in subprocess.run(['readelf','-sW',ko],capture_output=True,text=True,check=True).stdout.splitlines():
        f=l.split()
        if len(f)<8 or not f[7].startswith('__ksymtab_'): continue
        name=f[7][len('__ksymtab_'):]
        if name in ('gpl','init'): continue
        sec=idx.get(int(f[6])); off=int(f[1],16)
        for base,crcsec,etype in (('__ksymtab','__kcrctab','EXPORT_SYMBOL'),('__ksymtab_gpl','__kcrctab_gpl','EXPORT_SYMBOL_GPL')):
            if sec!=base or crcsec not in secs: continue
            cbase,csize=secs[crcsec]
            i=off//12
            if i*4+4<=csize:
                crc,=struct.unpack_from('<I',data,cbase+i*4)
                out[name]=('0x%08x'%crc,etype)
    return out

dirs=sys.argv[1:-1]; outpath=sys.argv[-1]
mods={} # sym -> (crc, modname, etype)
# vmlinux first
for l in open('/mnt/ssd/kernel-src/vmlinux.symvers'):
    f=l.rstrip('\n').split('\t')
    if len(f)>=4: mods[f[1]]=(f[0],'vmlinux',f[3])
# actual stock modules
for d in dirs:
    for fn in sorted(os.listdir(d)):
        if not fn.endswith('.ko'): continue
        mod=fn[:-3]
        for sym,(crc,etype) in exports(os.path.join(d,fn)).items():
            if sym in mods:
                # prefer non-vmlinux provider if vmlinux conflicts? keep if same
                if mods[sym][0]==crc: continue
            mods[sym]=(crc,mod,etype)
with open(outpath,'w') as f:
    for sym,(crc,mod,etype) in sorted(mods.items()):
        f.write(f"{crc}\t{sym}\t{mod}\t{etype}\t\n")

import subprocess, os, sys
CF=os.path.expanduser('~/lineage/device/xiaomi/emerald-kernel/modules/soc_temp_lvts/cfi_hashes.py')
def hashes(ko):
    out=subprocess.run(['python3',CF,'readelf',ko],capture_output=True,text=True,check=True).stdout
    d={}
    for l in out.splitlines():
        f=l.split()
        if len(f)>=2: d[f[0]]=f[1]
    return d
a,b=hashes(sys.argv[1]),hashes(sys.argv[2])
comm=sorted(set(a)&set(b))
diff=[(k,a[k],b[k]) for k in comm if a[k]!=b[k]]
print(f'stock funcs {len(a)}, built funcs {len(b)}, common {len(comm)}, hash diffs {len(diff)}')
for k,x,y in diff[:30]: print('DIFF',k,'stock',x,'built',y)
print('ONLY STOCK:', *[k for k in sorted(set(a)-set(b))][:40])
print('ONLY BUILT:', *[k for k in sorted(set(b)-set(a))][:40])

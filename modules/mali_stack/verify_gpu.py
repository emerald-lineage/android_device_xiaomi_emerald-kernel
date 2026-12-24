import subprocess, sys, os
S='/mnt/ssd/kernel-src/stock-dlkm/lib/modules/'
G='/tmp/opencode/gpu-test/'
names=['mali_kbase_mt6789_a16w_jm.ko','mali_mgm_mt6789_a16w_jm.ko','mali_prot_alloc_mt6789_a16w_jm.ko']
def undef(ko):
    out=subprocess.run(['readelf','-sW',ko],capture_output=True,text=True,check=True).stdout
    d=set()
    for l in out.splitlines():
        f=l.split()
        if len(f)>=8 and f[6]=='UND' and f[4] in ('GLOBAL','WEAK'):
            d.add(f[7])
    return d
def exps(ko):
    out=subprocess.run(['python3','/mnt/ssd/kernel-src/ko_exports.py',ko],capture_output=True,text=True,check=True).stdout
    return {l.split('\t')[1] for l in out.splitlines() if l.strip() and l.split('\t')[1] not in ('gpl','init')}
for n in names:
    ua,ub=undef(S+n),undef(G+n)
    ea,eb=exps(S+n),exps(G+n)
    print(n, 'undef stock',len(ua),'built',len(ub),'missing',sorted(ua-ub)[:5],'extra',sorted(ub-ua)[:5],
          '| exports stock',len(ea),'built',len(eb),'missing',sorted(ea-eb),'extra',sorted(eb-ea))

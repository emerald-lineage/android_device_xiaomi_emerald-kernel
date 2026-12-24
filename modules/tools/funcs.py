import subprocess, sys
def funcs(ko):
    out = subprocess.run(['readelf','-sW',ko],capture_output=True,text=True,check=True).stdout
    d={}
    for l in out.splitlines():
        f=l.split()
        if len(f)>=8 and f[3]=='FUNC' and f[6]!='UND':
            d[f[7]]=int(f[2])
    return d
a,b=funcs(sys.argv[1]),funcs(sys.argv[2])
print('stock',len(a),'built',len(b))
print('ONLY STOCK:', *sorted(set(a)-set(b)), sep='\n  ')
print('ONLY BUILT:', *sorted(set(b)-set(a)), sep='\n  ')

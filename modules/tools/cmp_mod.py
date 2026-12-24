import sys, os, subprocess
OBJ=os.path.expanduser('~/lineage/prebuilts/clang/host/linux-x86/clang-r547379/bin/llvm-objcopy')
KV=os.path.expanduser('~/lineage/device/xiaomi/emerald-kernel/modules/soc_temp_lvts/ko_versions.py')
def versions(ko):
    out = subprocess.run(['python3', KV, OBJ, ko], capture_output=True, text=True, check=True).stdout
    return dict((l.split('\t',1)[1], l.split('\t',1)[0]) for l in out.splitlines() if l.strip())
a,b=sys.argv[1],sys.argv[2]
va,vb=versions(a),versions(b)
print('stock imports',len(va),'built imports',len(vb))
for s in sorted(set(va)|set(vb)):
    if s in va and s in vb:
        if va[s]!=vb[s]: print('CRC-DIFF', s, 'stock', va[s], 'built', vb[s])
    elif s in va: print('MISSING-IN-BUILT', s, va[s])
    else: print('EXTRA-IN-BUILT', s, vb[s])

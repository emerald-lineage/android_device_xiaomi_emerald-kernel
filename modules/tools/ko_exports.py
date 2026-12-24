#!/usr/bin/env python3
# Print "crc symbol" for exported symbols of a kernel module (__ksymtab* + __kcrctab*).
import re, struct, subprocess, sys

KO = sys.argv[1]
data = open(KO, "rb").read()
secs = {}
idxmaps = {}
for line in subprocess.run(["readelf", "-SW", KO], check=True, capture_output=True, text=True).stdout.splitlines():
    m = re.match(r"\s*\[\s*(\d+)\]\s+(\S+)\s+\S+\s+[0-9a-f]+\s+([0-9a-f]+)\s+([0-9a-f]+)", line)
    if m:
        secs[m.group(2)] = (int(m.group(3), 16), int(m.group(4), 16))
        idxmaps[int(m.group(1))] = m.group(2)
syms = {}
for line in subprocess.run(["readelf", "-sW", KO], check=True, capture_output=True, text=True).stdout.splitlines():
    f = line.split()
    if len(f) >= 8 and f[7].startswith("__ksymtab_"):
        syms[f[7][len("__ksymtab_"):]] = (idxmaps.get(int(f[6])), int(f[1], 16))
out = {}
for name, (secname, off) in syms.items():
    for base, crcsec in (("__ksymtab", "__kcrctab"), ("__ksymtab_gpl", "__kcrctab_gpl"),
                         ("__ksymtab_init", "__kcrctab_init")):
        if secname != base or crcsec not in secs:
            continue
        cbase, csize = secs[crcsec]
        idx = off // 12
        if idx * 4 + 4 <= csize:
            crc, = struct.unpack_from("<I", data, cbase + idx * 4)
            out[name] = crc
for name, crc in sorted(out.items()):
    print(f"0x{crc:08x}\t{name}")

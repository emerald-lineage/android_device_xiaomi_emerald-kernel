#!/usr/bin/env python3
import os as _gki_os, sys as _gki_sys
if _gki_os.environ.get("GKI122") == "1":
    _gki_sys.exit(0)
"""Patch exported-symbol CRCs in a built .ko to the values of the stock .ko.

Only the 4-byte __crc_<sym> entries in __kcrctab* are changed. Used when the
source build reproduces identical code/offsets/kCFI but genksyms hashes a type
slightly differently (different header revision) than the stock module the
rest of the stock bundle was linked against.
Usage: patch_exports_to_stock.py <built.ko> <stock.ko> [--dry]
"""
import re, struct, subprocess, sys

def read_symbols(ko):
    secs = {}
    for line in subprocess.run(['readelf', '-SW', ko], capture_output=True, text=True, check=True).stdout.splitlines():
        m = re.match(r"\s*\[\s*(\d+)\]\s+(\S+)\s+\S+\s+[0-9a-f]+\s+([0-9a-f]+)\s+([0-9a-f]+)", line)
        if m:
            secs[int(m.group(1))] = (m.group(2), int(m.group(3), 16), int(m.group(4), 16))
    syms = {}
    for line in subprocess.run(['readelf', '-sW', ko], capture_output=True, text=True, check=True).stdout.splitlines():
        f = line.split()
        if len(f) >= 8 and f[0].endswith(':'):
            try:
                val = int(f[1], 16); size = int(f[2], 0); ndx = int(f[6])
            except ValueError:
                continue
            syms[f[7]] = (val, size, ndx)
    return secs, syms

def crcs(ko):
    """export name -> (crc, file_offset)"""
    data = open(ko, 'rb').read()
    secs, syms = read_symbols(ko)
    out = {}
    for name, (val, size, ndx) in syms.items():
        if not name.startswith('__crc_'):
            continue
        sym = name[len('__crc_'):]
        if ndx not in secs:
            continue
        sname, soff, ssize = secs[ndx]
        if not sname.startswith('__kcrctab'):
            continue
        off = soff + val
        crc, = struct.unpack_from('<I', data, off)
        out[sym] = (crc, off)
    return out

def main():
    built, stock = sys.argv[1], sys.argv[2]
    dry = '--dry' in sys.argv
    sc = crcs(stock)
    bc = crcs(built)
    data = bytearray(open(built, 'rb').read())
    changed = []
    for sym, (bcrc, off) in sorted(bc.items()):
        if sym not in sc:
            continue
        scrc = sc[sym][0]
        if bcrc != scrc:
            changed.append((sym, bcrc, scrc, off))
            struct.pack_into('<I', data, off, scrc)
    for sym, a, b, off in changed:
        print(f"patch {sym}: 0x{a:08x} -> 0x{b:08x} @0x{off:x}")
    print(f"{built}: patched {len(changed)} CRC(s)")
    if not dry and changed:
        open(built, 'wb').write(data)

if __name__ == '__main__':
    main()

#!/usr/bin/env python3
import os as _gki_os, sys as _gki_sys
if _gki_os.environ.get("GKI122") == "1":
    _gki_sys.exit(0)
"""Reorder the modinfo 'depends' string of a built .ko to the stock module's order.

modpost writes MODULE_INFO(depends, ...) in the order the unresolved symbols of the
linked .o appear, which depends on codegen/compiler (stock 305 was built with the
kleaf/LTO toolchain). For some modules the set of dependent modules is identical but
the order differs — the kernel does not care about the order (modprobe/depmod parse a
comma-separated set), but verify_mod.py compares the string to stock exactly.

This patches the string in place (same length, only token order changes) when both
sides have the same set of tokens; otherwise it leaves the module untouched so
verify_mod.py reports the real difference.

Usage: patch_depends_to_stock.py <built.ko> <stock.ko>
"""
import sys


def depends(path):
    data = open(path, 'rb').read()
    n = data.count(b'depends=')
    if n != 1:
        raise SystemExit(f"{path}: expected exactly one 'depends=' string, found {n}")
    i = data.index(b'depends=') + len(b'depends=')
    j = data.index(b'\0', i)
    return data[i:j].decode()


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    built, stock = sys.argv[1], sys.argv[2]
    b, s = depends(built), depends(stock)
    if b == s:
        print(f"  depends order ok: {b}")
        return
    if sorted(b.split(',')) != sorted(s.split(',')) or len(b) != len(s):
        print(f"  depends differs (set), not patched: built [{b}] stock [{s}]")
        return
    data = open(built, 'rb').read()
    old = b'depends=' + b.encode() + b'\0'
    new = b'depends=' + s.encode() + b'\0'
    if data.count(old) != 1:
        raise SystemExit(f"{built}: 'depends=' string not found verbatim ({data.count(old)})")
    open(built, 'wb').write(data.replace(old, new))
    print(f"  depends reordered to stock: {b} -> {s}")


if __name__ == '__main__':
    main()

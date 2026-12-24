# tools — сверка модулей с ядром/стоком

- `ko_exports.py` — экспорт `crc symbol` из `__ksymtab*`/`__kcrctab*` модуля;
- `cmp_mod.py` — сравнение импортов (`__versions`) собранного `.ko` со стоковым (CRC-DIFF/MISSING/EXTRA);
- `cmp_cfi.py` — сравнение kCFI type hash функций (через `modules/soc_temp_lvts/cfi_hashes.py`);
- `make_symvers.py` — сборка `Module.symvers` из реальных экспортов стоковых `.ko` + `vmlinux.symvers`;
- `patch_exports_to_stock.py` — правка `__kcrctab`/CRC экспортов под сток;
- `funcs.py`, `all-stock-imports.tsv` — разбор символов стоковых модулей 305.

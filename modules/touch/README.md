# touch — тач FT3683G / GT9916

- **FT3683G — готов, прошит и проверен (B133, 25.12):** исходник из `emerald510` (5.10) с адаптациями
  под 6.12 и локальным `xiaomi_touch.h` под ABI стока 305; `.ko` в `vendor_dlkm/ft3683g.ko` (и копия в
  `vendor_ramdisk/ft3683g.ko`), sha256 `b85f640e…`. Сверка и подробности — `FT3683G/README.md`.
  На этом телефоне активен именно он (`spi1.0`, панель Huaxing), пользователь подтвердил: мультитач,
  дабл-тап и отпечаток работают.
- **GT9916 — готов (B138, 30.12):** исходник tanzanite (B107) с ABI-заголовком `xiaomi_touch.h` из
  `FT3683G/` (42-mode, `xiaomi_touch_interfaces` 3568 Б, как сток 305). В `goodix_brl_spi.c` и
  `goodix_ts_utils.c` добавлен compatible **`goodix,9916r-spi`** — именно он в стоковом DTBO emerald
  (`goodix-touch@0`); в исходнике tanzanite был только `goodix,9916k-spi`, из-за чего драйвер не
  матчился и тач не работал (probe не вызывался; `test_122_6`, тестер с Goodix-платой, 30.12).
  `.ko` в `vendor_dlkm/gt9916.ko` и копия `vendor_ramdisk/gt9916.ko`, sha256
  `a4759c6e…` (457 616 Б, `llvm-strip --strip-debug`); сверка `verify_mod.py` против прошлой сборки:
  импорты 138/138 CRC равны, kCFI 191/191 real-diff 0. На телефоне с FocalTech проверить нельзя —
  нужен Goodix-экземпляр (тестер).

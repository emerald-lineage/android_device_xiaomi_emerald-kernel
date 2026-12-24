# charging_hq — зарядка hq_chg (B107/B? черновик задачи C)

- 8 модулей `hq_chg` (классы/общие): `hq_adapter_class`, `hq_charger_class`, `hq_cp_class`,
  `hq_fg_class`, `hq_led_class`, `hq_notify`, `hq_voter`, `xm_adapter_class` — собраны из tanzanite
  (`chg-build/`, `chg-c-build/`), импорты CRC 100 % совпадают со стоком 305, но в API есть новые
  вызовы/функции (см. отчёт task-B107); `hq_batt_class` собран, но не в счёт.
- `main_chg` не слинкован: modpost — 10 неразрешённых символов (8 API новее стока 305 + 2 из
  `hq_chg`); исходник и попытка сборки — `main-build/hq_chg/` (расширенные исходники 6.12 из
  `emerald510-chg/`, 5.10 — донор).
- В рабочем тесте на телефоне не использовались (стоковые зарядные модули остаются).

# touch — тач GT9916 / FT3683G из tanzanite (B107)

Исходники тача из tanzanite-w-oss (`drivers/input/touchscreen/{GT9916,FT3683G}`) с Kbuild для
внешней сборки под GKI 6.12.30 (clang r547379). Собраны/сверены со стоком 305:
- `gt9916`: импорты 133 общих равны, kCFI — реальное отличие `brl_game`, 5 стоковых импортов нет;
- `ft3683g`: импорты 109 общих равны, kCFI 0 реальных расхождений, 9 стоковых импортов нет;
  сборка с заглушкой прошивки `include/firmware/fw_sample.i` (см. task-B107).
- На телефоне не в рабочем тесте (там стоковые `ft3683g`/`gt9916`); задача T — следующий шаг после
  display-стека. Подробности — `~/projects/emerald-buildnotes/reports/task-B107-kernel-modules-tanzanite.md`.

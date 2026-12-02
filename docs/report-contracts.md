# Контракты и пакет передачи

Все семь элементов каждого промпта — цель, вход, действие, ограничения, выход, критерий успешности и неопределённость — сохранены в файлах. Точный отправленный вариант содержит входные данные той же версии. Все контракты v1 использованы; E отправлен только после подтверждения D01. Неотправленных условных промптов в этой цепочке нет.

| Шаг | Контракт в архиве | Точный отправленный текст |
|---|---|---|
| Аудит | `prompts/contracts/AUD-v1.md` | `prompts/requests/Q01-AUD-v1.md` |
| A | `prompts/contracts/A-v1.md` | `prompts/requests/Q02-A-v1.md` |
| B | `prompts/contracts/B-v1.md` | `prompts/requests/Q03-B-v1.md` |
| C | `prompts/contracts/C-v1.md` | `prompts/requests/Q04-C-v1.md` |
| D | `prompts/contracts/D-v1.md` | `prompts/requests/Q05-D-v1.md` |
| E | `prompts/contracts/E-v1.md` | `prompts/requests/Q06-E-v1.md` |
| F | `prompts/contracts/F-v1.md` | `prompts/requests/Q07-F-v1.md` |

Пакет передачи для нового чата: `docs/audit-handoff.md`, целиком включён в Q01 вместе с исходной картой и требованиями. В пакете явно обозначено отсутствие кода и запусков до AUD; сам аудит действительно прошёл в отдельном чате. Полные ответы модели сохранены отдельно в `prompts/answers/`. Исходная карта — `docs/process-v1.md`, в отчёте приведена действующая v1.1.

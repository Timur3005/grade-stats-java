# Результаты итогового прогона

**Дата и версия:** 02.12.2026, GradeStats v1.0.1 (SHA-256 указан в акте и протоколе). Сборка — JDK 17.0.14 локально. `evidence/v1.0.1/cli.log` для каждого ID содержит действие (команду и рабочий каталог), путь к точному входу, ожидание, фактические stdout/stderr и код завершения, статус. Побайтовые потоки сохранены отдельно в `evidence/v1.0.1/streams/`. Все входные файлы в `tests/fixtures/`; `tests/plan-v1.md` и `tests/plan-v1.1.md` содержат ожидания, заданные до соответствующих запусков.

В таблице `↵` заменяет перевод строки (после последней непустой строки он тоже есть), `∅` обозначает ноль байт. Потоки не смешивались. Для краткости в ячейках указан непустой поток; второй пуст. Граничные случаи: T01/T02 (0 и 2 вместо 1 аргумента), T03/T04/T07 (оценки 1 и 5), T23/T24 (0 и 6 рядом с диапазоном), T09 (0 байт), T13/T14 (0 записей), T15/T16 (0 и 2 разделителя вместо 1), T19 (0 символов оценки). T04 отдельно проверяет точную половину шага округления.

| ID · вход | Ожидание · код | Фактический результат · код | Статус |
|---|---|---|---|
| T01 · Нет аргументов | stderr `ERROR USAGE` · 2 | stderr `ERROR USAGE` · 2 | PASS |
| T02 · `range.csv`, `single.csv` | stderr `ERROR USAGE` · 2 | stderr `ERROR USAGE` · 2 | PASS |
| T03 · `--help`: одна строка данных, оценка 1 | stdout `AVG=1.00↵MIN=1↵MAX=1` · 0 | stdout `AVG=1.00↵MIN=1↵MAX=1` · 0 | PASS |
| T04 · `rounding.csv`, JVM de_DE: данные со значимыми пробелами и повтором имени | stdout `AVG=2.13↵MIN=1↵MAX=5` · 0 | stdout `AVG=2.13↵MIN=1↵MAX=5` · 0 | PASS |
| T05 · `missing.csv` — отсутствует | stderr `ERROR FILE` · 2 | stderr `ERROR FILE` · 2 | PASS |
| T06 · `tests/fixtures/` — существующий каталог | stderr `ERROR FILE` · 2 | stderr `ERROR FILE` · 2 | PASS |
| T07 · `range.csv`: 1 и 5 | stdout `AVG=3.00↵MIN=1↵MAX=5` · 0 | stdout `AVG=3.00↵MIN=1↵MAX=5` · 0 | PASS |
| T08 · `invalid-utf8.csv`: внутри имени `C3 28` | stderr `ERROR FILE` · 2 | stderr `ERROR FILE` · 2 | PASS |
| T09 · `empty.csv`: 0 байт | stderr `ERROR HEADER` · 2 | stderr `ERROR HEADER` · 2 | PASS |
| T10 · `header-case.csv`: другая первая буква | stderr `ERROR HEADER` · 2 | stderr `ERROR HEADER` · 2 | PASS |
| T11 · `header-space.csv`: пробел на конце заголовка | stderr `ERROR HEADER` · 2 | stderr `ERROR HEADER` · 2 | PASS |
| T12 · `header-bom.csv`: `EF BB BF` перед заголовком | stderr `ERROR HEADER` · 2 | stderr `ERROR HEADER` · 2 | PASS |
| T13 · `header-only.csv`: только заголовок | stderr `ERROR EMPTY` · 2 | stderr `ERROR EMPTY` · 2 | PASS |
| T14 · `blank-rows.csv`: пустая и пробельная строка | stderr `ERROR EMPTY` · 2 | stderr `ERROR EMPTY` · 2 | PASS |
| T15 · `separator-missing.csv`: нет `;` | stderr `ERROR ROW 2` · 2 | stderr `ERROR ROW 2` · 2 | PASS |
| T16 · `separator-extra.csv`: два `;` | stderr `ERROR ROW 2` · 2 | stderr `ERROR ROW 2` · 2 | PASS |
| T17 · `blank-name.csv`: имя из пробельных символов | stderr `ERROR ROW 2` · 2 | stderr `ERROR ROW 2` · 2 | PASS |
| T18 · `quoted-name.csv`: имя в кавычках | stderr `ERROR ROW 2` · 2 | stderr `ERROR ROW 2` · 2 | PASS |
| T19 · `blank-grade.csv`: пустая оценка | stderr `ERROR ROW 2` · 2 | stderr `ERROR ROW 2` · 2 | PASS |
| T20 · `signed-grade.csv`: `+1` | stderr `ERROR ROW 2` · 2 | stderr `ERROR ROW 2` · 2 | PASS |
| T21 · `fractional-grade.csv`: `2.5` | stderr `ERROR ROW 2` · 2 | stderr `ERROR ROW 2` · 2 | PASS |
| T22 · `leading-zero.csv`: `01` | stderr `ERROR ROW 2` · 2 | stderr `ERROR ROW 2` · 2 | PASS |
| T23 · `first-error.csv`: валидная 4, два пропуска, затем 0 и 6 | stderr `ERROR ROW 5` · 2 | stderr `ERROR ROW 5` · 2 | PASS |
| T24 · `above-range.csv`: `6` | stderr `ERROR ROW 2` · 2 | stderr `ERROR ROW 2` · 2 | PASS |
| T25 · `non-ascii-grade.csv`: `٢` (U+0662) | stderr `ERROR ROW 2` · 2 | stderr `ERROR ROW 2` · 2 | PASS |
| T26 · `interior-extrema.csv`: оценки 3, 2, 2 | stdout `AVG=2.33↵MIN=2↵MAX=3` · 0 | stdout `AVG=2.33↵MIN=2↵MAX=3` · 0 | PASS |

**Итог:** 26 пройдено, 0 не пройдено, 0 не проверено. Это 26 разных CLI-сценариев; прогоны учебной копии и V01/V02 не прибавлены к этому числу.

**V01 — PASS.** В чистом срезе без `build` выполнены команды из `README.txt`: `mkdir -p build`, `javac --release 17 -encoding UTF-8 -d build src/*.java`, `java -cp build GradeStats tests/fixtures/range.csv`. Компилятор завершился с кодом 0 без вывода; stdout программы `AVG=3.00↵MIN=1↵MAX=5`, stderr пуст, код 0. `evidence/final/V01.log` содержит версии и ход запуска.

**V02 — PASS.** Единственный файл программы `src/GradeStats.java`: **87 значимых строк**, строк только с комментариями нет, тесты исключены. `GradeStats` находится в пакете по умолчанию, зависимость по `jdeps` — только `java.base`; статически прослежены ошибки чтения (R03) и ранняя остановка при первой ошибке строки (R08). Протокол: `evidence/final/V02.log`.

**CI — PASS.** Задача Java 17 на Ubuntu прошла 26 сценариев. Подтверждение той же ревизии программы и тестов: `evidence/v1.0.1/CI.log`.

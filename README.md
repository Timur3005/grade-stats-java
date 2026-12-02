# Статистика оценок из CSV

Учебная консольная программа на Java 17. Читает файл с разделителем `;` и выводит среднюю, минимальную и максимальную оценки. Оценки — целые числа от 1 до 5.

## Запуск

Для сборки и запуска нужен **JDK 17**. На macOS с несколькими JDK можно выбрать нужный: `export JAVA_HOME=$(/usr/libexec/java_home -v 17); export PATH="$JAVA_HOME/bin:$PATH"`.

```sh
mkdir -p build
javac --release 17 -encoding UTF-8 -d build src/*.java
java -cp build GradeStats tests/fixtures/range.csv
```

Для файла с оценками 1 и 5:

```text
AVG=3.00
MIN=1
MAX=5
```

Вход — один UTF-8-файл с точным заголовком `Имя;Оценка`. Пробельные строки после заголовка пропускаются. Кавычки и экранирование не поддерживаются. Для неверного ввода программа завершится с кодом `2`, выведет одну ошибку в stderr и ничего в stdout. Полные правила: [R01–R11](docs/requirements-v1.md).

## Тесты и материалы

```sh
bash tests/run.sh
bash tests/run.sh build/evidence
```

Первый вариант запускает все сценарии; второй сохраняет раздельные stdout, stderr и протоколы. Те же проверки выполняет [GitHub Actions](https://github.com/Timur3005/grade-stats-java/actions). Проверочный код не зависит от сторонних библиотек.

| Материал | Где искать |
|---|---|
| Инструкция для ZIP | [README.txt](README.txt) |
| Журнал и карта процесса | [Журнал](docs/journal.md), [карта после аудита](docs/process-v1.1.md) |
| Точные запросы и ответы модели | [`prompts/`](prompts/) |
| Сценарии, согласованные до запусков | [`tests/`](tests/) |
| Доказательства запусков | [`evidence/`](evidence/) |

DOCX и ZIP для сдачи публикуются как отдельные файлы в разделе [Releases](https://github.com/Timur3005/grade-stats-java/releases).

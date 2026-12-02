#!/usr/bin/env bash
# Sourced by run.sh. Each case declares independent expected streams and exit code.

fixtures=tests/fixtures
single=$'AVG=1.00\nMIN=1\nMAX=1'
range=$'AVG=3.00\nMIN=1\nMAX=5'
rounded=$'AVG=2.13\nMIN=1\nMAX=5'
bad_row='ERROR ROW 2'

scenario T01 'R02,R11' '0 вместо 1 аргумента' 'нет аргументов' 2 '' 'ERROR USAGE' "${args[@]}"
scenario T02 'R02,R11' '2 вместо 1 аргумента' "$fixtures/{range,single}.csv" 2 '' 'ERROR USAGE' "${args[@]}" "$fixtures/range.csv" "$fixtures/single.csv"
scenario_dir=$fixtures scenario T03 'R02–R04,R07,R09–R11' 'ровно 1 запись, нижнее значение 1, имя файла похоже на флаг' "$fixtures/--help" 0 "$single" '' "${args[@]}" --help
scenario T04 'R02–R07,R09–R11' 'верхнее значение 5, точная половина 2.125, локаль de_DE' "$fixtures/rounding.csv" \
    0 "$rounded" '' -Duser.language=de -Duser.country=DE "${args[@]}" "$fixtures/rounding.csv"
scenario T05 'R03,R11' 'отсутствующий путь' "$fixtures/missing.csv (отсутствует)" 2 '' 'ERROR FILE' "${args[@]}" "$fixtures/missing.csv"
scenario T06 'R03,R11' 'каталог вместо файла' "$fixtures/ (каталог)" 2 '' 'ERROR FILE' "${args[@]}" "$fixtures/"
scenario T07 'R02–R04,R07,R09–R11' 'обе допустимые границы 1 и 5; пример README' "$fixtures/range.csv" 0 "$range" '' "${args[@]}" "$fixtures/range.csv"
scenario T08 'R03,R11' 'некорректная последовательность UTF-8 C3 28' "$fixtures/invalid-utf8.csv" 2 '' 'ERROR FILE' "${args[@]}" "$fixtures/invalid-utf8.csv"
scenario T09 'R04,R11' '0 байт: нет заголовка' "$fixtures/empty.csv" 2 '' 'ERROR HEADER' "${args[@]}" "$fixtures/empty.csv"
scenario T10 'R04,R11' 'другой регистр заголовка' "$fixtures/header-case.csv" 2 '' 'ERROR HEADER' "${args[@]}" "$fixtures/header-case.csv"
scenario T11 'R04,R11' 'пробел на конце заголовка' "$fixtures/header-space.csv" 2 '' 'ERROR HEADER' "${args[@]}" "$fixtures/header-space.csv"
scenario T12 'R04,R11' 'BOM перед заголовком' "$fixtures/header-bom.csv" 2 '' 'ERROR HEADER' "${args[@]}" "$fixtures/header-bom.csv"
scenario T13 'R05,R11' '0 строк после заголовка' "$fixtures/header-only.csv" 2 '' 'ERROR EMPTY' "${args[@]}" "$fixtures/header-only.csv"
scenario T14 'R05,R11' '0 непустых записей после двух пропусков' "$fixtures/blank-rows.csv" 2 '' 'ERROR EMPTY' "${args[@]}" "$fixtures/blank-rows.csv"
scenario T15 'R06,R08,R11' '0 вместо 1 разделителя' "$fixtures/separator-missing.csv" 2 '' "$bad_row" "${args[@]}" "$fixtures/separator-missing.csv"
scenario T16 'R06,R08,R11' '2 вместо 1 разделителя' "$fixtures/separator-extra.csv" 2 '' "$bad_row" "${args[@]}" "$fixtures/separator-extra.csv"
scenario T17 'R06,R08,R11' '0 символов в имени после strip' "$fixtures/blank-name.csv" 2 '' "$bad_row" "${args[@]}" "$fixtures/blank-name.csv"
scenario T18 'R06,R08,R11' 'имя содержит двойные кавычки' "$fixtures/quoted-name.csv" 2 '' "$bad_row" "${args[@]}" "$fixtures/quoted-name.csv"
scenario T19 'R07,R08,R11' '0 символов оценки' "$fixtures/blank-grade.csv" 2 '' "$bad_row" "${args[@]}" "$fixtures/blank-grade.csv"
scenario T20 'R07,R08,R11' 'оценка со знаком' "$fixtures/signed-grade.csv" 2 '' "$bad_row" "${args[@]}" "$fixtures/signed-grade.csv"
scenario T21 'R07,R08,R11' 'дробная оценка' "$fixtures/fractional-grade.csv" 2 '' "$bad_row" "${args[@]}" "$fixtures/fractional-grade.csv"
scenario T22 'R07,R08,R11' 'ведущий ноль' "$fixtures/leading-zero.csv" 2 '' "$bad_row" "${args[@]}" "$fixtures/leading-zero.csv"
scenario T23 'R05,R07,R08,R11' '0 сразу ниже диапазона; первая ошибка на физической строке 5' "$fixtures/first-error.csv" \
    2 '' 'ERROR ROW 5' "${args[@]}" "$fixtures/first-error.csv"
scenario T24 'R07,R08,R11' '6 сразу выше диапазона' "$fixtures/above-range.csv" 2 '' "$bad_row" "${args[@]}" "$fixtures/above-range.csv"
scenario T25 'R07,R08,R11' 'не-ASCII-цифра U+0662' "$fixtures/non-ascii-grade.csv" 2 '' "$bad_row" "${args[@]}" "$fixtures/non-ascii-grade.csv"
scenario T26 'R09,R10,R11' 'минимум 2 и максимум 3 внутри шкалы, убывание и повтор' "$fixtures/interior-extrema.csv" \
    0 $'AVG=2.33\nMIN=2\nMAX=3' '' "${args[@]}" "$fixtures/interior-extrema.csv"

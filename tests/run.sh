#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

keep=no
if (($# > 0)); then
    dest=$1
    shift
    mkdir -p "$dest"
    keep=yes
else
    dest=$(mktemp -d)
fi

javac_cmd="${JAVA_HOME:+$JAVA_HOME/bin/}javac"
java_cmd="${JAVA_HOME:+$JAVA_HOME/bin/}java"
source_file="${GRADE_STATS_SOURCE:-src/GradeStats.java}"
version="${GRADE_STATS_VERSION:-working-tree}"
scratch=$(mktemp -d)
trap 'rm -r "$scratch"; if [[ "$keep" == no ]]; then rm -r "$dest"; fi' EXIT

emit_stream() {
    local label=$1 file=$2
    if [[ -s "$file" ]]; then
        printf '%s:\n' "$label"
        sed 's/^/  /' "$file"
    else
        printf '%s: (пусто)\n' "$label"
    fi
}

setup() {
    date '+Дата: %Y-%m-%d %H:%M:%S %z'
    printf 'Версия программы: %s (%s)\n' "$version" "$source_file"
    shasum -a 256 "$source_file"
    local java_version javac_version
    java_version=$("$java_cmd" -version 2>&1) || return
    javac_version=$("$javac_cmd" -version) || return
    printf '%s\n%s\n' "$java_version" "$javac_version"
    case "$javac_version" in 'javac 17'|'javac 17.'*) ;; *)
        echo 'Required: javac 17' >&2
        return 2
    esac
    case "$java_version" in *'version "17"'*|*'version "17.'*) ;; *)
        echo 'Required: java 17' >&2
        return 2
    esac
    printf '$ javac --release 17 -encoding UTF-8 -d build %s\n' "$source_file"
    printf '(build обозначает временный каталог классов этого прогона)\n'
    local compile_status=0
    "$javac_cmd" --release 17 -encoding UTF-8 -d "$scratch/build" "$source_file" \
        >"$dest/javac.stdout" 2>"$dest/javac.stderr" || compile_status=$?
    emit_stream 'javac stdout' "$dest/javac.stdout"
    emit_stream 'javac stderr' "$dest/javac.stderr"
    printf 'javac exit: %s\n' "$compile_status"
    return "$compile_status"
}

setup | tee "$dest/setup.log"
passed=0
failed=0
selected=("$@")
selected_count=$#

scenario() {
    local id=$1 rules=$2 boundary=$3 input=$4 wanted_status=$5 wanted_out=$6 wanted_err=$7
    shift 7
    if ((selected_count > 0)); then
        local hit=no entry
        for entry in "${selected[@]}"; do
            [[ "$entry" != "$id" ]] || hit=yes
        done
        [[ "$hit" == yes ]] || return 0
    fi

    local actual=0 status working_dir=${scenario_dir:-.}
    (cd "$working_dir" && "$java_cmd" "$@") >"$dest/$id.stdout" 2>"$dest/$id.stderr" || actual=$?
    if [[ -n "$wanted_out" ]]; then printf '%s\n' "$wanted_out"; fi >"$scratch/expected.stdout"
    if [[ -n "$wanted_err" ]]; then printf '%s\n' "$wanted_err"; fi >"$scratch/expected.stderr"
    if [[ "$actual" == "$wanted_status" ]] && cmp -s "$scratch/expected.stdout" "$dest/$id.stdout" \
        && cmp -s "$scratch/expected.stderr" "$dest/$id.stderr"; then
        status=PASS
        passed=$((passed + 1))
    else
        status=FAIL
        failed=$((failed + 1))
    fi
    {
        printf '\n=== %s [%s] ===\n' "$id" "$rules"
        printf 'Тип/граница: %s\nВход: %s\nРабочий каталог: %s\n' "$boundary" "$input" "$working_dir"
        local arg
        printf '$ java'
        for arg in "$@"; do
            if [[ "$arg" == "$scratch/build" ]]; then
                arg=build
                [[ "$working_dir" == . ]] || arg=../../build
            fi
            printf ' %q' "$arg"
        done
        printf '\n'
        emit_stream 'Ожидался stdout' "$scratch/expected.stdout"
        emit_stream 'Ожидался stderr' "$scratch/expected.stderr"
        printf 'Ожидался код: %s\n' "$wanted_status"
        emit_stream 'Факт stdout' "$dest/$id.stdout"
        emit_stream 'Факт stderr' "$dest/$id.stderr"
        printf 'Факт код: %s\nСтатус: %s\n' "$actual" "$status"
    } | tee "$dest/$id.log"
}

args=(-cp "$scratch/build" GradeStats)
# Cases and expectations are versioned separately from this harness.
source tests/cases.sh
printf '\nSUMMARY: %s PASS, %s FAIL\n' "$passed" "$failed"
((passed > 0 && failed == 0))

#!/bin/bash
set -euo pipefail
export LC_ALL=C
source scripts/puzzle.sh

runs=${RUNS:-}
if [[ ! $runs =~ ^[1-9][0-9]{0,8}$ ]]; then
    printf 'RUNS must be a positive integer with at most nine digits.\n' >&2
    exit 2
fi
if [[ ! -x /usr/bin/time ]]; then
    printf 'GNU time is missing from the toolchain image. Run make toolchain and try again.\n' >&2
    exit 1
fi
if (( $# == 0 )); then
    printf 'No days selected for benchmarking.\n' >&2
    exit 2
fi

rss_file=$(mktemp)
trap 'rm -f -- "$rss_file" ${updated:+"$updated"}' EXIT

measure() {
    local program=$1 input=$2 i started finished rss status
    shift 2
    for ((i = 1; i <= runs; i++)); do
        # Bash 5 exposes wall-clock seconds with six fractional digits.
        started=${EPOCHREALTIME/./}
        if timeout -k 1s 30s /usr/bin/time -f %M -o "$rss_file" \
            "$@" < "$input" >/dev/null; then
            finished=${EPOCHREALTIME/./}
        else
            status=$?
            printf 'Benchmark failed for %s, run %s/%s (exit %s).\n' "$program" "$i" "$runs" "$status" >&2
            return "$status"
        fi
        if ! read -r rss < "$rss_file" || [[ ! $rss =~ ^[0-9]+$ ]] || (( finished < started )); then
            printf 'Invalid timing or RSS for %s, run %s/%s.\n' "$program" "$i" "$runs" >&2
            return 1
        fi
        printf '%s %s\n' "$((finished - started))" "$rss"
    done
}

table=$(
    printf 'Runs: %s\n\n' "$runs"
    printf '%s\n' \
        '| Day | P1 avg (µs) | P1 stdev (µs) | P1 peak RSS (KB) | P2 avg (µs) | P2 stdev (µs) | P2 peak RSS (KB) |' \
        '| ---: | ---: | ---: | ---: | ---: | ---: | ---: |'
    for day in "$@"; do
        input=$day/input.txt
        [[ -f $input ]] || input=/dev/null
        printf '| %s' "$day"
        for part in 1 2; do
            program=$day/part$part
            select_puzzle "$program"
            if grep -Exq '(#|//) BENCHMARK: skip' "$puzzle_source"; then
                printf ' | — | — | —'
                continue
            else
                status=$?
                if (( status != 1 )); then exit "$status"; fi
            fi
            summary=$(measure "$program" "$input" "${puzzle_command[@]}" | awk -f scripts/time-stats.awk) || exit $?
            printf ' | %s' "$summary"
        done
        printf ' |\n'
    done
)

# Write beside README.md so the completed file can replace it atomically.
updated=$(mktemp README.md.XXXXXX)
if ! awk -v table="$table" '
    $0 == "<!-- timings:start -->" {
        if (seen++) exit 1
        inside = 1
        print
        printf "\n%s\n\n", table
        next
    }
    $0 == "<!-- timings:end -->" {
        if (!inside) exit 1
        inside = 0
    }
    !inside { print }
    END { if (!seen || inside) exit 1 }
' README.md > "$updated"; then
    printf 'Could not replace the benchmark table in README.md. Check the timings markers.\n' >&2
    exit 1
fi
chmod --reference=README.md "$updated"
mv -- "$updated" README.md
printf 'Updated the execution times in README.md.\n'

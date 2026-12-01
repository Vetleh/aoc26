#!/bin/bash
set -euo pipefail
export LC_ALL=C
TIMEFORMAT=%3R

# Keep program diagnostics on stderr; capture only Bash's timing output.
exec 3>&2
table=$(
    printf '%s\n' '| Day | Input | Part 1 (s) | Part 2 (s) |' '| --- | --- | ---: | ---: |'
    for day in "$@"; do
        if [[ -f $day/input.txt ]]; then
            input=$day/input.txt
            printf '| %s | `%s`' "$day" "$input"
        else
            input=/dev/null
            printf '| %s | None' "$day"
        fi

        for part in 1 2; do
            program=$day/part$part
            if elapsed=$({ time timeout -k 1s 30s qemu-riscv64 "./build/$program" >/dev/null 2>&3; } 2>&1 < "$input"); then
                printf ' | %s' "$elapsed"
            else
                status=$?
                printf 'Benchmark failed for %s (exit %s).\n' "$program" "$status" >&2
                exit "$status"
            fi
        done
        printf ' |\n'
    done
)

# Write beside README.md so the completed file can replace it atomically.
updated=$(mktemp README.md.XXXXXX)
trap 'rm -f -- "$updated"' EXIT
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

#!/bin/bash
# BENCHMARK: skip
set -euo pipefail

input_file=${1:-$(dirname -- "$0")/input.txt}

# We split it, either it is 3 parts long (+ or -) or it is 7 pars long (if)
acc=2026
while IFS= read -r line; do
    currString="${line:6}"
    arrCurrString=(${currString})
    len=${#arrCurrString[@]}
    first_num="${arrCurrString[0]}"
    delim="${arrCurrString[1]}"
    second_num="${arrCurrString[2]}"
    expression="$first_num $delim $second_num"
    if [ "$first_num" == "acc" ]; then
        first_num="$acc"
    elif [ "$second_num" == "acc" ]; then
        second_num="$acc"
    fi
    if [ "$len" -eq 3 ]; then
        acc=$((expression))
    elif [ "$len" -eq 7 ]; then
        condition="$acc ${arrCurrString[5]} ${arrCurrString[6]}"
        if ((condition)); then
            acc=$((expression))
        fi
    fi
done <"$input_file"
echo "$acc"

exit 0

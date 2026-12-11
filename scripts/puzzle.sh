#!/bin/bash

# Choose the same executable and source for `make run` and `make time`.
select_puzzle() {
    local program=$1 rust_source=${1%/*}/src/bin/${1##*/}.rs
    puzzle_command=("./build/$program")
    if [[ -f $program.py ]]; then
        puzzle_source=$program.py
        puzzle_command=(python3 -B "$puzzle_source")
        if [[ -n ${2:-} ]]; then
            puzzle_command+=("$2")
        fi
    elif [[ -f $program.ts ]]; then
        puzzle_source=$program.ts
        puzzle_command=(node "$puzzle_source")
        if [[ -n ${2:-} ]]; then
            puzzle_command+=("$2")
        fi
    elif [[ -f $program.sh ]]; then
        puzzle_source=$program.sh
        puzzle_command=(bash "$puzzle_source")
        if [[ -n ${2:-} ]]; then
            puzzle_command+=("$2")
        fi
    elif [[ -f $program/main.go ]]; then
        puzzle_source=$program/main.go
    elif [[ -f $rust_source ]]; then
        puzzle_source=$rust_source
    elif [[ -f $program/${program##*/}.csproj ]]; then
        puzzle_source=$program/Program.cs
        puzzle_command=(dotnet "./build/dotnet/$program/${program##*/}.dll")
        if [[ -n ${2:-} ]]; then
            puzzle_command+=("$2")
        fi
    elif [[ -f $program.c ]]; then
        puzzle_source=$program.c
        if [[ -n ${2:-} ]]; then
            puzzle_command+=("$2")
        fi
    else
        puzzle_source=$program.s
        puzzle_command=(qemu-riscv64 "./build/$program")
    fi
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    set -euo pipefail
    select_puzzle "$1" "${2:-}"
    exec "${puzzle_command[@]}"
fi

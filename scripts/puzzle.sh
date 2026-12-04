#!/bin/bash

# Choose the same executable and source for `make run` and `make time`.
select_puzzle() {
    local program=$1 rust_source=${1%/*}/src/bin/${1##*/}.rs
    puzzle_command=("./build/$program")
    if [[ -f $program/main.go ]]; then
        puzzle_source=$program/main.go
    elif [[ -f $rust_source ]]; then
        puzzle_source=$rust_source
    else
        puzzle_source=$program.s
        puzzle_command=(qemu-riscv64 "./build/$program")
    fi
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    set -euo pipefail
    select_puzzle "$1"
    exec "${puzzle_command[@]}"
fi

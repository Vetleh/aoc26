# Advent of Code 2026 — RISC-V assembly

On this Mac, Docker Desktop provides Linux and QEMU runs the RV64 program inside it. The assembler and linker produce a static Linux ELF executable, not a macOS executable. The example calls Linux directly via `ecall`; it uses no C runtime.

## Run a puzzle

Start Docker Desktop if it isn't already running. On a fresh setup, run `make toolchain` once to build the toolchain image. Then, from this directory:

```sh
make run 1.1    # day01/part1.s
make run 1.2    # day01/part2.s
make run 12.2   # day12/part2.s
```

The twelve folders, `day01/` through `day12/`, each have a `part1.s` and a `part2.s`. Make assembles and links the selected file as needed, then runs it under QEMU.

Both Day 1 parts read one number from 1 to 999 per line and share their input, counting, and output routines in `day01/common.inc`. Part 1 prints the product of the three most frequent numbers; Part 2 uses the three least frequent numbers that appear. Both need at least three distinct values, and for Part 2 at least three of those values must occur fewer than 999 times each.

Try both with the sample input:

```sh
make -s run 1.1 < day01/test-input.txt
make -s run 1.2 < day01/test-input.txt
```

Use `-s` to keep build commands out of stdout. Plain `make run` still runs `hello.s` and prints `Hallo, world!`. `make clean` removes generated files under `build/`.

## Run the tools directly

Run `make shell` from your Mac terminal, then inside the container:

```sh
mkdir -p build
riscv64-linux-gnu-as -march=rv64gc -mabi=lp64d -o build/hello.o hello.s
riscv64-linux-gnu-ld -static -o build/hello build/hello.o
qemu-riscv64 build/hello
```

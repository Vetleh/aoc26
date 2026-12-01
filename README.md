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

## Execution times

Run `make time` to build both parts for all 12 days, measure each part 100 times sequentially, and refresh the table below. Use `make time RUNS=10` for a shorter run. If you built the toolchain before GNU `time` was added, run `make toolchain` once to refresh the image.

As in [the 2025 benchmark](https://github.com/Vetleh/AdventCalendar2025#timings), the table reports the mean and sample standard deviation of wall-clock time in microseconds, and the highest peak RSS across runs (in 1024-byte units). Here, wall-clock time includes QEMU launch and the timing/timeout wrappers, but excludes builds and Docker startup. RSS is for the QEMU process, not the guest alone, so these numbers aren't directly comparable with the native 2025 runs.

Each run reads its day's `input.txt`, or uses empty stdin if there's no input file. Days 2–12 are starter programs, not puzzle solutions. A failed run or a 30-second timeout leaves the previous table intact.

<!-- timings:start -->

Runs: 100

| Day | P1 avg (µs) | P1 stdev (µs) | P1 peak RSS (KB) | P2 avg (µs) | P2 stdev (µs) | P2 peak RSS (KB) |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| day01 | 6049.47 | 851.12 | 13564 | 6130.36 | 524.68 | 13576 |
| day02 | 3602.19 | 556.93 | 13564 | 3548.81 | 671.56 | 13436 |
| day03 | 3377.67 | 459.62 | 13436 | 3377.95 | 373.57 | 13436 |
| day04 | 3324.92 | 309.95 | 13572 | 3285.62 | 322.40 | 13436 |
| day05 | 3285.49 | 269.87 | 13436 | 3348.27 | 263.84 | 13436 |
| day06 | 3784.27 | 1273.58 | 13572 | 3793.34 | 2329.73 | 13572 |
| day07 | 3584.89 | 1780.77 | 13436 | 3559.23 | 1933.39 | 13560 |
| day08 | 3209.01 | 259.77 | 13436 | 3232.56 | 307.38 | 13436 |
| day09 | 3312.29 | 442.57 | 13436 | 3419.42 | 540.93 | 13436 |
| day10 | 3272.54 | 276.42 | 13436 | 3649.55 | 2371.92 | 13436 |
| day11 | 3235.97 | 284.25 | 13436 | 3287.75 | 325.44 | 13436 |
| day12 | 3288.45 | 279.10 | 13436 | 3235.92 | 261.53 | 13436 |

<!-- timings:end -->

## Run the tools directly

Run `make shell` from your Mac terminal, then inside the container:

```sh
mkdir -p build
riscv64-linux-gnu-as -march=rv64gc -mabi=lp64d -o build/hello.o hello.s
riscv64-linux-gnu-ld -static -o build/hello build/hello.o
qemu-riscv64 build/hello
```

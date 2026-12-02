# Advent of Code 2026 — one language per day

Docker provides the Linux toolchain. Day 1 is RISC-V assembly and runs under QEMU. Day 2 is Go and runs directly in the container.

## Run a puzzle

Start Docker Desktop and run `make toolchain` on a fresh setup or to refresh an older image. Then, from this directory:

```sh
make run 1.1    # day01/part1.s
make run 1.2    # day01/part2.s
make run 2.1    # day02/part1/main.go
make run 2.2    # day02/part2/main.go
```

Make builds the selected part as needed. Puzzle input goes to stdin; for example, add `< day02/input.txt` after saving your Day 2 input there. Starter programs print `not implemented` to stderr and exit with status 1.

Both Day 1 parts read one number from 1 to 999 per line and share their input, counting, and output routines in `day01/common.inc`. Part 1 prints the product of the three most frequent numbers; Part 2 uses the three least frequent numbers that appear. Both need at least three distinct values, and for Part 2 at least three of those values must occur fewer than 999 times each.

Try both with the sample input:

```sh
make -s run 1.1 < day01/test-input.txt
make -s run 1.2 < day01/test-input.txt
```

Use `-s` to keep build commands out of stdout. `make clean` removes generated files under `build/`.

## Format source files

Formatting runs locally (no Docker). Install Go for `gofmt` and install the pinned `asm-format` revision with Cargo:

```sh
cargo install --locked --git https://github.com/llvm-z80/asm-format.git --rev ac1717a4393b1638460ba452bf152c1cbf75c265 --bin asm-format
make format        # Format Go and RISC-V assembly in place
make format-check  # Report unformatted files without changing them
```

RISC-V `.s` and `.inc` files use the GNU assembler style in `.asm-format`.

## Execution times

Run `make time` to build both parts for all 12 days, measure each implemented part 100 times sequentially, and refresh the table below. Use `make time RUNS=10` for a shorter run.

As in [the 2025 benchmark](https://github.com/Vetleh/AdventCalendar2025#timings), the table reports the mean and sample standard deviation of wall-clock time in microseconds, and the highest peak RSS across runs (in 1024-byte units). Wall-clock time excludes builds and Docker startup but includes program startup and the timing/timeout wrappers. For RISC-V, that includes QEMU startup and the RSS is for QEMU, not the guest alone. Go runs natively in the container.

Each run reads its day's `input.txt`, or uses empty stdin if there's no input file. Parts marked `# BENCHMARK: skip` (assembly) or `// BENCHMARK: skip` (Go) are not run and show `—` in the table. Remove that line when you implement the part. A failed run or a 30-second timeout leaves the previous table intact.

<!-- timings:start -->

Runs: 100

| Day | P1 avg (µs) | P1 stdev (µs) | P1 peak RSS (KB) | P2 avg (µs) | P2 stdev (µs) | P2 peak RSS (KB) |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| day01 | 8213.55 | 3645.26 | 11476 | 7041.31 | 626.28 | 11476 |
| day02 | 2497.24 | 732.42 | 2252 | 2053.69 | 125.48 | 2256 |
| day03 | — | — | — | — | — | — |
| day04 | — | — | — | — | — | — |
| day05 | — | — | — | — | — | — |
| day06 | — | — | — | — | — | — |
| day07 | — | — | — | — | — | — |
| day08 | — | — | — | — | — | — |
| day09 | — | — | — | — | — | — |
| day10 | — | — | — | — | — | — |
| day11 | — | — | — | — | — | — |
| day12 | — | — | — | — | — | — |

<!-- timings:end -->

## Run the tools directly

Run `make shell` from your Mac terminal, then inside the container:

```sh
go version
qemu-riscv64 --version
```

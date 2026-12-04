# Day 4 — Rust

Save your puzzle input to `day04/input.txt` (Git-ignored), then run from the repository root:

| Part | Edit | Run |
| --- | --- | --- |
| 1 | [`src/bin/part1.rs`](src/bin/part1.rs) | `make run 4.1 < day04/input.txt` |
| 2 | [`src/bin/part2.rs`](src/bin/part2.rs) | `make run 4.2 < day04/input.txt` |

Run `make toolchain` once to build the Docker image with Rust. To run directly with a local Rust installation instead, use `cargo run --manifest-path day04/Cargo.toml --bin part1 < day04/input.txt` (or `--bin part2`).

The shared runner passes stdin to `solve` as `&str` and prints the answer. Return `Some(answer)` in place of `None` when your part is ready, and remove its `// BENCHMARK: skip` marker to include it in `make time`.

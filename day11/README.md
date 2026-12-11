# Day 11 — Bash

Run from the repository root. The existing Docker toolchain already includes Bash 5; no new dependencies are needed.

| Part | Edit | Run |
| --- | --- | --- |
| 1 | [`part1.sh`](part1.sh) | `make run 11.1` |
| 2 | [`part2.sh`](part2.sh) | `make run 11.2` |

Save your puzzle input as `day11/input.txt` (Git-ignored). Each script sets `input_file` to that path by default. To use a different file, run `make run 11.1 INPUT=day11/sample.txt`.

Replace the placeholder with your solution. To read the file into a variable, use `input=$(<"$input_file")`; Bash strips trailing newlines in command substitution. Print your answer to stdout with `printf '%s\n' "$answer"`. Remove `# BENCHMARK: skip` when the part is ready for `make time`.

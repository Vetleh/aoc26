# Day 5 — C

Save your puzzle input as `day05/input.txt` (Git-ignored), then run from the repository root:

| Part | Edit | Run |
| --- | --- | --- |
| 1 | [`part1.c`](part1.c) | `make run 5.1` |
| 2 | [`part2.c`](part2.c) | `make run 5.2` |

To use a different file in the checkout, pass `INPUT=day05/sample.txt` instead of redirecting stdin. The existing Docker toolchain includes a C compiler; run `make toolchain` if the image is missing.

[`read_text_file`](../utilities/file_utils.h) is copied from [AdventCalendar2025](https://github.com/Vetleh/AdventCalendar2025/tree/main/utilities). It returns a NUL-terminated buffer (or `NULL` on failure). Pass `&size` for a `size_t` byte count instead of `NULL` if you need it, and `free` the buffer when done.

Replace each starter's `not implemented` exit when you've solved it, then remove `// BENCHMARK: skip` to include that part in `make time`.
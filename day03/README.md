# Day 3 — Chisel

From the repository root:

```sh
make chisel-demo                         # Demo byte sum: 208 (not a puzzle answer)
make run 3.1                             # Uses day03/input.txt by default
make run 3.2 INPUT=day03/test-input.txt   # Override the input file
```

Day 3 runs natively, not in the RISC-V Docker container, and is excluded from `make time`. This project uses Chisel 7.17.0 (`import chisel3._`), sbt 1.12.4, and Verilator. On this Mac the launcher picks Homebrew's JDK 21 when `JAVA_HOME` is unset. Elsewhere, use a JDK and put `sbt` and `verilator` on `PATH`.

In Neovim, Metals uses the sbt build server. On a fresh checkout, generate its local configuration with `(cd day03/chisel && bash sbtw bspConfig)` before opening a Scala file.

1. Save your personal input to `day03/input.txt` (Git-ignored). Put the example in `day03/test-input.txt` if you prefer to run it from a file.
2. Implement the RTL in [`Part1.scala`](chisel/src/main/scala/aoc/Part1.scala) or [`Part2.scala`](chisel/src/main/scala/aoc/Part2.scala). Set `implemented = true` in that file when the part is ready; until then, its run reports `not implemented`.

[`StreamDemo.scala`](chisel/src/main/scala/aoc/StreamDemo.scala) shows the handshake. Consume only on `io.in.fire`; a separate beat with `end=true` marks EOF, even for an empty file. After accepting EOF, hold `io.answer.valid` and the result stable until `io.answer.fire`. Answers default to unsigned 64-bit values. The simulator times out if the module gets stuck; generated RTL and simulator logs are under `day03/chisel/build/chiselsim/`.

The default input preserves every byte, including line endings. If the puzzle is easier with tokens, parse them in [`Day03Main.scala`](chisel/src/main/scala/aoc/Day03Main.scala) and pass an `Iterator[BigInt]` of nonnegative words to `PuzzleSim.run`. Widen `PuzzleModule(inputWidth = ..., answerWidth = ...)` as needed; keep the puzzle computation in RTL.

## Waveform debugging

```sh
make run 3.1 WAVES=1
surfer '/path/from/the/Waveform/line/trace.vcd'  # brew install surfer
```

`WAVES=1` records from reset onward. Each run prints its own VCD path under the Git-ignored `day03/chisel/build/chiselsim/`, even when the simulation hits its cycle limit. The answer still goes to stdout. For a shorter trace, use `make run 3.1 WAVES=1 MAX_CYCLES=2000`; the limit includes input transfer. You can also trace `make chisel-demo` or use `INPUT=...` to pick a small fixture.

In Surfer, expand the DUT scope and add `clock`, `io_in_valid`, `io_in_ready`, `io_in_bits_end`, and `io_answer_valid`. Add your internal registers or memory-port signals next to see what changes on each rising edge.

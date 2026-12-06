# Formatting

Run `make format-check` to check the project without changing files, or `make format` to apply the same formatters in place.

| Sources | Tool |
| --- | --- |
| GNU RISC-V assembly (`.s`, `.inc`) | [`asm-format`](https://crates.io/crates/asm-format) |
| Go | `gofmt` (included with Go) |
| Rust | `cargo fmt` (`rustup component add rustfmt`) |
| C sources and headers | `clang-format` |
| Scala/Chisel and sbt build files | [Scalafmt](https://scalameta.org/scalafmt/docs/installation.html) (version pinned in `.scalafmt.conf`) |
| Bash scripts, including `sbtw` | `shfmt` |

On macOS, `brew install clang-format shfmt` provides the C and shell formatters. Put the other tools on your `PATH` for both `make` and your editor.

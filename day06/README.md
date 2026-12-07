# Day 6 — C# / .NET 10

Run from the repository root. On a fresh checkout, `make toolchain` builds the Docker image with the .NET SDK.

| Part | Edit | Run |
| --- | --- | --- |
| 1 | [`part1/Program.cs`](part1/Program.cs) | `make run 6.1` |
| 2 | [`part2/Program.cs`](part2/Program.cs) | `make run 6.2` |

Replace each placeholder with your solution. Read `day06/input.txt` and print the answer with `Console.WriteLine` directly in that part's `Program.cs`. To support `make run 6.1 INPUT=day06/sample.txt`, use `args.Length > 0 ? args[0] : "day06/input.txt"` as the input path.

Remove the `// BENCHMARK: skip` line from each part when it is ready. `make time` then measures its Release build, including .NET process startup but not build time.
# Day 8 — TypeScript

Run from the repository root. `make toolchain` adds Node.js 24 to the Docker image. Node runs the `.ts` files directly without an npm install or build step.

| Part | Edit | Run |
| --- | --- | --- |
| 1 | [`part1.ts`](part1.ts) | `make run 8.1` |
| 2 | [`part2.ts`](part2.ts) | `make run 8.2` |

Save your input as `day08/input.txt` (Git-ignored). Read it and print the answer directly in each script:

```typescript
import { readFileSync } from "node:fs";

const path = process.argv[2] ?? new URL("./input.txt", import.meta.url);
const input = readFileSync(path, "utf8");
```

To use another input, run `make run 8.1 INPUT=day08/sample.txt`. Use `console.log(...)` to print the answer. Remove `// BENCHMARK: skip` once a part is ready to include it in `make time`.

Node strips types but does not type-check. For editor types and a separate strict check, run `npm ci --prefix day08` once, then `npm --prefix day08 run typecheck`. Use syntax Node can run after stripping types (e.g. string unions instead of `enum`).
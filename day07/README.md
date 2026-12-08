# Day 7 — Python

Run from the repository root. `make toolchain` installs Python 3 in the Docker image. No pip packages or virtual environment are needed.

| Part | Edit | Run |
| --- | --- | --- |
| 1 | [`part1.py`](part1.py) | `make run 7.1` |
| 2 | [`part2.py`](part2.py) | `make run 7.2` |

Save your input as `day07/input.txt` (Git-ignored). Replace the placeholder in each script and read the input directly:

```python
from pathlib import Path
from sys import argv

path = Path(argv[1]) if len(argv) > 1 else Path(__file__).with_name("input.txt")
text = path.read_text(encoding="utf-8")
```

Print the answer with `print(...)`. To use another input, run `make run 7.1 INPUT=day07/sample.txt`.

Remove `# BENCHMARK: skip` once a part is ready. `make time` then measures it, including Python startup and input reading.
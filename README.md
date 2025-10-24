# mgrep — Mini Grep in C

A tiny, practical `grep`-like command-line tool to warm up your C fundamentals: argv parsing, file I/O, strings, dynamic memory, error handling, testing, and debugging.

---

## TL;DR

```bash
make            # dev build (with -g, warnings, sanitizers suggested)
./mgrep --help  # see options
printf 'hello\nHELLO' | ./mgrep -ni hello
./mgrep -c token file1.txt file2.txt
```

---

## Why this project?

* **Hands-on C** but with a contained surface area.
* Real UNIX-style CLI tool you can actually use.
* Forces you to manage memory, errors, and interfaces cleanly.

---

## Features (v1)

* Search for a **pattern** in one or more **files** (or **stdin**).
* Print matching lines in `file:line:content` format.
* Options:

  * `-n`  — show line numbers
  * `-i`  — case-insensitive
  * `-w`  — whole-word match
  * `-c`  — count matches (print counts instead of lines)
  * `-H`  — always show filename label
  * `-q`  — quiet; exit status only (stop on first match)
  * `--help` — usage
* Reads arbitrarily long lines via a growing buffer.
* Exit codes match `grep`: **0**=found, **1**=not found, **2**=error.

> **Non-goals (for v1):** regex engine, recursive directory walk, colored output, encoding tricks, binary files handling.

---

## Build & Run

### Dependencies

* A C17 compiler (GCC or Clang)
* `make`
* (optional) `valgrind`

### Commands

```bash
# Dev build
make

# Release build (O2, no sanitizers)
make release

# Clean
make clean
```

On macOS, you may rely on `getline(3)` if available; a simple fallback reader is included in `src/search.c`.

---

## Usage

```
Usage: mgrep [OPTIONS] PATTERN [FILE ...]
       mgrep [OPTIONS] PATTERN   # reads from stdin when no FILEs are given

Options:
  -n          Show line numbers
  -i          Case-insensitive match
  -w          Match whole words only
  -c          Print match counts instead of lines
  -H          Always show filename label (even with a single file/stdin)
  -q          Quiet: exit status only (stop on first match)
  --help      Show this help and exit

Exit status: 0 if any match found; 1 if no matches; 2 on error
```

### Examples

```bash
# Basic search on stdin
printf 'hello\nworld' | ./mgrep hello

# Case-insensitive and whole-word
printf 'hello\nHELLO!\nahello' | ./mgrep -iw hello

# Show line numbers
printf 'a\nb\nc' | ./mgrep -n b

# Count matches (stdin)
printf 'a a\na\n' | ./mgrep -c a

# Multiple files and forced labels
./mgrep -H error logs/app.log logs/sys.log

# Quiet (status only)
./mgrep -q token huge.txt && echo found || echo not-found
```

---

## Project Layout

```
./
  Makefile
  include/
    args.h
    search.h
    util.h
  src/
    main.c        # entry: parse args, drive search
    args.c        # parse flags & operands into a struct
    search.c      # line reading + matching
    util.c        # helpers (tolower copy, word boundaries, dyn buffer)
  tests/
    data/         # sample text files
    run.sh        # simple integration harness
  README.md
```

---

## Design Notes

* **Options struct** (`mgrep_opts_t`) captures CLI flags, pattern, and file list.
* **Dynamic line buffer** grows as needed to handle very long lines.
* **Matching**:

  * `-i` builds lowercase copies for comparison (stack for small / heap for large).
  * `-w` checks word boundaries at both ends of the match.
* **Performance**: naïve substring search (O(N·M)). Good enough for small/medium files. Stretch goals: POSIX regex or KMP/Boyer–Moore.
* **Error handling**: functions return int status; single cleanup path via `goto cleanup;`.

---

## Testing

Run the tiny integration suite:

```bash
make test   # or ./tests/run.sh
```

The harness exercises stdin, flags, multi-file behavior, missing files, and exit codes. Add new cases under `tests/` as you iterate.

---

## Debugging & QA

* **Sanitizers** (dev):

  ```bash
  make clean && make CFLAGS+="-fsanitize=address,undefined" && \
  ASAN_OPTIONS=detect_leaks=1 ./mgrep token file.txt
  ```
* **valgrind** (leaks/UB):

  ```bash
  valgrind --leak-check=full ./mgrep token file.txt
  ```
* **gdb** (step-through):

  ```bash
  gdb --args ./mgrep -ni token file.txt
  (gdb) layout src
  (gdb) break mgrep_stream
  (gdb) run
  (gdb) bt
  (gdb) print line
  ```

---

## Roadmap / Stretch Goals

* `-E` POSIX regex via `<regex.h>`
* Recursive `-r` directory walk (`nftw(3)` or `opendir/readdir`)
* Colored matches when output is a TTY
* Parallel scanning across files

---

## Contributing & Style

* C17, keep functions small and single-responsibility.
* Compile cleanly with `-Wall -Wextra -Werror`.
* Check every allocation for `NULL`.
* Prefer a single exit path with `goto cleanup`.

---

## License

MIT. See `LICENSE` (or choose your own and update this README).

---

## Acknowledgments

This project is a learning exercise inspired by classic UNIX `grep`. The design intentionally favors clarity and debuggability over micro-optimizations.


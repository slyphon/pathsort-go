# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`pathsort` reorders `$PATH` elements according to a TOML config file. It reads regex patterns tagged with names, then outputs a sorted, deduplicated, existence-checked PATH string to stdout. Intended to be used as `export PATH=$(pathsort)` in shell init.

Config is loaded from `~/.pathsort.toml` by default, or `$PATHSORT_CONFIG` if set. The special tag `NULL` causes matching entries to be dropped entirely.

Patterns support `$ENV_VAR` substitution (single level — no recursion). The legacy `@HOME@` syntax in `config.toml` is not what the code actually implements; the code uses standard `$VAR` syntax via `replaceEnvVars`.

## Commands

```bash
make test          # run all tests
make fmt           # gofmt -w -s .
make all           # fmt + lint + build all platform binaries into bin/
go test -v ./...   # run tests with output
go test -v -run TestFixOrdering ./internal/pathsorter/  # run a single test
go build -o bin/pathsort  # build for current platform
```

Set `PATHSORT_DEBUG=1` at runtime to enable trace-level logging.

## Code layout

- `main.go` — entry point, delegates to `cmd/pathsort`
- `cmd/pathsort/app.go` — CLI wiring: reads env, resolves config path, filters non-existent dirs from output
- `internal/pathsorter/app.go` — all the logic: config parsing, env var expansion, bucket-based sorting, dedup
- `internal/pathsorter/app_test.go` — tests (uses `testify/require`)
- `config.toml` — example/reference config (not used at runtime; runtime config is `~/.pathsort.toml`)

## Sorting algorithm

`Config.Fix()` works by bucketing: each PATH element is matched against patterns in `tag_order` sequence; first match wins, element goes into that tag's bucket. Unmatched elements go into `other`. Output is buckets concatenated in `tag_order` order, then `other`, with full-path dedup via a map throughout.

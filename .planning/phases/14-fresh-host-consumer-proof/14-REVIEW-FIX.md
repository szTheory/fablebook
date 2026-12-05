---
phase: 14-fresh-host-consumer-proof
fixed_at: 2026-12-05T00:00:00Z
review_path: .planning/phases/14-fresh-host-consumer-proof/14-REVIEW.md
iteration: 1
findings_in_scope: 6
fixed: 4
skipped: 0
status: all_fixed
---

# Phase 14: Code Review Fix Report

Scope was set by the orchestrator: WR-01, WR-02, IN-01 and IN-03 fixed; WR-03 measured only; IN-02 no change (nightly-only smoke is the recorded Q42 decision). Validation gaps G1 (= WR-01), G2 (= WR-02) and G4 (= IN-01) are covered. G3 (nightly diff of generated vs committed host) is deferred and not implemented. Verification ran in the main checkout, not a worktree. No path under `lib/`, `test/contract/` or `.github/` changed.

## Fixed

### WR-01 (G1): drift test accepted lines moved out of their block
**Files:** `test/fablebook/install_docs_test.exs`, `README.md`. **Commit:** 71cfbce.
- A fence now matches as contiguous runs of host lines (after `my_app`/`MyApp` normalisation, trimming and dropping blank lines only).
- Elisions are explicit: a `# ...` line in a README fence stands for omitted host lines. Segments between markers must each be contiguous and appear in order, and an omission may not span a `def`, `defp` or `defmodule` line. README fences for the router, `deps` and `project` gained markers, and the README prose explains the marker.
- New negative control (in memory only): `compilers:` is moved from `project/0` into `deps/0` in the host lines and the `project` fence is rejected. The existing changed-line and swapped-line controls are kept.
- Logic change, so requires human verification of the matching rules.

### WR-02 (G2): honest smoke verdict
**File:** `bin/smoke_consumer`. **Commit:** ea23cb9 (shared with IN-01 and IN-03, same file).
- Not-run steps are collected in an array. The final line starts with `smoke_consumer: pass` and ends with `; not-run: ...`. Observed: `smoke_consumer: pass (path .): dev mounts /dev/fablebook, prod has no Fablebook route, Scenario bundles with capture no-browser; not-run: mounted page render, igniter install`.
- `--checksum` outside `--hex` is a usage error (exit 2). Hex mode without it prints `checksum: not-run (...)` and lists `checksum` in the verdict.
- `test/contract` greps only the invocation strings (`--path .`, `--path unpacked`, `--hex "$V" --checksum "$SHA256"`), which are unchanged.

### IN-01 (G4): icon bundle assertion
The icon assertion requires `hero-check`, the class the generated `icon` component emits (`<span class={[@name, @class]} />`). Commit ea23cb9.

### IN-03: silent exit
The three post-wiring `grep -c` checks call `fail` with a reason. Commit ea23cb9.

## Measured, not changed

### WR-03: module timeout
`mix test test/fablebook/html/tokenizer_test.exs --slowest 5`, three runs (serial under `--slowest`), 47 tests each, all passing. The `@moduletag timeout: 2_000` is unchanged.

| Run | Slowest test | Next | Properties (oracle, round-trip) |
|---|---|---|---|
| 1 | 64.4 ms (default token cap) | 16.1 ms | 16.1 ms, 10.4 ms |
| 2 | 69.5 ms | 13.2 ms | 13.2 ms, 11.5 ms |
| 3 | 63.6 ms | 24.8 ms | 24.8 ms, 14.7 ms |

Worst single test is 69.5 ms against 2000 ms, which leaves about 1930 ms (about 29x) of headroom locally. This is a local macOS measurement only. Hosted floor and latest lane durations are not measured here.

### IN-02
No change, per the recorded Q42 decision.

## Verification
- `bash -n bin/smoke_consumer`: 0
- `mix format --check-formatted test/fablebook/install_docs_test.exs`: 0
- `mix test test/fablebook/install_docs_test.exs --warnings-as-errors`: 6 passed
- `mix credo --strict test/fablebook/install_docs_test.exs`: no issues
- `bin/smoke_consumer --path .`: exit 0, `generated-host: pass`, `committed-host: pass`, one final pass line naming the not-run steps (about 79 s)
- `bin/smoke_consumer --path . --checksum abc`: exit 2 with `--checksum applies only to --hex` and usage

_Fixer: Claude (gsd-code-fixer)_

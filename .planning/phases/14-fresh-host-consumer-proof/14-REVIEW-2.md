---
phase: 14-fresh-host-consumer-proof
reviewed: 2026-12-05T00:00:00Z
depth: standard
files_reviewed: 3
files_reviewed_list:
  - test/fablebook/install_docs_test.exs
  - bin/smoke_consumer
  - README.md
findings:
  critical: 0
  warning: 2
  info: 4
  total: 6
  necessity: 0
status: issues_found
---

# Phase 14: Code Review Report (loop 2)

**Reviewed:** 2026-12-05
**Depth:** standard
**Files Reviewed:** 3
**Status:** issues_found

## Summary

Scope: `git diff bd5c577..HEAD` for the three files. `mix test test/fablebook/install_docs_test.exs` passes (6 tests). `bash -n bin/smoke_consumer` is clean.

The original findings are resolved:
- WR-01: the contiguous-run matcher and the bounded gap reject the relocated-line control. The control is real. Without `gap_allowed?` (or with it always true) the moved `compilers:` line would be found after `defp deps do`, and the test would pass the relocated host.
- WR-02: the verdict line lists every not-run step. `--checksum` is rejected outside `--hex`. A missing `--checksum` is announced as not-run.
- IN-01: `hero-check` is a real assertion. Phoenix's `core_components` renders the icon as `<span class={[@name, @class]} />`, so the class appears in the markup.
- IN-03: the `test -eq` exits are replaced by `fail` messages.

Two weaknesses remain in the elision matcher. No critical issues.

## Warnings

### WR-01: A fence made only of `# ...` lines passes the drift test

**File:** `test/fablebook/install_docs_test.exs:113-123`
**Issue:** For a snippet that is only elision markers, `chunk_by` plus `reject` yields `segments == []`. `place([], _, _)` returns `:ok`, so `excerpt/2` returns `{:ok, lines}` and a fence with zero real host lines is "a faithful excerpt". The test that every fence is cited still passes, because a citation line only needs to precede the fence. Nothing requires a minimum amount of real content, so the elision marker can hollow a fence out.
**Fix:** Reject an empty segment list, and ideally require at least one non-elision line.
```elixir
case segments do
  [] -> {:error, "fence has no host lines"}
  _ -> case place(segments, host, :anywhere) do ... end
end
```
Add a control: `assert {:error, _} = excerpt("# ...", host)`.

### WR-02: The gap bound only forbids `def`/`defp`/`defmodule`, so elisions in def-free files and the trailing segment are effectively unbounded

**File:** `test/fablebook/install_docs_test.exs:8-9,143-146`
**Issue:** `@definition` is the only structural boundary. In `router.ex`, which has no `def`, an elision can span any number of `scope`, `pipeline` or `if` blocks. The final segment, for example `end`/`end` in the router fence, matches any later `end`/`end` pair with no constraint. Block-structure drift in that file (a mount moved into a different scope or a different `if`) is caught only where lines are contiguous across the surrounding lines. The README sentence "an omission cannot span a function definition" is accurate but narrower than "block structure is checked". `defmacro`, `defmacrop` and `defstruct` also do not match `@definition`.
**Fix:** Also treat block openers as boundaries, or track `do`/`end` nesting depth across the gap and require it to net to zero.
```elixir
@definition ~r/^(defmodule|defmacrop?|defp?|scope|pipeline|if|case) /
```
Alternatively, reject a gap whose `do`/`end` counts are unbalanced.

## Info

### IN-01: Adjacent `# ...` lines produce a literal `["# ...", "# ..."]` segment

**File:** `test/fablebook/install_docs_test.exs:116-117`
**Issue:** `Enum.chunk_by` groups consecutive markers into one chunk, but the `reject(&(&1 == [@elision]))` only removes single-marker chunks. Two adjacent markers become a segment to match literally, which fails with a confusing "first unmatched line: # ...". It fails closed, so it is not a weakness.
**Fix:** Filter with `Enum.reject(lines, &(&1 == @elision))` before chunking, or `Enum.all?(&(&1 == @elision))` in the rejection.

### IN-02: The not-run array is safe only because two entries are always appended

**File:** `bin/smoke_consumer:27,251-253`
**Issue:** Under bash 3.2 with `set -u`, `"${not_run[*]}"` on an empty array errors with "unbound variable". I reproduced this in `/bin/bash` 3.2.57. It cannot trigger today, because "mounted page render" and "igniter install" are appended unconditionally before the expansion. Removing either entry later would break the script on macOS only. The `sed 's/,/, /g'` also would corrupt any not-run label that contains a comma.
**Fix:** Use `${not_run[*]-}`, or build the list as a string. A comment is unnecessary.

### IN-03: `--checksum ""` is silently treated as "not given"

**File:** `bin/smoke_consumer:18,23,57`
**Issue:** `-n "$checksum"` cannot distinguish an empty value from an omitted flag. An empty `$EXPECTED_SHA` in a calling workflow leads to "checksum: not-run", which is honest but easy to miss in a release-gating call. The comparison is also case-sensitive. A lowercased digest fails closed, which is safe but surprising.
**Fix:** Track `checksum_given=1` in the parser and fail on an empty value. Normalise both sides with `tr A-F a-f`.

### IN-04: The README names the "drift test" in adopter-facing prose

**File:** `README.md:9`
**Issue:** The added sentence explains the `# ...` convention by referring to the repository's drift test. That is maintainer information in an adopter document. Vocabulary is fine (Scenario, no "variant") and there are no absolute home paths or PII. The `# ...` lines inside the fences are copy-pasteable as plain comments.
**Fix:** Say only that `# ...` marks host lines left out. Keep the matching rules in a comment or doc inside `install_docs_test.exs`.

---

_Reviewed: 2026-12-05_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_

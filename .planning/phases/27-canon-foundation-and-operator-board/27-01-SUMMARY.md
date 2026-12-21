---
phase: 27-canon-foundation-and-operator-board
plan: 01
subsystem: canon
tags: [frontmatter, parser, streamdata, property-testing, canon]

requires: []
provides:
  - "Fablebook.Canon.Frontmatter.parse/2 returning data, key_lines, body and body_line"
  - "Fablebook.Canon.Entry with from_frontmatter/2, validate_set/1 and sort/1"
  - "Fablebook.Test.CanonGenerators.document/0 and encode/1"
affects: [27-02, 27-03, 27-04, 27-05]

actuals:
  tokens: 9842
  tasks: 3
  commits: 4

tech-stack:
  added: []
  patterns:
    - "Line-oriented strict-subset parser with a clause-per-construct scanner and fail-closed fallthrough"
    - "Structured :canon_invalid errors carrying file, line, key, value and fix"
    - "Independent generator plus reference encoder for property round-trips"

key-files:
  created:
    - lib/fablebook/canon/frontmatter.ex
    - lib/fablebook/canon/entry.ex
    - test/support/fablebook/canon_generators.ex
    - test/fablebook/canon/frontmatter_test.exs
    - test/fablebook/canon/entry_test.exs
  modified: []

key-decisions:
  - "The parser records top-level key line numbers only; nested key lines are not tracked because every entry error names a top-level field."
  - "Unquoted ISO dates and YAML 1.1 booleans are rejected rather than guessed, matching the transparency prohibition."
  - "The entry model converts the quoted reviewed date with Date.from_iso8601/1 and keeps every other key in data unchanged."

patterns-established:
  - "Strict subset: reject unknown constructs with a precise fix instead of normalizing them"
  - "Hostile-input table asserts the exact five detail fields and a nonempty fix"
  - "500-line source guard over non-comment, non-blank lines"

requirements-completed: [CANONCORE-01]

coverage:
  - id: D1
    description: "Strict line-oriented frontmatter parser returning data, key lines, body and body line with structured :canon_invalid errors"
    requirement: CANONCORE-01
    verification:
      - kind: unit
        ref: "mix test test/fablebook/canon/frontmatter_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false
  - id: D2
    description: "Entry model validating nine kinds, required fields, basename id, quoted date, duplicates and deterministic sort"
    requirement: CANONCORE-01
    verification:
      - kind: unit
        ref: "mix test test/fablebook/canon/entry_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false
  - id: D3
    description: "Property round-trip, 20-case hostile rejection table, caps and 500-line source guard"
    requirement: CANONCORE-01
    verification:
      - kind: unit
        ref: "mix test test/fablebook/canon --warnings-as-errors"
        status: pass
    human_judgment: false

duration: 20min
completed: 2026-12-20
status: complete
---

# Phase 27 Plan 01: Strict canon frontmatter and entry model Summary

**Strict Markdown frontmatter parser and a nine-kind canon entry model with structured errors, a property round-trip, a 20-case hostile table and a 500-line source guard**

## Performance

- **Duration:** ~20 min
- **Started:** 2026-12-20T16:35:00-05:00 (session start)
- **Completed:** 2026-12-20T16:47:16-05:00
- **Tasks:** 3
- **Files modified:** 5 created, 0 modified

## Accomplishments

- `Fablebook.Canon.Frontmatter.parse/2` parses the documented subset (block maps, block lists, lists of flat maps, inline scalar lists, comments, plain/quoted scalars, integers, floats, booleans, null) and returns `%{data, key_lines, body, body_line}`.
- Every rejection carries `%Fablebook.Error{type: :canon_invalid, details: %{file, line, key, value, fix}}`; anchors, aliases, tags, block scalars, directives, flow maps, unquoted dates, YAML 1.1 booleans, duplicate keys, 3-space and tab indentation all fail closed with a specific fix.
- Caps enforced: 16 KiB frontmatter, 256 KiB body, 128 keys per block, 1000 list items, depth 3, UTF-8 and NUL checks before scanning.
- `Fablebook.Canon.Entry` loads all nine kinds, names the missing `kind`, `id`, `status`, `owner` or `reviewed`, validates the id against the file basename and the quoted date with `Date.from_iso8601/1`, rejects duplicate ids within a layer and sorts deterministically by declared kind order then id.
- `Fablebook.Test.CanonGenerators` provides an independent document generator and reference encoder; the property `parse(encode(document)) == document` runs at 100 runs.

## Task Commits

Each task was committed atomically:

1. **Task 1: End-to-end one Markdown file becomes one validated canon entry** - `4f1ba8f` (feat)
2. **Task 2: Complete the strict subset, caps and hostile rejection table** - `421d15d` (feat)
3. **Task 3: Complete all entry kinds, required-field errors, duplicates and deterministic sort** - `d8d2536` (test)
4. **Plan verification: credo refactor of scalar decoding** - `9a86f40` (refactor)

## Files Created/Modified

- `lib/fablebook/canon/frontmatter.ex` - strict line-oriented parser with caps and structured errors
- `lib/fablebook/canon/entry.ex` - entry struct, required-field validation, duplicate detection and sort
- `test/support/fablebook/canon_generators.ex` - independent valid-document generator and reference encoder
- `test/fablebook/canon/frontmatter_test.exs` - property round-trip, hostile table, caps, source guard
- `test/fablebook/canon/entry_test.exs` - nine kinds, required fields, basename, date, duplicates, 120 permutations

## Decisions Made

- The parser tracks line numbers for top-level keys only; entry errors always name a top-level field, so nested tracking would add cost with no caller.
- A plain scalar containing `: ` is rejected as ambiguous instead of being reinterpreted as a nested map.
- An empty inline list `[]` is accepted; an empty inline list item is rejected.

## Deviations from Plan

None - plan executed exactly as written.

## Verification

- `mix test test/fablebook/canon/frontmatter_test.exs test/fablebook/canon/entry_test.exs --warnings-as-errors` (task 1): 4 passed.
- `mix test test/fablebook/canon/frontmatter_test.exs --warnings-as-errors` (task 2): 32 passed (1 property, 31 tests).
- `mix test test/fablebook/canon/entry_test.exs --warnings-as-errors` (task 3): 25 passed.
- `mix test test/fablebook/canon --warnings-as-errors` (plan): 57 passed (1 property, 56 tests).
- `mix credo --strict`: no issues.
- `mix xref graph --format cycles --label compile-connected --fail-above 0`: no cycles.
- Source guard: parser at 500 total lines, within the 500 non-comment, non-blank line cap.
- `mix.exs`, `mix.lock` and `mix.floor.lock` are unchanged; no dependency was added.

## Issues Encountered

- ExUnit reserves the `@file` module attribute; test modules used `@path` instead after the collision corrupted stack traces.
- The first property run found an unquoted `Y` value read as a YAML 1.1 boolean; the reference encoder now quotes reserved words case-insensitively.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- Plans 02 and 03 can consume `Frontmatter.parse/2`, `Entry.from_frontmatter/2`, `Entry.validate_set/1` and `Entry.sort/1` without re-reading the parser.
- No blocker for the token profile, scheme manifest or layering work.

---
*Phase: 27-canon-foundation-and-operator-board*
*Completed: 2026-12-20*

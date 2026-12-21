---
phase: 27-canon-foundation-and-operator-board
plan: 02
subsystem: canon
tags: [dtcg, tokens, scheme, wcag, contrast, aliases, canonical-json]

requires:
  - phase: 27-01
    provides: "Fablebook.Canon.Frontmatter and Fablebook.Canon.Entry (no direct dependency, same phase)"
provides:
  - "Fablebook.Canon.Tokens.load/2 returning tokens, raw and digests"
  - "Fablebook.Canon.Tokens.normalize_color/1, resolve_aliases/1 and canonical/1"
  - "Fablebook.Canon.Scheme.load/2 and resolve/2 for fablebook-scheme/v1"
  - "Fablebook.Canon.Contrast.check/1, ratio/2 and relative_luminance/1"
  - "test/fixtures/canon/tokens/logistify.tokens.json (byte-identical pinned source)"
affects: [27-03, 27-04, 29]

actuals:
  tokens: 24926
  tasks: 3
  commits: 3
  plan_head_before: 5c66a582261662e4372352782acfed0ec69a76e0
  plan_head_after: aca433e7da0133d9cb0cd1c94bf973f814557d93

tech-stack:
  added: []
  patterns:
    - "Bounded JSON traversal with inherited group metadata and a raw tree retained for canonical bytes"
    - "Alias resolution against a merged token map with a visited set and a link cap"
    - "Scheme validation against the token map by role path and token type"
    - "WCAG 2.2 recomputation compared to the source annotation within a tolerance"

key-files:
  created:
    - lib/fablebook/canon/tokens.ex
    - lib/fablebook/canon/scheme.ex
    - lib/fablebook/canon/contrast.ex
    - test/fixtures/canon/tokens/tracer.tokens.json
    - test/fixtures/canon/tokens/logistify.tokens.json
    - test/fixtures/canon/tokens/synthetic.tokens.json
    - test/fixtures/canon/tokens/synthetic-cycle.tokens.json
    - test/fixtures/canon/tokens/scheme.json
    - test/fablebook/canon/tokens_test.exs
    - test/fablebook/canon/scheme_test.exs
    - test/fablebook/canon/contrast_test.exs
  modified: []

key-decisions:
  - "Token, scheme and contrast report maps use string keys from JSON; the pinned shapes name JSON keys, not atoms."
  - "Contrast.check/1 validates every pair present; the real-fixture test asserts the exact eight ids, so the one-pair tracer fixture stays valid."
  - "The two-link alias cycle lives in synthetic-cycle.tokens.json because a cycle in the alias/extensions fixture would make every load fail."
  - "Task 3 changed scheme.ex, scheme.json and the tests; contrast.ex was already complete from the tracer."

patterns-established:
  - "Raw tree retained beside normalized tokens so $extensions round-trip through the single bundle encoder"
  - "Fail-closed profile: unknown $type, unknown $ key, out-of-range component, wrong value shape and a present resolver all error"
  - "Resolver presence is checked before the scheme file is read"

requirements-completed: [CANONCORE-02]

coverage:
  - id: D1
    description: "DTCG token reader with object and string colors, group inheritance, $extensions, aliases, caps and canonical bytes"
    requirement: CANONCORE-02
    verification:
      - kind: unit
        ref: "mix test test/fablebook/canon/tokens_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false
  - id: D2
    description: "fablebook-scheme/v1 manifest validation, role resolution and resolver fail-closed"
    requirement: CANONCORE-02
    verification:
      - kind: unit
        ref: "mix test test/fablebook/canon/scheme_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false
  - id: D3
    description: "WCAG 2.2 contrast recomputation for the eight declared pairs in both schemes"
    requirement: CANONCORE-02
    verification:
      - kind: unit
        ref: "mix test test/fablebook/canon/contrast_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false

duration: 15min
completed: 2026-12-20
status: complete
---

# Phase 27 Plan 02: DTCG token profile, scheme manifest and WCAG contrast Summary

**A bounded DTCG reader with object colors, `$extensions` round-trip, alias resolution and a verbatim pinned source, plus a six-group scheme manifest and eight recomputed contrast pairs**

## Performance

- **Duration:** ~15 min
- **Started:** 2026-12-20T21:53:16Z
- **Completed:** 2026-12-20T22:07:58Z
- **Tasks:** 3
- **Files modified:** 11 created, 0 modified

## Accomplishments

- `Fablebook.Canon.Tokens.load/2` reads one or more token files, inherits group `$type`/`$description`/`$extensions`/`$deprecated`, normalizes object and string colors to `%{color_space, components, alpha, hex, css}`, returns `%{tokens, raw, digests}` and resolves aliases against `opts[:resolve_against]`.
- The profile fails closed on an out-of-range srgb component or alpha, a hex that disagrees with its components by more than 1/255, an unknown `$type` or `$` key, a wrong value shape, a file over 1 MiB, depth over 32, more than 10,000 tokens, an alias cycle and an alias chain over 16 links.
- `$extensions` survive structurally with group inheritance and as canonical sorted-key bytes from the existing `Fablebook.Bundle.JSON.encode/1`; `Tokens.canonical(raw)` is exactly that encoder.
- The pinned source is copied byte for byte to `test/fixtures/canon/tokens/logistify.tokens.json`; its SHA-256 is `dd923fffd0ed104d664f3178d4beed106131c697d3c2601b54a7efdfa8b8a563`.
- `Fablebook.Canon.Scheme.load/2` validates `fablebook-scheme/v1`, the `light`/`dark` schemes, the six groups, identical role key sets, every role path and the token type per group, and fails closed on any `*.resolver.json` with the exact deferred fix.
- `Fablebook.Canon.Contrast.check/1` recomputes all 16 source ratios with WCAG 2.2 relative luminance, checks each stated value within 0.05 and each documented minimum, and returns the pinned report shape.

## Task Commits

Each task was committed atomically:

1. **Task 1: Load one token file, resolve one scheme role and recompute one contrast pair** - `d0437ec` (feat)
2. **Task 2: Complete the token profile, extensions round trip, aliases and caps** - `9812c0f` (feat)
3. **Task 3: Complete the scheme manifest, resolver fail-closed and the eight contrast pairs** - `aca433e` (feat)

## Files Created/Modified

- `lib/fablebook/canon/tokens.ex` - DTCG profile, color normalization, alias resolution and canonical bytes
- `lib/fablebook/canon/scheme.ex` - `fablebook-scheme/v1` validation, role resolution and resolver fail-closed
- `lib/fablebook/canon/contrast.ex` - WCAG 2.2 luminance, ratio and the eight-pair report
- `test/fixtures/canon/tokens/logistify.tokens.json` - byte-identical pinned source token file
- `test/fixtures/canon/tokens/tracer.tokens.json` - small end-to-end token and contrast fixture
- `test/fixtures/canon/tokens/synthetic.tokens.json` - group inheritance, `$extensions` and an alias
- `test/fixtures/canon/tokens/synthetic-cycle.tokens.json` - two-link alias cycle
- `test/fixtures/canon/tokens/scheme.json` - the 18 color roles plus font, type, space, radius and motion
- `test/fablebook/canon/tokens_test.exs` - source hash, types, extensions, aliases, bounds, caps and annotations
- `test/fablebook/canon/scheme_test.exs` - both schemes, identical keys, missing role/path/type and resolver fail-closed
- `test/fablebook/canon/contrast_test.exs` - all 16 ratios, the eight minimums and failure paths

## Decisions Made

- Report and role maps use string keys because every key originates in JSON; the plan's `group`/`role`/`pair`/`scheme` placeholders are data keys, not atoms.
- `Contrast.check/1` validates the pairs present in the token set. The real fixture test pins the exact eight ids; the tracer fixture keeps one pair so the tracer stays small.
- The alias `value` retains the full `"{target}"` string, `alias` holds the target path and `resolved` holds the normalized target value; the resolved target's type fills a missing alias type.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Split the alias cycle into its own synthetic fixture**
- **Found during:** Task 2 (Complete the token profile)
- **Issue:** The plan asked for one `synthetic.tokens.json` holding group inheritance, `$extensions`, an alias and a two-link cycle. `Tokens.load/2` resolves aliases, so a cycle in that file would make every load fail and block the `$extensions` and alias coverage.
- **Fix:** Kept `synthetic.tokens.json` cycle-free and added `synthetic-cycle.tokens.json` for the cycle test.
- **Files modified:** `test/fixtures/canon/tokens/synthetic.tokens.json`, `test/fixtures/canon/tokens/synthetic-cycle.tokens.json`
- **Verification:** `mix test test/fablebook/canon/tokens_test.exs --warnings-as-errors`
- **Committed in:** `9812c0f` (Task 2 commit)

**2. [Rule 2 - Missing critical coverage] Extended task 1's tracer fixture with the dark body pair**
- **Found during:** Task 1 (End-to-end tracer)
- **Issue:** `Contrast.check/1` requires both schemes per pair; the tracer fixture as described had only the light body pair.
- **Fix:** Added dark night/fog tokens and the dark body pair at 13.49 so the tracer exercises the same both-schemes contract the real fixture uses.
- **Files modified:** `test/fixtures/canon/tokens/tracer.tokens.json`
- **Verification:** `mix test test/fablebook/canon/contrast_test.exs --warnings-as-errors`
- **Committed in:** `d0437ec` (Task 1 commit)

---

**Total deviations:** 2 auto-fixed (1 blocking, 1 missing coverage)
**Impact on plan:** Both keep the plan's gates intact; no scope creep and no dependency change.

## Issues Encountered

- `JSON.decode/1` returns `{:ok, term}` in Elixir 1.20.4, so the reader matches the tuple rather than the raw term.
- `Enum.min_max/1` returns `{min, max}`; the first contrast ratio was inverted until the assignment was corrected.
- `mix credo --strict` reports no issues but intermittently leaves two unrelated contract test files unparsed within its time allotment; the plan's files are parsed and clean.
- The full canon suite intermittently fails plan 01's frontmatter property with a `StreamData.TooManyDuplicatesError` from `test/support/fablebook/canon_generators.ex`; this is a pre-existing generator flake, not this plan's code. It is logged in `deferred-items.md` and left unfixed per the scope boundary.

## Verification

- `mix test test/fablebook/canon/tokens_test.exs test/fablebook/canon/scheme_test.exs test/fablebook/canon/contrast_test.exs --warnings-as-errors` (task 1): 9 passed at task time; final re-run 40 passed.
- `shasum -a 256 test/fixtures/canon/tokens/logistify.tokens.json | cut -d' ' -f1 | grep -qx "dd923fffd0ed104d664f3178d4beed106131c697d3c2601b54a7efdfa8b8a563"` (task 2): exit 0.
- `mix test test/fablebook/canon/tokens_test.exs --warnings-as-errors` (task 2): 24 passed.
- `mix test test/fablebook/canon/scheme_test.exs test/fablebook/canon/contrast_test.exs --warnings-as-errors` (task 3): 16 passed.
- `mix test test/fablebook/canon --warnings-as-errors` (plan): 97 passed (1 property, 96 tests) on the final run. One earlier run hit a pre-existing plan 01 generator flake (see `deferred-items.md`); this plan's tests passed on every run.
- `mix credo --strict`: no issues.
- `mix format --check-formatted`: clean.
- `mix.exs`, `mix.lock` and `mix.floor.lock` are unchanged; no dependency was added.
- No write call exists in `tokens.ex`; the source fixture is read only.

## Threat Model Coverage

- T-27-06: srgb components and alpha are bounded to 0..1.
- T-27-07: the hex is verified against the components within 1/255.
- T-27-08: file, depth and token caps plus alias cycle detection and the 16-link cap.
- T-27-09: a present `*.resolver.json` fails closed with the deferred fix.
- T-27-10: every declared pair is recomputed with WCAG 2.2 and checked against its minimum and stated value.

## Known Stubs

None.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- Plan 03 can call `Tokens.load/2`, `Tokens.resolve_aliases/1`, `Scheme.load/2`, `Scheme.resolve/2` and `Contrast.check/1` against the real canon without re-reading the profile rules.
- `digests` is keyed by the loaded file path so `Catalog.membership/1` can prefix canon content digests in Plan 03.
- No blocker for layering, provenance or the Catalog integration.

---
*Phase: 27-canon-foundation-and-operator-board*
*Completed: 2026-12-20*

## Self-Check: PASSED

- All 11 created files exist.
- Task commits `d0437ec`, `9812c0f` and `aca433e` are ancestors of HEAD.

---
phase: 27-canon-foundation-and-operator-board
plan: 03
subsystem: canon
tags: [canon, layers, provenance, catalog, logistify, tokens, scheme, contrast]

requires:
  - phase: 27-01
    provides: "Fablebook.Canon.Frontmatter.parse/2, Entry.from_frontmatter/2, Entry.validate_set/1 and Entry.sort/1"
  - phase: 27-02
    provides: "Fablebook.Canon.Tokens.load/2, Scheme.load/2 and Contrast.check/1"
provides:
  - "Fablebook.Canon with load/1, the pinned resolved struct and the single filesystem boundary"
  - "Fablebook.Canon.Layers.merge/2 with Markdown and token waiver enforcement"
  - "Fablebook.Canon.Provenance.load/2 and verify/2 with path safety and per-file SHA-256"
  - "Catalog canon declaration, canon key, %Error{} pass-through and canon membership digests"
  - "The real hosts/operator/design brand and product canon, provenance and four-file font allowlist"
affects: [27-04, 27-05, 29]

actuals:
  tokens: 34542
  tasks: 4
  commits: 5
  plan_head_before: 08ab6bd36379c43d88a0dc1f9af5ed4f45876b29
  plan_head_after: 2c2055d8d272d24e237b86fdc297e1a96d74d888

tech-stack:
  added: []
  patterns:
    - "One caller-facing filesystem boundary: Canon.load/1 reads only checked-in canon roots and provenance.json"
    - "Brand-then-product layering with product precedence, waiver enforcement and no deletion syntax"
    - "Host-root-relative provenance paths verified with Path.safe_relative semantics plus a component-wise lstat walk"
    - "Catalog error pass-through keeps %Fablebook.Error{} before the atom catch-all"

key-files:
  created:
    - lib/fablebook/canon.ex
    - lib/fablebook/canon/layers.ex
    - lib/fablebook/canon/provenance.ex
    - test/support/fablebook/canon_fixtures.ex
    - test/fixtures/canon/**
    - test/fablebook/canon/layers_test.exs
    - test/fablebook/canon/provenance_test.exs
    - test/fablebook/canon/catalog_integration_test.exs
    - hosts/operator/design/**
    - hosts/operator/priv/static/assets/fonts/logistify/**
    - hosts/operator/test/canon_test.exs
  modified:
    - lib/fablebook/catalog.ex
    - hosts/operator/storybook/operator_book.ex

key-decisions:
  - "Canon.load/1 is the only runtime reader; a source scan forbids .cache, brand_sources and every write call in lib/fablebook/canon.ex and lib/fablebook/canon/**."
  - "A missing token file fails :canon_invalid through Scheme.load's missing-role error; malformed token content stays :invalid_token_set."
  - "normalize_book/2's else binds the whole {:error, %Error{}} tuple; binding only the inner struct silently collapsed :path_rejected to :invalid_attrs."
  - "Provenance notices require a 'not cleared' phrase rather than the exact host copy, so fixtures and the host share one schema."
  - "Fixture Books are static support modules; runtime Module.concat was replaced to satisfy the UnsafeToAtom credo check."
  - "The public Canon.t uses struct() for entries so ExDoc does not reference a @moduledoc false module."

patterns-established:
  - "Waivers are required for every product override: Markdown waiver.reason for entries, product/waivers.json for token paths"
  - "Canon digests are keyed by cwd-relative path and prefixed canon: in Catalog.membership/1"
  - "Provenance hashes and the four-file font allowlist are asserted in the host canon test"

requirements-completed: [CANONCORE-03, LOGCANON-01]

coverage:
  - id: D1
    description: "Canon.load/1, Layers.merge/2, Provenance.load/2 and verify/2 with the Catalog canon key and error pass-through"
    requirement: CANONCORE-03
    verification:
      - kind: integration
        ref: "mix test test/fablebook/canon/layers_test.exs test/fablebook/canon/provenance_test.exs test/fablebook/canon/catalog_integration_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false
  - id: D2
    description: "Real Logistify brand and product canon, scheme, contrast, provenance and four-file font allowlist"
    requirement: LOGCANON-01
    verification:
      - kind: integration
        ref: "cd hosts/operator && MIX_ENV=test mix test test/canon_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false

duration: 32min
completed: 2026-12-20
status: complete
---

# Phase 27 Plan 03: Canon layering, provenance, Catalog integration and host canon Summary

**A single-boundary canon loader that layers the real Logistify brand canon under a waived product canon, exposes it on the Catalog, and verifies provenance without touching the ignored source cache**

## Performance

- **Duration:** ~32 min
- **Started:** 2026-12-20T22:20:06Z
- **Completed:** 2026-12-20T22:52:04Z
- **Tasks:** 4
- **Files changed:** 61 (3,985 insertions, 7 deletions)

## Accomplishments

- `Fablebook.Canon.load/1` reads the checked-in brand and product roots, parses every Markdown entry, loads brand tokens and the product override, resolves the scheme and eight contrast pairs, verifies provenance, and returns the pinned struct with cwd-relative digests.
- `Fablebook.Canon.Layers.merge/2` gives product precedence on `{kind, id}` and token paths, requires a nonempty Markdown waiver for entry overrides and a matching `product/waivers.json` reason for token overrides, and keeps brand entries with no product counterpart.
- `Fablebook.Canon.Provenance.load/2` and `verify/2` validate `fablebook-canon-provenance/v1`, a 40-hex commit, relative safe paths, the name-not-cleared notice, and every listed SHA-256 under the host-root base while rejecting absolute, `.`, `..`, NUL and symlinked paths.
- The Catalog gains `canon:` normalization, `load_canon/1` in the build pipeline, the `%Error{}` pass-through, and `"canon:"`-prefixed membership digests; `stop_metadata/3` is unchanged.
- The real `hosts/operator/design/**` canon carries twelve terms, voice, two tone channels, five rules, the Twin, the byte-identical token file, the scheme manifest, the product persona, job, section, five-step journey and a waived rule and token override.
- The two `.woff2` subsets and both OFL texts are copied into `hosts/operator/priv/static/assets/fonts/logistify/` with host-root-relative provenance; the pre-existing Schibsted Grotesk files are untouched.
- `hosts/operator/test/canon_test.exs` asserts the inventory, statuses, scheme roles, product heading override, eight contrast pairs, provenance hashes, font allowlist, notice, missing-file failure and Twin UTF-8 round trip.

## Task Commits

Each task was committed atomically:

1. **Task 1: End-to-end a fixture Book declaration becomes a Catalog with a resolved canon** - `47d657d` (feat)
2. **Task 2: Complete waivers, provenance verification, membership digests, path safety and concurrency** - `4e3ef6a` (feat)
3. **Task 3: Author the real host brand and product canon data, fonts and provenance** - `64e0eef` (feat)
4. **Task 4: Wire the Book canon declaration and assert the host canon** - `83e9796` (feat)
5. **Verification refactor: static fixture Books and a public entry type** - `2c2055d` (refactor)

## Files Created/Modified

- `lib/fablebook/canon.ex` - resolved struct, `load/1`, path safety, token/waiver/provenance orchestration and digests
- `lib/fablebook/canon/layers.ex` - brand/product merge with entry and token waiver enforcement
- `lib/fablebook/canon/provenance.ex` - schema validation, host-root path safety and SHA-256 verification
- `lib/fablebook/catalog.ex` - canon type, `normalize_canon/1`, `load_canon/1`, `canon_digests/1`, `%Error{}` pass-through
- `test/support/fablebook/canon_fixtures.ex` - static canon, canon-less, malformed, membership and path-safety fixture Books
- `test/fixtures/canon/**` - fixture brand and product canon, waived product override, waivers and provenance
- `test/fablebook/canon/{layers,provenance,catalog_integration}_test.exs` - waiver, provenance, membership, stop-metadata, path-safety, ordering, concurrency and source-scan tests
- `hosts/operator/design/**` - the real brand and product canon, `provenance.json` and `product/waivers.json`
- `hosts/operator/priv/static/assets/fonts/logistify/**` - two woff2 subsets and both OFL texts
- `hosts/operator/storybook/operator_book.ex` - `canon: [brand: "design/brand", product: "design/product"]`
- `hosts/operator/test/canon_test.exs` - host canon inventory, scheme, contrast, provenance, font, notice, missing-file and UTF-8 assertions

## Decisions Made

- A missing token file surfaces `:canon_invalid` through `Scheme.load/2`'s missing-role error; malformed token content remains `:invalid_token_set`.
- `normalize_book/2`'s else binds the whole `{:error, %Error{}}` tuple. Binding only the inner struct collapsed `:path_rejected` to `:invalid_attrs`; a probe found it before commit.
- Provenance notices require a "not cleared" phrase, not the exact host sentence, so the fixture and host share one schema.
- Fixture Books are static support modules; runtime `Module.concat` was replaced after `mix ci` flagged `UnsafeToAtom`.
- The public `Canon.t` uses `struct()` for entries so ExDoc does not reference the hidden `Entry` module.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Preserved the whole canon error tuple in `normalize_book/2`**
- **Found during:** Task 2 (path-safety test)
- **Issue:** `{:error, %Error{} = error} -> error` bound only the inner struct, so `build_raw/2` received a bare `%Error{}` and fell through to `:invalid_attrs`.
- **Fix:** Changed the clause to `{:error, %Error{}} = error -> error`.
- **Files modified:** `lib/fablebook/catalog.ex`
- **Commit:** `4e3ef6a`

**2. [Rule 1 - Bug] Removed the hidden-module reference from the public type**
- **Found during:** Plan verification (`mix ci` docs step)
- **Issue:** `Canon.t` referenced `Fablebook.Canon.Entry.t()`, but `Entry` is `@moduledoc false`, so `mix docs --warnings-as-errors` failed.
- **Fix:** Typed entries as `[struct()]`.
- **Files modified:** `lib/fablebook/canon.ex`
- **Commit:** `2c2055d`

**3. [Rule 3 - Blocking] Replaced runtime `Module.concat` fixture Books**
- **Found during:** Plan verification (`mix ci` credo step)
- **Issue:** The `UnsafeToAtom` check rejected runtime module creation in the integration test.
- **Fix:** Added static fixture Book modules for the malformed, membership and path-safety cases.
- **Files modified:** `test/support/fablebook/canon_fixtures.ex`, `test/fablebook/canon/catalog_integration_test.exs`, `hosts/operator/test/canon_test.exs`
- **Commit:** `2c2055d`

## Issues Encountered

- The fixture provenance hashes had to be recomputed after adding the product token override; the second hash is recorded in `test/fixtures/canon/provenance.json`.
- The telemetry handler in the stop-metadata test logs an informational telemetry message about a local function handler; the assertion still passes.

## Verification

- `mix test test/fablebook/canon/catalog_integration_test.exs --warnings-as-errors` (Task 1): 3 passed.
- `mix test test/fablebook/canon/layers_test.exs test/fablebook/canon/provenance_test.exs test/fablebook/canon/catalog_integration_test.exs --warnings-as-errors` (Task 2): 23 passed.
- `mix test test/fablebook/canon --warnings-as-errors`: 120 passed (1 property, 119 tests).
- Task 3 shell checks: token hash matches `dd923fff...a8b8a563`; woff2 sizes 90,096 and 22,392; exactly four files in `fonts/logistify/`; provenance declares `fablebook-canon-provenance/v1`; at least four `priv/static/assets/fonts/logistify/` provenance paths.
- `cd hosts/operator && MIX_ENV=test mix test test/canon_test.exs --warnings-as-errors` (Task 4): 12 passed.
- `grep -c "canon:" hosts/operator/storybook/operator_book.ex`: 1.
- `mix ci`: 1437 passed (34 properties, 1403 tests), 10 excluded, exit 0.
- No `.cache` or `brand_sources` reference exists in `lib/fablebook/canon.ex` or `lib/fablebook/canon/**`; the source-scan test asserts it.
- The full host suite was intentionally not run: the `canon:` declaration shifts compiled line numbers, so the manifest fixtures, `bulk_reassignment.json` and the `catalog_reload_test.exs` position pin are left stale for Plan 04 Task 3.

## Threat Model Coverage

- T-27-11: `Layers.merge/2` requires a Markdown waiver for entry overrides and a `waivers.json` entry for token overrides.
- T-27-12: `Canon.load/1` is the single reader; the source scan forbids cache references and writes.
- T-27-13: `Provenance.verify/2` recomputes every SHA-256 and requires the pinned commit.
- T-27-14: `Catalog.normalize_build_result/1` preserves `%Error{}` details.
- T-27-15: The host test asserts the four-file font allowlist and the untouched Schibsted files.
- T-27-16: The Book description and provenance both carry the name-not-cleared notice.

## Known Stubs

None.

## Deferred / Intentional Stale Outputs

- `hosts/operator/test/fixtures/manifest/*.json`, `hosts/operator/test/fixtures/bundles/bulk_reassignment.json` and the `catalog_reload_test.exs` position pin (28) are intentionally stale until Plan 04 Task 3 makes the final `operator_book.ex` edit and regenerates them with a `Recorded-Output-Change:` trailer.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- Plan 04 can build the dispatch board against a Book whose canon already loads.
- Plan 05 can scaffold `bin/verify_canon` against `Fablebook.Canon.load/1` and the checked-in provenance.

## Self-Check: PASSED

- All created library, fixture, host canon, font and test files exist.
- Task commits `47d657d`, `4e3ef6a`, `64e0eef`, `83e9796` and `2c2055d` are ancestors of HEAD.
- `mix ci` and the host canon test are green.

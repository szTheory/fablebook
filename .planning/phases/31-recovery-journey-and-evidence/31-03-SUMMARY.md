---
phase: 31-recovery-journey-and-evidence
plan: 03
subsystem: testing
tags: [canon-fixture, journey, vanilla-host, routes, session, provenance, red-window]

requires:
  - phase: 31-recovery-journey-and-evidence
    plan: 01
    provides: catalog.journeys and the fail-closed journey resolver
  - phase: 31-recovery-journey-and-evidence
    plan: 02
    provides: the /journeys/:journey_id canon detail route and BookLive :journey_detail

provides:
  - a minimal host-owned long_names_canon fixture with valid scheme, eight contrast pairs and verified provenance
  - the vanilla long-names Book resolving a two-step canon Journey with the deliberately long step titles
  - the LongNames session and Journey detail routes in both vanilla routers

affects: [31-04, 31-05]

actuals:
  tokens: 12601
  tasks: 2
  commits: 2
  plan_head_before: 2cc35633651727adcf90c032f42680e5d7e9814c
  plan_head_after: e9a669e79831ba7ef785aafdb6cdbbbd96c16870

tech-stack:
  added: []
  patterns:
    - "Host-owned test canon fixture: copied tokens plus real provenance hashes under test/fixtures"
    - "Test-only session module that returns only book, asset_base, csp_nonce_assign_key and csp_nonce"

key-files:
  created:
    - hosts/vanilla/test/fixtures/long_names_canon/brand/tokens/scheme.json
    - hosts/vanilla/test/fixtures/long_names_canon/brand/tokens/long-names.tokens.json
    - hosts/vanilla/test/fixtures/long_names_canon/provenance.json
    - hosts/vanilla/test/fixtures/long_names_canon/product/journeys/long-names.md
    - hosts/vanilla/test/fixtures/long_names_canon/product/personas/persona-driver.md
    - hosts/vanilla/test/fixtures/long_names_canon/product/jobs/job-driver.md
    - hosts/vanilla/test/vanilla_web/long_names_canon_test.exs
  modified:
    - hosts/vanilla/test/support/long_names.ex
    - hosts/vanilla/lib/vanilla_web/router.ex

key-decisions:
  - "Copy the operator scheme and token file into the fixture so every declared role and all eight contrast pairs resolve without inventing new values."
  - "Write each step's scenario reference from the compiled __fablebook_story__/0 id, not a name-derived guess."
  - "Mirror the main router's Book routes in a test-only live_session that carries no preview data."

patterns-established:
  - "Fixture canon provenance: hashes computed from the checked-in files, paths relative to hosts/vanilla/test/fixtures."

requirements-completed: [RECOVERY-03]

coverage:
  - id: D1
    description: "The vanilla long-names Book resolves a two-step canon Journey whose step titles are the two deliberately long titles and whose Scenarios are title_only and with_subtitle on the compiled Story id."
    requirement: RECOVERY-03
    verification:
      - kind: integration
        ref: "hosts/vanilla/test/vanilla_web/long_names_canon_test.exs#the long-names Book resolves a two-step canon Journey with the long step titles"
        status: pass
    human_judgment: false
  - id: D2
    description: "The fixture canon loads with a light/dark scheme, all eight contrast pairs for both schemes, and provenance whose hashes match the checked-in files and whose notice says the name is not cleared."
    requirement: RECOVERY-03
    verification:
      - kind: integration
        ref: "hosts/vanilla/test/vanilla_web/long_names_canon_test.exs#the fixture canon loads with the scheme, all eight contrast pairs and verified provenance"
        status: pass
    human_judgment: false
  - id: D3
    description: "Every screen Scenario on the long Story cites persona-driver and job-driver, so build_coverage/2 passes once the Book has canon."
    requirement: RECOVERY-03
    verification:
      - kind: integration
        ref: "hosts/vanilla/test/vanilla_web/long_names_canon_test.exs#every screen Scenario on the long Story cites the persona and the job"
        status: pass
    human_judgment: false
  - id: D4
    description: "Both vanilla routers declare the Journey detail route before the book catch-all, and the LongNames session supplies only the four documented keys."
    requirement: RECOVERY-03
    verification:
      - kind: integration
        ref: "hosts/vanilla/test/vanilla_web/long_names_canon_test.exs#both routers declare the Journey detail route before the book catch-all"
        status: pass
      - kind: integration
        ref: "hosts/vanilla/test/vanilla_web/long_names_canon_test.exs#the LongNames session supplies only the four documented keys"
        status: pass
      - kind: other
        ref: "bin/verify_vanilla_host (55 passed, 11 excluded)"
        status: pass
    human_judgment: false

duration: 4min
completed: 2026-12-23
status: complete
---

# Phase 31 Plan 03: Long-names canon Journey fixture Summary

**The vanilla long-names Book now resolves a real two-step canon Journey with the deliberately long step titles, through a test-only session and Journey detail route in both routers**

## Performance

- **Duration:** 4 min
- **Started:** 2026-12-23T00:34:44Z
- **Completed:** 2026-12-23T00:38:12Z
- **Tasks:** 2
- **Files modified:** 9

## Accomplishments

- Created `hosts/vanilla/test/fixtures/long_names_canon/` with the copied scheme and token file, three product entries, and a `provenance.json` whose hashes match the checked-in files.
- Declared `canon: [brand: …, product: …]` on `VanillaWeb.LongNamesBook`, added the `title_only` and `with_subtitle` Scenarios with the two deliberately long titles, and cited `persona-driver` and `job-driver` on every Scenario.
- Added `VanillaWeb.Book.LongNamesSession` and the `/journeys/:journey_id` detail route to both the test-only `VanillaWeb.LongNamesRouter` and the main vanilla `live_session`, each before its `*rest` fallback.
- Proved the fixture resolution, canon validity, citation completeness, route ordering and session key set in `long_names_canon_test.exs`.

## Task Commits

Each task was committed atomically:

1. **Task 1: Resolve the long-names canon Journey end to end** - `fb1e5aa` (feat)
2. **Task 2: Add the LongNames session and both Journey detail routes** - `e9a669e` (feat)

**Plan metadata:** see the final docs commit.

## Files Created/Modified

- `hosts/vanilla/test/fixtures/long_names_canon/brand/tokens/scheme.json` - copied scheme mapping every role for light and dark
- `hosts/vanilla/test/fixtures/long_names_canon/brand/tokens/long-names.tokens.json` - copied tokens, including all eight contrast pairs
- `hosts/vanilla/test/fixtures/long_names_canon/provenance.json` - synthetic source, real file hashes, not-cleared notice
- `hosts/vanilla/test/fixtures/long_names_canon/product/journeys/long-names.md` - two-step Journey with the long step titles
- `hosts/vanilla/test/fixtures/long_names_canon/product/personas/persona-driver.md` - cited persona
- `hosts/vanilla/test/fixtures/long_names_canon/product/jobs/job-driver.md` - cited job
- `hosts/vanilla/test/support/long_names.ex` - canon declaration, three cited Scenarios and `VanillaWeb.Book.LongNamesSession`
- `hosts/vanilla/lib/vanilla_web/router.ex` - LongNamesRouter detail route and main `live_session` detail route
- `hosts/vanilla/test/vanilla_web/long_names_canon_test.exs` - fixture resolution, canon validity, citation, route and session assertions

## Decisions Made

- Copied the operator scheme and token file rather than writing a smaller token set, so every declared role and all eight contrast pairs resolve without new color values.
- Read the compiled Story id from `__fablebook_story__/0` before writing the step references; the resolver confirms it, and the test pins it.
- Kept the fixture provenance source synthetic while hashing the real checked-in files, so `Canon.load/1` verifies content rather than a placeholder.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None.

## Red Window (recorded honestly)

- The browser `e2e` leg stays red through this plan. The childless sidebar switch in 31-02 removed the `.scenario-link` target the vanilla browser assertions use, and this plan restores only `.journey-link` through the canon Journey. `bin/verify_e2e` was **not run** (Node/Playwright browser lane); it is recorded as expected red, never as a pass. 31-04 repoints the browser tests, and the phase PR must not merge while `e2e` is red.
- Local non-browser verification is green: `bin/verify_vanilla_host` (55 passed, 11 excluded) and the targeted `long_names_canon_test.exs` (5 passed).

## Known Stubs

None.

## Verification

- `cd hosts/vanilla && MIX_ENV=test mix test test/vanilla_web/long_names_canon_test.exs --warnings-as-errors` green (5 passed).
- `bin/verify_vanilla_host` green (55 passed, 11 excluded; deps check, hex audit, dev/test compile, host tests).
- `git diff` from the plan base touches no `test/contract/**` or `test/planning/**` path.

## Self-Check: PASSED

- Verified the fixture canon, support, router and test files exist.
- Verified commits `fb1e5aa` and `e9a669e` are ancestors of HEAD.

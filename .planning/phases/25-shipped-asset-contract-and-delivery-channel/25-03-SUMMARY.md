---
phase: 25-shipped-asset-contract-and-delivery-channel
plan: 03
subsystem: assets
tags: [elixir, exunit, contract-tests, css, chrome-assets, drift-check]

requires: [25-02]
provides:
  - "Authored chrome stylesheet at assets/css/fablebook.css and a byte-identical priv/static/fablebook.css"
  - "bin/build_chrome_assets byte-copy command"
  - "CSS content contract (ASSET-02) and authored/committed drift contract (ASSET-06)"
affects: [25-04, 26]

actuals:
  tokens: 12337
  tasks: 2
  commits: 2
  plan_head_before: 43b7276c1c96c4deb095bfe17963b4db8a48f242
  plan_head_after: d20c57192b80931cb733c753e4994f4461899dd2

tech-stack:
  added: []
  patterns:
    - "Authored assets/ copied byte-for-byte to priv/static with a drift test instead of a build tool (ADR 0005 amendment)"
    - "Base element re-expressions scoped under .ui-catalog via :where() so host resets cannot remove them and specificity stays below chrome rules"
    - "Drift glob over assets/css/*.css and assets/js/*.js so the JS pair is covered automatically when plan 04 adds it"

key-files:
  created:
    - assets/css/fablebook.css
    - priv/static/fablebook.css
    - bin/build_chrome_assets
    - test/contract/asset_css_content_test.exs
    - test/contract/asset_drift_test.exs
  modified: []

key-decisions:
  - "Scope the focus-visible re-expression under .ui-catalog only, so .canvas-document's first occurrence stays in the chrome block and the preserved-rule-order contract holds"
  - "Use :where() for the link, heading, paragraph and focus-visible re-expressions to keep their specificity at or below the existing chrome selectors"
  - "The operator host CSS is untouched; Phase 26 owns removing the chrome from the host and wiring consumption"

patterns-established:
  - "Shipped CSS contract: required selectors, balanced braces, closed mobile media block, scoped base and reduced-motion rules, seeded forbidden-rule control"
  - "Drift contract: glob authored sources and compare File.read! bytes to priv/static/<basename>, naming bin/build_chrome_assets on failure"

requirements-completed: [ASSET-02, ASSET-06]

coverage:
  - id: D1
    description: "The shipped stylesheet defines the chrome selectors, re-expresses base rules under .ui-catalog, scopes reduced motion, and carries no host theme, font-face, body or host-only rules"
    requirement: ASSET-02
    verification:
      - kind: unit
        ref: "mix test test/contract/asset_css_content_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "Committed priv/static assets are byte-identical to their authored assets/ sources, and a mutated copy is detected"
    requirement: ASSET-06
    verification:
      - kind: unit
        ref: "mix test test/contract/asset_drift_test.exs"
        status: pass
    human_judgment: false

duration: 3min
completed: 2026-12-20
status: complete
---

# Phase 25 Plan 03: Shipped Chrome Stylesheet and Drift Guard Summary

**The UI catalog's chrome CSS now lives as an authored `assets/css/fablebook.css` copied byte-for-byte to `priv/static/fablebook.css`, guarded by a content contract and a drift test, with the operator host stylesheet untouched.**

## Performance

- **Duration:** ~3 min
- **Started:** 2026-12-20T06:17:02Z
- **Completed:** 2026-12-20T06:19:47Z
- **Tasks:** 2
- **Files created:** 5

## Accomplishments

- Extracted the chrome subset from `hosts/operator/priv/static/assets/app.css` (lines 99-1063, the mobile block 1177-1304 plus its closing brace, and the wide block 1315-1338) into `assets/css/fablebook.css`, preserving chrome rule order.
- Re-expressed the host's base `box-sizing`, link color/underline offset, `h1`/`h2` sizes and margins, `p` margin, and focus-visible outline under `.ui-catalog` using `:where()` so a host CSS reset cannot remove them and specificity stays below the chrome selectors.
- Scoped `prefers-reduced-motion: reduce` to `.ui-catalog` and `.canvas-document` descendants instead of a global `*` rule, so the Canvas subject and the host page are not restyled.
- Added `bin/build_chrome_assets` (`set -euo pipefail`, `git rev-parse --show-toplevel`, `mkdir -p priv/static`, plain `cp`, JS copy guarded on existence) and used it to create the committed copy.
- Added `test/contract/asset_css_content_test.exs` (required selectors, brace balance, mobile-block closure, scoped base and reduced-motion assertions, forbidden host/unscoped rules with a seeded control) and `test/contract/asset_drift_test.exs` (glob drift check plus a `tmp_dir` mutated-copy control).

## Task Commits

Each task was committed atomically:

1. **Task 1: Author the chrome stylesheet and its byte-copy command** - `027202e` (feat)
2. **Task 2: Add the CSS content test and the authored/committed drift test** - `d20c571` (test)

**Plan metadata:** see the final docs commit for this plan.

## Files Created/Modified

- `assets/css/fablebook.css` - Authored chrome stylesheet: scoped base re-expressions, the extracted chrome rules, mobile and wide media blocks, scoped reduced-motion block.
- `priv/static/fablebook.css` - Byte-identical committed copy produced by `bin/build_chrome_assets`.
- `bin/build_chrome_assets` - Executable byte-copy command for the authored CSS (and JS when present).
- `test/contract/asset_css_content_test.exs` - ASSET-02 content contract with a seeded forbidden-rule control.
- `test/contract/asset_drift_test.exs` - ASSET-06 authored-versus-committed drift contract with a mutated-copy control.

## Decisions Made

- The focus-visible re-expression is scoped under `.ui-catalog` only. An initial `.canvas-document` selector moved `.canvas-document`'s first occurrence into the prepended base rules, breaking the preserved-rule-order assertion; dropping it keeps the chrome order intact and the UI-SPEC's `.ui-catalog`-or-`.canvas-document` requirement satisfied.
- `:where()` keeps the re-expressed link, heading, paragraph and focus-visible rules at or below the specificity of the existing chrome selectors, so `.scenario-link`, `.text-link` and `.scenario-option` colors still win.
- The operator host CSS is intentionally unchanged; Phase 26 removes the chrome from the host and wires consumption.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Focus-visible re-expression moved `.canvas-document` ahead of `#book-canvas`**
- **Found during:** Task 2 (the rule-order assertion failed)
- **Issue:** The prepended focus-visible rule named `.canvas-document`, so its first occurrence preceded `#book-canvas` and the preserved-rule-order test failed.
- **Fix:** Scoped the focus-visible re-expression under `.ui-catalog` only, which the UI-SPEC allows (`.ui-catalog` or `.canvas-document`), and rebuilt the committed copy.
- **Files modified:** `assets/css/fablebook.css`, `priv/static/fablebook.css`
- **Commit:** `d20c571`

## Verification Evidence

- `mix test test/contract/asset_css_content_test.exs test/contract/asset_drift_test.exs` → 9 passed.
- `mix test test/contract/tarball_test.exs --include release` → 4 passed (the CSS is not yet packaged; the allowlist becomes strict in plan 04).
- `mix format --check-formatted` → clean.
- `MIX_ENV=test mix compile --warnings-as-errors` → clean.
- `MIX_ENV=test mix credo --strict` → 0 issues.
- `git diff --exit-code hosts/operator/priv/static/assets/app.css` → 0 (operator CSS unchanged).
- `git diff --name-only <plan base>..HEAD` → exactly the five plan files; no `.github/`, `mix.exs`, `lib/` or `bin/verify_root_dependency_boundary` change.

## Known Stubs

None.

## Next Phase Readiness

- The CSS pair is authored, committed and drift-guarded. The drift glob already covers `assets/js/*.js`, so plan 25-04 adds the JS pair with no edit to `asset_drift_test.exs`.
- Plan 25-04 can add `lib/fablebook/assets.ex`, the digest routes and nonce tags, and the `mix.exs` package `files:` entries; the tarball allowlist becomes strict automatically when the package list names the two assets.
- Phase 26 owns removing the chrome from `hosts/operator/priv/static/assets/app.css` and wiring host consumption plus the browser proof.

---

*Phase: 25-shipped-asset-contract-and-delivery-channel*
*Completed: 2026-12-20*

## Self-Check: PASSED
- SUMMARY.md exists in the phase directory.
- Task commits `027202e` and `d20c571` are ancestors of HEAD.
- All five plan files exist and the operator CSS is unchanged.

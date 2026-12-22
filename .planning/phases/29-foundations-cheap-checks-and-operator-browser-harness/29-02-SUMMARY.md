---
phase: 29-foundations-cheap-checks-and-operator-browser-harness
plan: 02
subsystem: testing
tags: [logcanon, conformance, canon-tokens, css, source-lint, operator-host]

# Dependency graph
requires:
  - phase: 27-logistify-design-canon
    provides: Catalog.canon tokens and the resolved scheme roles
  - phase: 28-canon-citations-and-driver-canon
    provides: the ten DispatchBoard board Scenarios and the board CSS
provides:
  - declaration-block conformance over the two --lx-* board blocks
  - rendered-board conformance over the ten DispatchBoard Scenarios with a literal component-geometry exception list
  - source lint rejecting raw hex/rgb/hsl/px/rem in hosts/operator/storybook/*.ex
  - the conformance test wired into bin/verify_operator_host
affects: [29-03, 29-04, logcanon-04]

actuals:
  tokens: 3108
  tasks: 3
  commits: 3
  plan_head_before: dbb26e23bac676052866882b81d4229fbcccc993
  plan_head_after: 49c3938458939ec64320c7aca9699722c14e8f4d

tech-stack:
  added: []
  patterns:
    - a canon value oracle built from catalog.canon.tokens in setup_all
    - literal component-geometry exceptions with a negative control, never a weakened regex
    - source lint as a pattern table plus a self-test of each pattern

key-files:
  created:
    - hosts/operator/test/canon_conformance_test.exs
    - test/fablebook/storybook_value_lint_test.exs
  modified:
    - bin/verify_operator_host

key-decisions:
  - "The rendered-board check is scoped to the DispatchBoard story's ten board Scenarios; the two DispatcherRecovery Scenarios render the library's generic facts list and stay out of the Logistify conformance scope."
  - "The exception list is a literal {property, value} list for the 22px wordmark size, the 14/18/20/22px line heights, the 6px/10px control padding and the -1px visually-hidden margin; heights, widths, borders, radii, font-stretch, container thresholds and grid tracks are not collected."
  - "The rendered check resolves var(--lx-*) recursively through the merged light and dark declaration maps and checks each whitespace-separated shorthand component; unitless 0, auto and CSS keywords are skipped."
  - "The source lint lives in test/fablebook/, not test/contract/, and never scans CSS because CSS is the declaration layer."

patterns-established:
  - "Conformance oracle: canon tokens decide what a literal may be; a seeded value proves the check fails"
  - "Board CSS scoping: parse from .lx-board onward so chrome-only variables such as --preview-panel do not leak into the board check"

requirements-completed: [LOGCANON-04]

coverage:
  - id: D1
    description: "Every --lx-* custom-property literal in the two board declaration blocks is a canon color hex or a canon dimension/radius value; var() aliases and non-custom declarations are not visited."
    requirement: LOGCANON-04
    verification:
      - kind: unit
        ref: "hosts/operator/test/canon_conformance_test.exs#every --lx-* literal in the two board blocks is a canon color or dimension value"
        status: pass
      - kind: unit
        ref: "hosts/operator/test/canon_conformance_test.exs#a seeded raw color or dimension in a --lx-* declaration is rejected"
        status: pass
    human_judgment: false
  - id: D2
    description: "Every rendered color, font-size, font-weight, line-height and spacing value in the ten DispatchBoard board Scenarios resolves to a canon token or the literal component-geometry exception list; the Signal hexes appear zero times."
    requirement: LOGCANON-04
    verification:
      - kind: unit
        ref: "hosts/operator/test/canon_conformance_test.exs#every rendered value in the ten DispatchBoard Scenarios is canon or an explicit exception"
        status: pass
      - kind: unit
        ref: "hosts/operator/test/canon_conformance_test.exs#a seeded undeclared rendered value fails"
        status: pass
      - kind: unit
        ref: "hosts/operator/test/canon_conformance_test.exs#the Signal hexes appear zero times in the board CSS and the rendered markup"
        status: pass
    human_judgment: false
  - id: D3
    description: "hosts/operator/storybook/*.ex contains no raw hex, rgb, hsl, px or rem literal, with file and line reported and a self-test of every pattern."
    requirement: LOGCANON-04
    verification:
      - kind: unit
        ref: "test/fablebook/storybook_value_lint_test.exs#operator screen modules carry no raw color or length literal"
        status: pass
      - kind: unit
        ref: "test/fablebook/storybook_value_lint_test.exs#every pattern matches its own sample"
        status: pass
    human_judgment: false
  - id: D4
    description: "bin/verify_operator_host runs the conformance test in its explicit operator suite."
    requirement: LOGCANON-04
    verification:
      - kind: other
        ref: "bin/verify_operator_host second mix test invocation lists canon_conformance_test; bash -n exits 0"
        status: pass
    human_judgment: false

duration: 28m
completed: 2026-12-22
status: complete
---

# Phase 29 Plan 02: Role-backed conformance and source lint Summary

The board's existing use of canon values is now an enforced contract: the two `--lx-*` declaration blocks must be canon colors or dimensions, the ten DispatchBoard Scenarios must resolve every rendered color, type and spacing value to the canon or a literal component-geometry exception, and the operator screen modules may not carry raw color or length literals.

## Performance

- **Duration:** 28m (wall clock)
- **Tasks:** 3
- **Files changed:** 3
- **Commits:** 3

## Accomplishments

- Added `hosts/operator/test/canon_conformance_test.exs` with declaration-block and rendered-board conformance, both driven by a canon oracle built from `catalog.canon.tokens`.
- The declaration-block check visits only `--lx-*` custom properties, skips `var()` aliases, and accepts only a canon color hex (case-insensitive) or a canon dimension/radius value. A seeded `#123456` and `37px` fail, and non-custom declarations such as `font-size: 13px` are not visited.
- The rendered-board check renders the ten `dispatch_board` Scenarios, resolves each rendered class's collected declarations through the merged light/dark `--lx-*` maps, and rejects anything outside the canon or the literal exception list. The two `DispatcherRecovery` Scenarios are excluded as the library's generic facts preview.
- The exception list is literal and commented: the 22px wordmark size, the 14/18/20/22px line heights, the 6px/10px control padding and the -1px visually-hidden margin. Unitless `0`, `auto` and the CSS keywords `inherit`, `currentColor`, `transparent` and `none` are skipped, not exceptions.
- Added `test/fablebook/storybook_value_lint_test.exs`, which scans `hosts/operator/storybook/*.ex` for raw `#hex`, `rgb(`, `hsl(`, `<n>px` and `<n>rem` literals, reports file and line, and self-tests every pattern.
- Wired the conformance test into `bin/verify_operator_host` and asserted the Signal hexes are absent from the board CSS and rendered markup.

## Task Commits

Each task was committed atomically:

1. **Task 1: Declaration-block conformance** - `feef93a` (test)
2. **Task 2: Rendered-board conformance** - `48446c6` (test)
3. **Task 3: Source lint** - `49c3938` (test)

**Plan metadata:** final docs commit (this SUMMARY, STATE.md, ROADMAP.md)

## Files Created/Modified

- `hosts/operator/test/canon_conformance_test.exs` - declaration-block and rendered-board conformance with negative controls.
- `test/fablebook/storybook_value_lint_test.exs` - source lint over the operator screen modules.
- `bin/verify_operator_host` - the conformance test added to the second explicit `mix test` invocation.

## Decisions Made

- The rendered-board check is scoped to the `DispatchBoard` story's ten board Scenarios; the two `DispatcherRecovery` Scenarios are out of the Logistify conformance scope because they render the library's generic `Fablebook.Render.operator_content/1` facts list.
- The board check parses from `.lx-board` onward so chrome-only variables such as `--preview-panel` do not leak into the board oracle.
- Shorthand values are split into whitespace components and each component is checked, so `6px 10px` is evaluated as `6px` (exception) and `10px` (exception).

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

- **Pre-existing `catalog_reload_test` timeout.** `OperatorHost.CatalogReloadTest` "a disposable Mix project rejects duplicate owners in both source orders" timed out at the default 60s while compiling its disposable Mix project on this machine. It is unrelated to this plan (no changed file is read by that test) and passes when given a longer timeout: `mix test test/catalog_reload_test.exs:543 --timeout 300000` → 1 passed in 107s. The rest of the operator suite is green: the first line is 65/65, and the second line is 85/86 with this timeout as the only failure.

## Verification Evidence

- `cd hosts/operator && MIX_ENV=test mix test test/canon_conformance_test.exs --warnings-as-errors` → 6 passed.
- `mix test test/fablebook/storybook_value_lint_test.exs --warnings-as-errors` → 2 passed.
- Operator first suite line → 65 passed; second suite line → 85/86, the one failure being the pre-existing reload timeout above.
- Root `mix format --check-formatted`, `mix compile --warnings-as-errors`, `mix credo --strict` and `mix xref graph --format cycles ...` are clean.
- `git diff --exit-code -- hosts/operator/priv/static/assets/app.css` is empty; no board value changed.

## Next Phase Readiness

- The conformance checks start green and fail on a seeded raw or undeclared value, so LOGCANON-04 is enforced in the existing operator suite and root lane.
- Plan 29-03 can add the data-derived copy checks and the `bin/verify_canon` delta without touching these files.

---
*Phase: 29-foundations-cheap-checks-and-operator-browser-harness*
*Completed: 2026-12-22*

## Self-Check: PASSED

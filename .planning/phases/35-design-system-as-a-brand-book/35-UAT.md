---
status: complete
phase: 35-design-system-as-a-brand-book
source: [35-01-SUMMARY.md, 35-02-SUMMARY.md, 35-03-SUMMARY.md, 35-04-SUMMARY.md, 35-05-SUMMARY.md]
started: 2026-12-29T13:31:01Z
updated: 2026-12-29T18:00:00Z
---

# Phase 35 owner review and evidence record

The automated checks below have results. The owner's visual review is **pending** and is
recorded as `not-run`, never as `pass`.

## Current Test

number: 13
name: The page reads as a brand book
expected: |
  Palette proportions, type, scale, real screens in use, then contrast, with token values as
  quiet captions, in light and dark and at a phone width.
awaiting: owner re-review of the fix for INT-20261229-03

## Review preview

| Field | Value |
|-------|-------|
| Checkout | `~/projects/fablebook`, served from `hosts/operator` |
| Port | 4060 |
| Route | `/admin/dev/fablebook/book/operator?view=foundations` |
| URL | http://127.0.0.1:4060/admin/dev/fablebook/book/operator?view=foundations |
| Process id | 85270 |
| Serving | the type examples in a left column with details on the right (INT-20261229-05) |

Use this URL, not the preview on port 4055. That one was started before the phase, does not
reload library code and was left as it is.

## Tests

Commands used below:

- **host:** `cd hosts/operator && MIX_ENV=test mix test test/operator_host_test.exs test/catalog_ui_test.exs --warnings-as-errors` (64 passed; rerun inside `bin/verify_operator_host`)
- **root:** `mix test test/fablebook/foundations_palette_test.exs test/fablebook/foundations_scale_test.exs test/fablebook/catalog_look_book_test.exs test/contract/style_attr_test.exs --warnings-as-errors` (24 passed; rerun inside `mix ci`)
- **browser:** `bin/verify_e2e` (vanilla 11 passed, operator 23 passed)

### 1. Section order
expected: `Palette`, `Typography`, `Spacing, corners and motion`, `Look book`, `Contrast`, then the notice.
command: host
commit: 0ffe4ff
source: automated
result: pass

### 2. Gamut bands and color tokens
expected: Two bands with shares light 58/24/10/4/4 and dark 60/24/8/4/4, and all 34 color tokens across the gamut, supporting fields and status strip.
command: root, host
commit: 0ffe4ff
source: automated
result: pass

### 3. Declared shares
expected: Core shares sum to 100, and a scheme that does not after the remainder rule falls back to equal segments.
command: root
commit: 0ffe4ff
source: automated
result: pass

### 4. Type specimens
expected: Six rows, each specimen before its label in the DOM.
command: host
commit: 0ffe4ff
source: automated
result: pass

### 5. Scale and motion
expected: Four spacing bars, seven more values as a caption, three corner chips, one motion demo that rests under reduced motion with the caption saying so.
command: host, browser
commit: 0ffe4ff
source: automated
result: pass

### 6. Look book plates
expected: Five plates, each a Canvas of the named Scenario with a title and provenance, all resolved by the operator Book.
command: host, browser
commit: 0ffe4ff
source: automated
result: pass

### 7. Look book without plates
expected: A Book without the plate Scenarios omits them and shows `No Scenarios are available for the look book.`
command: host
commit: 0ffe4ff
source: automated
result: pass

### 8. Contrast strip
expected: Eight rows with `Pass`, `Below minimum` or `Not stated` marks.
command: host
commit: 0ffe4ff
source: automated
result: pass

### 9. No inline styles, bindings or Signal color
expected: No `style=`, no `phx-*` or hook on the page, no Signal hex in the chrome stylesheet.
command: root (`style_attr_test`), browser (rendered attributes at 1280px), and `grep -c -i -E '#f0501e|#ff8054' assets/css/fablebook.css priv/static/fablebook.css` (0 and 0)
commit: 0ffe4ff
source: automated
result: pass

### 10. Three widths with all frames loaded
expected: No horizontal page scroll at 320, 768 and 1280px with all five frames loaded and no console or page error.
command: browser
commit: 0ffe4ff
source: automated
result: pass

### 11. Other views unchanged
expected: The operator board, driver app, Journey page, persona, job and domain-language views and bundle goldens render as before. Persona task headings have an 8px bottom margin.
command: `bin/verify_operator_host` (69 and 150 passed, then production verification)
commit: 0ffe4ff
source: automated
result: pass

### 12. Keyboard focus inside a plate
expected: Tabbing to a control inside a plate below the fold scrolls the page to it.
command: browser (added in plan 35-05; it failed before the fix)
commit: 0ffe4ff
source: automated
result: pass

### 13. The page reads as a brand book
class: judgment
expected: Open the review preview URL above and read the Design system view in light and dark, top to bottom, including a phone width. It reads as a brand book: palette proportions, type, scale, real screens in use, then contrast, with token values as quiet captions.
why_human: Visual and product judgment. Structure, counts, shares, overflow, frame loading, Appearance, reduced motion and errors are proved by the automated lanes, which cannot decide whether the design is good.
source: human
result: pass
accepted: "okay this screen is fine for now" (INT-20261229-06), after the fixes for INT-20261229-03 and INT-20261229-05
reported: "it cleaned up some things but there's still a lot of visual noise see?  all those hex colors we dont have to repeat the % there we have it in the gamut i wanted that to the be the thing then it was elegantly annnotated.. to REDUCE visual noise" (INT-20261229-03)
severity: major
fix: b3c87a1, awaiting owner re-review. The legend is gone, the band is annotated directly, and repeated text across the page is said once. Re-reviewed and accepted 2026-12-29.

### 14. Focus ring on a plate with no control
expected: A plate with no control in the tab order shows the focus ring and is in view when Tab stops on it; a click draws no ring.
command: browser (added in the review fix pass; the ring tests failed before the fix)
commit: 19dc859
source: automated
result: pass

## Adversarial pass

Screenshots were taken at 320, 768 and 1280px, each in light and dark, 900px tall. They stay
outside the repository and no visual baseline was accepted.

| Question | Answer |
|----------|--------|
| Does the first view show palette content? | Yes at all three widths. |
| Is the legend two columns at 1280 and one below? | Yes. |
| Are band percentages legible in both schemes and hidden on narrow screens? | Yes. Legible at 768 and 1280, hidden at 320. |
| Do the band's 4px corners clip? | Yes. No `clipPath` was needed. |
| Do the white and night segments stay visible? | Yes, held by the hairline border and their neighbours. |
| Is the keyboard order sane? | Sidebar, Appearance, then the plates in page order, and back again with Shift+Tab. A control inside a plate did not scroll into view; fixed in `9b735ed`. Four plates took a Tab stop that could not be seen; fixed in `19dc859`. |
| Does long provenance wrap? | Yes, up to two lines at 320 and 768, never cut. |
| Do plate frames scroll internally with nothing lost? | Yes. Nothing scrolls at 768 or 1280. At 320 the dispatch board scrolls 68px and the loading board 23px, with the last button reachable, and both phone plates hide 4px of empty edge. |
| Is any element wider than the page? | No, at any width or scheme. |
| Is it clear which Book and view are open, and do the terms match the glossary? | Yes. The sidebar marks Design system, the heading matches it, and the page HTML has no `variant`, `variation`, `sandbox` or `workbench`. |
| Are empty states covered? | Yes, by tests 7 and the scale section's empty case. There is no error state on this page beyond the Canvas's own. |

## Notes for the owner

1. **Narrow plates.** At 320px the dispatch board's column headers overlap and shipment ids are
   cut short, because the board is below its Tablet and Laptop sizes. Q51 (plate heights 408px
   and 520px) was settled by precedence of INT-20261223-11, not by your answer; change it here if
   you see it differently.
2. **Keyboard.** A plate with no control in the tab order (hand-over, empty board, loading board,
   What happened?) is still a Tab stop, and now shows the focus ring.
3. **Loading board.** Below a 900px board each skeleton row draws a second square under the
   checkbox column. It is a missing class in the host's Scenario, left unchanged. See
   `deferred-items.md`.
4. **Token captions (Q50).** Open. The build follows its recommended answer: plate captions give
   provenance only, and token names and values stay in the palette, type and scale sections.
5. **New names.** `signal_note:` and `type_samples:` stay working and are now undocumented
   (INT-20261229-04). The glossary terms **Look book** and **Plate** are unchanged.
6. **Supporting colors.** Now dots with a name and hex in two flowing lines, not equal fields
   (INT-20261229-03). No share is claimed for them.
7. **Token values.** Token names, status hexes and role sentences sit in a closed
   `Color token values` disclosure under the Palette. It is one new tab stop before the look book.

## Accepted limits

- No form-field plate: the operator Book has no Scenario for one.
- Plates follow Appearance (D-01).
- The motion demo's duration and easing are fixed in CSS to the operator canon.
- Persona task headings have an 8px bottom margin, up from 6px (INT-20261228-03).

## Full local gates

Run in this order on commit `0ffe4ff`, natively on macOS with Elixir 1.20.4 and OTP 29.

| Command | Result |
|---------|--------|
| `bin/pre_push` | pass |
| `mix ci` | pass: 1521 passed (34 properties, 1487 tests), 10 excluded |
| `bin/verify_operator_host`, from the temporary worktree `fablebook-35-reload` with a copy of `.cache/brand_sources`; worktree removed | pass: 69 and 150 passed, production verification passed |
| `bin/verify_vanilla_host` | pass: 55 passed, 11 excluded |
| `bin/verify_e2e` | pass: vanilla 11, operator 23 |
| `mix dialyzer` | pass: 0 errors |
| `bin/verify_root_dependency_boundary` | pass |
| `mix hex.audit` | pass: no retired or advisory packages |
| `git diff --name-only origin/main...HEAD -- test/contract test/planning` | empty; no contract or planning test in the branch (ADR 0021) |

No workflow file changed: three workflows, `ci.yml` 240 lines.

## `act` decision

`act` 0.2.99 is installed and was **not run**. The recorded no-retry stop stands: the local `act`
limitation deferred in `STATE.md`, and the ARM64/amd64 `setup-beam` stop in
`CI-PERFORMANCE.md` (INT-20261120-13). Its cause has not changed. Native lane commands were
used instead.

`ci.yml` jobs not reproduced locally as hosted:

| Job | What differs or is missing |
|-----|----------------------------|
| `lint` | Steps covered by `bin/pre_push` and `mix ci`, on macOS. |
| `core` (1 to 4) | `mix ci` ran unpartitioned; `bin/verify_ci_hosts` dispatch and its brand source self-tests not run as such. |
| `floor` (1 to 4) | Not run. No Elixir input changed since `62f9433`, whose hosted `floor` jobs passed. |
| `dialyzer` | Ran without the hosted PLT key and `--format github`. |
| `security` | `mix hex.audit` only; `bin/verify_hex_audit` reinstalls Hex and was not run. |
| `e2e` | Native macOS browser, not the Playwright container. |
| `nightly`, `ci-health` | Schedule and dispatch only; skipped on pull requests. |

## Review fix gates

Run on commit `fc983ef`, natively on macOS with Elixir 1.20.4 and OTP 29.

| Command | Result |
|---------|--------|
| `bin/pre_push` | pass |
| `mix test --warnings-as-errors` | pass: 1528 passed (34 properties, 1494 tests), 16 excluded |
| `bin/verify_e2e` | pass: vanilla 11, operator 28 |
| `bin/verify_operator_host`, from the temporary worktree `fablebook-35-reload` with a copy of `.cache/brand_sources`; worktree removed | pass: 69 and 150 passed, production verification passed |
| `bin/verify_vanilla_host` | pass: 55 passed, 11 excluded |
| `mix dialyzer` | pass: 0 errors |

## Hosted CI

[Run 52546115815](https://github.com/szTheory/fablebook/actions/runs/52546115815) on head `8892536`,
seen at verification: success, with `ci-gate` and every required job green; `nightly` and
`ci-health` skipped. `e2e` took 206 s (operator 28 tests) and the run 333 s. The longest job was
`floor (2)` at 325 s, so `e2e` is not on the critical path. A later commit needs its own green run.

## INT-20261229-03 fix gates

Run natively on macOS with Elixir 1.20.4 and OTP 29.

| Command | Result |
|---------|--------|
| `bin/pre_push` | pass |
| `mix test --warnings-as-errors` | pass: 1530 passed (34 properties, 1496 tests), 16 excluded |
| `bin/verify_e2e` | pass: vanilla 11, operator 28, including annotation overlap, segment and overflow checks at 1280, 768 and 320px |
| `bin/verify_operator_host`, from the temporary worktree `fablebook-35-reload` at c757f9e with a copy of `.cache/brand_sources`; worktree removed | pass: 69 and 150 passed, production verification passed |

The overlap check was also run once against a deliberately broken page and reported faults at all
three widths. `mix ci`, `mix dialyzer`, `bin/verify_vanilla_host`, the floor lane and `act` were
not run for this fix. Screenshots at 1280, 768 and 320px in light and dark stay outside the
repository; no visual baseline was accepted. The legend and hex rows of the adversarial pass above
describe the earlier page.

## Not-run ledger

| Check | State | Reason |
|-------|-------|--------|
| Owner re-review of test 13 | not-run | Human judgment, pending after the INT-20261229-03 fix. |
| `act` | not-run | Recorded no-retry stop, above. |
| Floor lane (Elixir 1.18 / OTP 27) locally | not-run | Left to the hosted `floor` jobs on the final head. |

## Summary

total: 14
passed: 14
issues: 0
pending: 0
skipped: 0
blocked: 0

## Gaps

- truth: "The page reads as a brand book"
  status: resolved
  reason: "Owner: still a lot of visual noise; the gamut should be the palette, elegantly annotated (INT-20261229-03)"
  severity: major
  test: 13
  fix: b3c87a1, awaiting owner re-review

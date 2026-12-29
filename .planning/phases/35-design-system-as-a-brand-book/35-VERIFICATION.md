---
phase: 35-design-system-as-a-brand-book
verified: 2026-12-29T17:44:16Z
status: passed
score: 27/27 must-haves verified
covered_files:
  - ".planning/phases/35-design-system-as-a-brand-book/35-01-PLAN.md"
  - ".planning/phases/35-design-system-as-a-brand-book/35-01-SUMMARY.md"
  - ".planning/phases/35-design-system-as-a-brand-book/35-02-PLAN.md"
  - ".planning/phases/35-design-system-as-a-brand-book/35-02-SUMMARY.md"
  - ".planning/phases/35-design-system-as-a-brand-book/35-03-PLAN.md"
  - ".planning/phases/35-design-system-as-a-brand-book/35-03-SUMMARY.md"
  - ".planning/phases/35-design-system-as-a-brand-book/35-04-PLAN.md"
  - ".planning/phases/35-design-system-as-a-brand-book/35-04-SUMMARY.md"
  - ".planning/phases/35-design-system-as-a-brand-book/35-05-PLAN.md"
  - ".planning/phases/35-design-system-as-a-brand-book/35-05-SUMMARY.md"
  - "GLOSSARY.md"
  - "README.md"
  - "assets/css/fablebook.css"
  - "assets/js/fablebook.js"
  - "hosts/operator/storybook/catalog_artwork.ex"
  - "hosts/operator/test/catalog_ui_test.exs"
  - "hosts/operator/test/driver_app_test.exs"
  - "hosts/operator/test/journey_catalog_test.exs"
  - "hosts/operator/test/operator_browser_test.exs"
  - "lib/fablebook/book_live.ex"
  - "lib/fablebook/catalog.ex"
  - "lib/fablebook/catalog_components/foundations.ex"
  - "lib/fablebook/catalog_components/foundations/format.ex"
  - "lib/fablebook/catalog_components/foundations/look_book.ex"
  - "lib/fablebook/catalog_components/foundations/palette.ex"
  - "lib/fablebook/catalog_components/foundations/scale.ex"
  - "priv/static/fablebook.css"
  - "priv/static/fablebook.js"
  - "test/fablebook/catalog_look_book_test.exs"
  - "test/fablebook/foundations_contrast_test.exs"
  - "test/fablebook/foundations_palette_test.exs"
  - "test/fablebook/foundations_scale_test.exs"
  - "test/fablebook/foundations_type_test.exs"
covered_digest: "v5:sha256:1e3ba265447d2517673148396fd0e25d693ae4a1e030f42e89693e9a9c1e6daf"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: human_needed
  previous_score: 23/24
  gaps_closed:
    - "The view reads as a brand book: accepted by the owner (INT-20261229-06, 35-UAT.md test 13)"
  gaps_remaining: []
  regressions: []
coincidental_reliance_items:
  - truth: "The gamut is annotated directly, each fact said once"
    reason: undeclared-precondition
    harden: "No leader crosses a label and no label is cut only while callouts sit past the middle and names are short, as in the operator canon. Lay out mixed-side callouts and long names, or state the limit."
  - truth: "Type examples stack in a left column with details on the right"
    reason: undeclared-precondition
    harden: "No specimen is clipped only while each sample is under the 20rem column. Let the column grow, or wrap or scale the sample."
---

# Phase 35: Design system as a brand book. Verification Report

**Phase Goal:** Present the Design system view as a brand book a person reads, not a token dump a programmer looks up: the palette as a gamut with the proportion each colour carries, type specimens leading their labels, spacing, corners and motion as physical scales, and a look book of common UI configurations built from the Book's real components, with token names and values as quiet captions.

**Verified:** 2026-12-29T17:44:16Z. Source at pushed head `6ec5452`; local head `16e5a1a` adds only planning records.
**Status:** passed
**Re-verification:** Yes, of the delta since `8892536`

The one open item, the owner's review, is recorded: "okay this screen is fine for now"
(INT-20261229-06). The owner-directed changes INT-20261229-03, -04 and -05 are built, and hosted CI
is green on the pushed head. The warnings below do not affect the operator Book as served, but two
of them would reach a Book with a different canon.

## Goal Achievement

### Observable Truths

Truths 1 to 24 are the previous set. Where later owner direction changed a truth, the row states the
current form. Truths 25 to 27 come from that direction.

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | The view reads as a brand book a person reads | VERIFIED | Owner acceptance, INT-20261229-06; 35-UAT.md test 13 `pass`. |
| 2 | The palette is a gamut with the proportion each colour carries | VERIFIED | Live 4060 page: 58/24/10/4/4 light, 60/24/8/4/4 dark, widest first; wide segments hold name, hex and share, the rest are called out. |
| 3 | A missing or inconsistent share is never invented | VERIFIED | `widths/1` unchanged; a fallback scheme drops the intro sentence. `foundations_palette_test.exs` ran in hosted `core`. |
| 4 | All 34 color tokens are drawn once, with 8 status chips | VERIFIED | Host test asserts 34 unique `data-token` values and 8 chips. |
| 5 | Type specimens lead their labels | VERIFIED | Host test asserts specimen before name in the DOM, 6 rows. |
| 6 | Spacing, corners and motion are physical scales | VERIFIED | 4 bars, 7 further values, 3 corner chips, 1 motion demo. A corner drops a role that repeats its name; the demo has no box. |
| 7 | The motion demo plays with canon timing and rests under reduced motion | VERIFIED | Browser tests in hosted `e2e`. |
| 8 | The look book shows five real Scenarios in the Canvas, titled, with provenance | VERIFIED | Unchanged since `8892536`; host tests passed; five plates in my render. |
| 9 | A plate with no matching Scenario is omitted; with none, the empty sentence shows | VERIFIED | Unchanged; host tests passed. |
| 10 | `look_book:` is validated; a bad shape fails with `:invalid_attrs` | VERIFIED | Unchanged; `catalog_look_book_test.exs` passed. |
| 11 | Plates follow Appearance, including ones loaded later | VERIFIED | Browser tests in hosted `e2e`. |
| 12 | A plate reached long after load still renders | VERIFIED | Unchanged; host test asserts no query string on frames. |
| 13 | Token names and values stay quiet | VERIFIED | Changed by INT-20261229-03: hex sits beside each color, token names and role sentences are in a closed `Color token values` disclosure (34 rows). Plate captions give provenance only (Q50). |
| 14 | Contrast is 8 rows with a ratio and a text mark; a failing or unstated pair keeps its row | VERIFIED | 16 marks asserted by the host test. When a row passes, `Pass` is read by screen readers and hidden on screen; the intro says all pass only when they do. |
| 15 | Sections are in contract order, with documented empty sentences | VERIFIED | Full-page render: Palette, Typography, Spacing, corners and motion, Look book, Contrast, notice. |
| 16 | The page is read-only: no `phx-` binding, hook or inline style; no Signal hex in chrome CSS | VERIFIED | `style_attr_test.exs` and browser scan passed; hex count 0 in both CSS files. The new disclosure is a native `details`. |
| 17 | No horizontal page scroll at 320, 768 and 1280px; frames load with no errors | VERIFIED | Browser tests; my pass found overflow 0 and no console errors at 10 widths from 320 to 1680px in light and dark, disclosure closed and open. |
| 18 | Keyboard focus inside a plate is brought into view and visible | VERIFIED | Browser tests, now tabbing from the disclosure summary. |
| 19 | The other operator views and bundle goldens still pass | VERIFIED | Hosted `core (3)`: operator host 69 and 150 passed. |
| 20 | The review line names only entries that need review (INT-20261228-03) | VERIFIED | Unchanged; host tests passed. |
| 21 | The sidebar lists Journeys without steps; the Journey page marks the current step (INT-20261228-04) | VERIFIED | Unchanged; host and browser tests passed. |
| 22 | Driver and dispatcher screens fill the Canvas (INT-20261223-11) | VERIFIED | Unchanged; `driver_app_test.exs` passed. |
| 23 | Chrome spacing is on the 4px grid with the gate unchanged | VERIFIED | `operator_host_test.exs` passed with the new CSS and is not in the delta. |
| 24 | One PR is green on its exact head | VERIFIED | PR 196 head `6ec5452`, [run 52575394283](https://github.com/szTheory/fablebook/actions/runs/52575394283): every required job and `ci-gate` green, merge state clean. Not merged. |
| 25 | Each fact is said once; the gamut is annotated directly, with no legend (INT-20261229-03) | VERIFIED (coincidental-reliance) | No legend; each share is visible once. No overlap, crossing or cut label on the operator page at 10 widths, both schemes. See Warnings. |
| 26 | Type examples stack in a left column with details on the right (INT-20261229-05) | VERIFIED (coincidental-reliance) | Measured: at 768px and up all six specimens share one left edge and all details another; below 768px they stack. No overlap or cut. No automated test covers this. |
| 27 | `signal_note:` and `type_samples:` keep working and are undocumented (INT-20261229-04) | VERIFIED | README paragraph removed; no other mention outside code, tests and `.planning/`; validation and rendering tests passed. |

**Score:** 27/27 truths verified (0 present, behavior-unverified).

### Advisory (New Scope, Unevidenced)

None.

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `foundations/palette.ex` | Annotated gamut, supporting dots, status lines, token disclosure | VERIFIED | Substantive, rendered by `foundations.ex` |
| `foundations.ex` | Contrast intro and column heading | VERIFIED | Wired; renders on the live page |
| `foundations/scale.ex` | Quieter scale captions | VERIFIED | Wired |
| `assets/css/fablebook.css`, `priv/static/fablebook.css` | New anatomy and type columns | VERIFIED | Byte-identical |

Artifacts unchanged since `8892536` passed a regression check through the hosted lanes.

### Key Link Verification

| From | To | Via | Status |
|------|----|-----|--------|
| `foundations.ex` | `palette.ex` | `Palette.palette` with `canon` and `signal_note` | WIRED |
| `foundations.ex` | `scale.ex` | `Scale.scale` | WIRED |
| `assets/css` | `priv/static` | Byte-identical build | WIRED |

### Data-Flow Trace (Level 4)

| Artifact | Source | Produces Real Data | Status |
|----------|--------|--------------------|--------|
| Gamut segments and callouts | `canon.tokens` from the pinned brand files | Yes | FLOWING |
| `Color token values` | `canon.tokens`, color type | Yes, 34 rows | FLOWING |
| Contrast rows and intro | `canon.contrast` | Yes, 8 rows | FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Hosted lanes on `6ec5452` | `gh pr checks 196` | All required jobs pass; `e2e` vanilla 11 and operator 28 | PASS |
| Planning and docs checks on local `16e5a1a` | `mix test test/planning test/contract/docs_drift_test.exs --warnings-as-errors` | 69 passed | PASS |
| Rendered layout | Throwaway headless Chromium on 4060 (pid 85270, cwd `hosts/operator`, started after the last source write) | 20 width and scheme passes, no faults | PASS |
| Other canons | Same page with the gamut swapped for synthetic canons | Crossed leaders and one cut name, below | WARNING |

The previous report's local test runs were not repeated; hosted CI covers the same inputs at a newer
head. Screenshots and probe scripts stayed in the session scratch directory. No visual baseline was
accepted. Both previews were left running.

### Probe Execution

None declared and none found. Skipped.

### Requirements Coverage

| Requirement | Status | Evidence |
|-------------|--------|----------|
| INT-20261228-05 | SATISFIED, with Q50 open | Truths 1, 2, 5, 6, 8, 13 |
| INT-20261229-03 | SATISFIED | Truth 25 |
| INT-20261229-04 | SATISFIED | Truth 27 |
| INT-20261229-05 | SATISFIED | Truth 26 |
| INT-20261229-06 | Recorded | Truth 1 |

### Test Quality Audit

| Test File | Active | Skipped | Circular | Assertion Level | Verdict |
|-----------|--------|---------|----------|-----------------|---------|
| `foundations_palette_test.exs` | 23 | 0 | No | Value | OK, with a note |
| `foundations_scale_test.exs` | 6 | 0 | No | Value | OK |
| `foundations_contrast_test.exs` | 1 | 0 | No | Value | OK |
| `foundations_type_test.exs` | 2 | 0 | No | Value | OK |
| `catalog_look_book_test.exs` | 4 | 0 | No | Value | OK |
| `catalog_ui_test.exs` | 39 | 0 | No | Value | OK |
| `operator_browser_test.exs` | 28 | 0 | No | Behavioral | OK, no type layout check |

"callouts before the middle stair down towards the left" asserts anchors and row numbers, not that
no leader crosses a label. The delta touches no contract test, planning test, workflow, `mix.exs` or
lockfile (ADR 0021).

### Anti-Patterns Found

No `TBD`, `FIXME`, `XXX`, `TODO`, home path or email address in the delta.

| Where | Finding | Severity | Impact |
|-------|---------|----------|--------|
| `palette.ex` `call_out/1` | With equal-share fallback (5 or 8 colors) or all-narrow shares, a leader line crosses a left-side label at 320, 390 and 768px. A name as long as `Warehouse overlay background` is cut by 28px at 320px. The comment "so no leader crosses a label" is wrong for this case | Warning | Not the operator Book. Fix before another canon relies on the gamut |
| `.foundations-type-row` | The specimen column is capped at 20rem and the SVG clips. At 1280px, `Dispatch board` at 56px loses 78px and `Display` at 96px loses 16px | Warning | Operator samples are at most 226px. The UI-SPEC says no specimen is truncated |
| `operator_browser_test.exs` | Nothing guards the INT-20261229-05 columns | Warning | A CSS regression would pass CI |
| `35-UAT.md` lines 11-12, 21, 138, 271, 291 | Still say the review is pending or awaited | Warning | Contradicts test 13 and the summary, which record `pass` |
| `35-UI-SPEC.md`, Typography Section | Not annotated for INT-20261229-05; still says the specimen SVG scales to the container width | Warning | Stale contract line |
| PR 196 body | Says the review is not run, cites `8892536` with "later commits are planning records only" (`b3c87a1` and `6ec5452` changed code), and lists `signal_note:` and `type_samples:` as new public options against INT-20261229-04 | Warning | Refresh before merge. The squash message is built from commit messages |
| `35-REVIEW.md` | Reviewed `2fb1fc8`; `b3c87a1` and `6ec5452` have no code review record | Info | |
| `ROADMAP.md` Phase 35 goal | "token names and values as quiet captions" predates INT-20261229-03 | Info | Later intent takes precedence |
| Carried over | Unknown `look_book` Scenario dropped silently; skeleton square below 900px (`deferred-items.md`); board plates awaited by `.lx-board`; no failing-plate test; `35-VALIDATION.md` still draft | Info | |

### CI Timing

Run 52575394283 took 663 s against 333 s for run 52546115815. `e2e` took 621 s, of which `apt-get`
was 428 s; it was 9 to 19 s in the seven runs before. This reads as a one-off package mirror delay.
No change is warranted.

### Recorded Stops

Q50 in `OPEN-QUESTIONS.md` stays open: whether plate captions should list token names and values.
INT-20261229-06 accepts the screen and does not answer it. It does not block this result.

The glossary terms **Look book** and **Plate** have no explicit owner confirmation.

### Human Verification Required

None. The previous item is resolved by INT-20261229-06.

### Gaps Summary

No gaps. The phase goal is met at `6ec5452`. The local head is ahead of the green one by planning
records, so pushing them needs one more green run before PR 196 is squash-merged.

Next: `/gsd-ship 35` to push the records, refresh the PR body and merge PR 196 on a green exact head.

---

_Verified: 2026-12-29T17:44:16Z_
_Verifier: Claude (gsd-verifier)_

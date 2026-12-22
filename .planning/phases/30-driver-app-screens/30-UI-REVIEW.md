# Phase 30 — UI Review

**Audited:** 2026-12-22
**Baseline:** `.planning/phases/30-driver-app-screens/30-UI-SPEC.md` (approved)
**Screenshots:** not captured — no Fablebook dev server running on 3000/5173/8080 (port 3000 is Docker's backend, 4000 is another project, 4013 is scrypath). Operator host deps are not built (`deps/` empty), so standing up the server needs a network fetch, which is out of scope for this audit. Code-only audit.
**Interaction captures:** off (`workflow.ui_interaction_capture` is false)

> Scope note: the phase's own contract defers browser proof to Phase 31's operator `e2e` leg. Every browser-observable claim below is therefore scored structurally against the UI-SPEC, and the visual pillars are assessed from the HEEx structure and the committed CSS, not from pixels.

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 4/4 | All 20+ rendered strings are verbatim source copy; specific empty/loading/error states; no generic labels. The `LGX-NNNN-DE` id copy rule is unexercised because no Scenario renders an id. |
| 2. Visuals | 4/4 | Strong hierarchy (24/20/17/16 type, 600/400 weight, Ink text, Signal next-square, Delivered chip); one `h1` per screen; lane conveys position. Bare white column relies on a 1px hairline (contract choice). |
| 3. Color | 4/4 | Role values exact; Signal confined to one lane square; Steel zero; Secondary never used as text; Delivered chip 5.64:1, Control Edge 3.65:1. 60/30/10 is realized mainly on the hand-over (contract-inherent). |
| 4. Typography | 3/4 | Four sizes / two weights exactly. But the declared **Id** role (16px / 400 / Red Hat Mono, `LGX-NNNN-DE`, never wrapped) is unimplemented and unexercised. |
| 5. Spacing | 4/4 | `--lx-space-1..4` used exactly as assigned; geometry exceptions (160px signature, 56px targets, 12px squares, 8px radius, 640px frame) are all in the declared exceptions table; no arbitrary spacing. |
| 6. Experience Design | 3/4 | Excellent state coverage (empty/loading/error/populated/partial/overflow/zero-one-many/long all explicit). But interaction is inert by design and browser verification is `not-run`; the offline "Try again" is a recovery dead end until Phase 31. |

**Overall: 22/24**

---

## Top 3 Priority Fixes

1. **The declared Id typography role is unbuilt.** The UI-SPEC Typography table declares an Id role (16px / 400 / 22px, Red Hat Mono, `LGX-NNNN-DE`, never wrapped) and the Copywriting Contract mandates the id format, but no Scenario renders an id, there is no `.lx-driver-id` rule, and the Red Hat Mono face is unused by the driver. A future id-bearing state would fall back to Archivo. **Fix:** add an id to at least one scenario (e.g. `driver_next_stop` or `driver_completed`) with a `.lx-driver-id` class (16px/400/22px, Red Hat Mono, `white-space: nowrap`), OR add a Story-scoped reasoned Waiver stating the pinned driver cases do not show an id. — Impact: the catalog never demonstrates the id typography or the id copy rule, and a latent inconsistency sits in the contract.

2. **No browser pass for geometry, font readiness or console errors.** The 440px cap, the 320px no-horizontal-scroll claim, the two-line German wrap, and the `font-stretch: 88%` condensing are structurally proven but visually `not-run`. **Fix:** run the Phase 31 operator `e2e` leg against the driver canvas and record the evidence; keep the `not-run` status honest until then. — Impact: the overflow/long-text/geometry contract is asserted, not observed.

3. **The static screens are a recovery dead end.** Every primary/secondary/reason action is `aria-disabled="true"` with no behavior, so the offline "Try again" and "Complete stop" affordances do nothing. This is the Phase 30 contract (static presentational depiction), but it is a UX dead end as a product. **Fix:** Phase 31's Journey must make the retry and primary actions live, and the inert depiction stays the catalog baseline. — Impact: a user inspecting the catalog sees an error state whose only recovery control is inert.

---

## Detailed Findings

### Pillar 1: Copywriting (4/4)
- **Verbatim source copy.** Every rendered string matches the UI-SPEC Copywriting Contract exactly: `Next stop 7 of 12`, `Rue de la Gare 4, Lyon`, `Hand over 3 pallets.`, `Complete stop`, `Report a problem`, `Stop 7 of 12`, `Delivered`, `No stops today.`/`Rest well.`, `Loading your stops`, `No signal.`/`Your stops are saved on this phone.`/`Try again`, the two German lines + `Disponent anrufen`, `Stop 12 of 41`, `Stop 41 of 41`/`Last stop.`/`Then you are done.`, `Recipient signs`/`3 pallets, 412 kg.`/`Confirm delivery`/`Back`, and `What happened?` + the four reasons (`hosts/operator/storybook/driver_app.ex:84-359`).
- **No generic or forbidden copy.** Grep for `Submit|Click Here|OK|Cancel|Save|Oops|Great job|workbench|variant|sandbox|went wrong|No data|No results` across the three components and the Story returns nothing. German lines carry `lang="de"` and are not translated (`stop_screen.ex:54-61`, `driver_app.ex:230-235`).
- **Status word discipline.** `Delivered` is the only status word; `completed`/`fulfilled` are excluded from rendered text and accessible names (enforced in `driver_app_test.exs`).
- **Gap (cross-pillar):** the id copy rule (`LGX-NNNN-DE`, Red Hat Mono, never wrapped) is never exercised — no Scenario renders an id. Recorded under Typography, not counted twice.

### Pillar 2: Visuals (4/4)
- **Clear focal point and hierarchy.** The 24px/600 address or message title is the focal point; the Ink-filled primary button is the action focal point; the outlined secondary and reason buttons recede. Size (24 > 20 > 17 > 16), weight (600 for title/label/buttons vs 400 for body/instruction) and color (Ink text, Signal next square, Delivered chip) all differentiate (`app.css:319-449`).
- **One `h1` per screen.** Verified per state: `next_stop`/`completed`/`long`/`many` use the address; `empty`/`boundary`/`offline` use the message title; `loading` correctly renders none; `hand_over`/`failed` use the title. No heading level is skipped (`driver_app_test.exs:77-183`).
- **Lane conveys position visually, text carries it semantically.** The lane is `aria-hidden="true"`; the label (`Stop 7 of 12` etc.) carries the position, so nothing is conveyed by color alone (`stop_screen.ex:65-67`).
- **No icons.** No icon library or icon-only buttons; nothing needs an aria-label.
- **Contract tradeoff (not a defect):** the driver is a bare white (`#ffffff`) column on the Canvas. The UI-SPEC says the Canvas is white; the actual Canvas ground is `#f6f4ef` (`app.css:43`), so the white panel has slightly *more* separation than specified, plus the 1px hairline. Bottom-anchored content (`margin-top: auto`, `app.css:315`) leaves a large void on a desktop Canvas — the contract's deliberate thumb-reach layout.

### Pillar 3: Color (4/4)
- **Roles exact and drift-checked.** The `.lx-driver-screen[data-scheme="light"]` block declares Paper `#f4f6f8`, Panel `#ffffff`, Ink `#1b222c`, Secondary `#566170`, Hairline `#c9d1da`, Control Edge `#7c8795`, delivered pair `#1a6f49`/`#dcefe5`, the four space tokens, radius 8px and `--lx-signal: #f0501e` (`app.css:268-283`). A test asserts every literal is a canon value and every shared role equals the board's light block.
- **Signal confined.** `var(--lx-signal)` appears exactly twice, both inside `.lx-driver-stop[data-stop="next"]` (border + background); the `#f0501e` hex appears once, in the light block (`app.css:356-359`, test at `driver_app_test.exs:239-250`).
- **Steel zero, Secondary never text.** `refute css =~ "--lx-steel"` and `refute ~r/color:\s*var\(--lx-secondary\)/` both pass. This is a *stronger* reading than the UI-SPEC's Role-values row, which lists Steel; the stricter zero-Steel check requires omitting the declaration. (See contract ambiguity note below.)
- **Contrast passes.** Ink/Panel 16:1, Paper/Ink 14.78:1, Delivered chip 5.64:1 (meets 4.5:1 for 16px/600 text), Control Edge on white ≈3.65:1 (meets 3:1 for the secondary/reason control boundaries).
- **60/30/10 observation:** Paper (the 30% role) is used only by the hand-over signature (`app.css:399`). On the 7 stop screens and the failed screen the surface is ~90% Panel white, 0% Paper, ~10% Ink. This is inherent to the contract's role assignment (Paper = "signature area and inset surfaces"), not an implementation error, but a strict area-budget reading would flag it.

### Pillar 4: Typography (3/4)
- **Four sizes, two weights, exact.** Every `font-size` is 16/17/20/24px and every `font-weight` is 400/600; line-heights are 22/26/28/30px (`app.css:319-449`, test `driver_app_test.exs:185-199`). The 24px address is 600, the 20px instruction is 400, the 17px buttons are 600, the 16px status is 600 — matching type rules 1-3.
- **`font-stretch: 88%` is scoped.** It appears once, on `.lx-driver-screen[data-state="long"] .lx-driver-instruction` (`app.css:479-481`), and the Archivo `@font-face` declares `font-stretch: 62% 125%` (`app.css:23`), so the width axis is real, not synthesized.
- **Finding — Id role unbuilt (justifies 3/4).** The UI-SPEC declares `Id | 16px | 400 | 22px | LGX-0417-DE, Red Hat Mono, never wrapped`, and type rule 4 says "the id is the only Red Hat Mono text." No Scenario renders an id, there is no `.lx-driver-id` rule, and the Red Hat Mono `@font-face` (`app.css:27-33`) is unused by the driver. The rendered typography is exactly the 4-size/2-weight contract, so this is a minor, documented gap rather than a visual defect — but it is one of six declared roles with no implementation.

### Pillar 5: Spacing (4/4)
- **Token usage exact.** `--lx-space-4` (16px) for frame padding, frame gap, button horizontal padding and signature inset; `--lx-space-2` (8px) for top/body/message/skeleton gaps, lane gap, and chip horizontal padding; `--lx-space-1` (4px) for chip vertical padding and the sub-360px lane gap; `--lx-space-3` (12px) for the sub-360px frame padding (`app.css:298-491`). This matches the UI-SPEC Spacing Scale usage column one-for-one.
- **Geometry exceptions all declared.** 160px signature height, 56px targets, 12×12 lane squares, 8px radius, 640px min-height, 440px max-width, 24/20/56px skeleton bars, and the 24px baseline are the only literals, and each is in the UI-SPEC Component-geometry exceptions table. No 20/24/32/40/48/64px *spacing* value appears.
- **Container query, not media query.** `@container lx-driver (width < 360px)` sets frame padding to space-3 and lane gap to space-1; the section contains no `@media` and no `white-space: nowrap` (`app.css:483-491`, test `driver_app_test.exs:201-207`).

### Pillar 6: Experience Design (3/4)
- **State coverage is explicit and complete.** Empty (`No stops today.`/`Rest well.`, no action), loading (static Hairline skeleton bars + five squares, `aria-busy="true"`, no spinner), error (`No signal.`/saved-on-phone, `role="alert"`, inert retry), populated, partial (null boundary address renders nothing; no-hand-over renders no instruction), overflow (wrapping, 88% German width), zero-one-many (1/2-5/5/0 squares per state), long-text (two `lang="de"` lines). All match the UI-SPEC UI Considerations table.
- **Disabled-state discipline.** Every action is `<button type="button">` with `aria-disabled="true"` and `tabindex="-1"`; no button is focusable, so there is no focus ring and no tab stop — per the Interaction and Accessibility Contract.
- **Findings justifying 3/4:** (a) the screens are inert by design, so there are no interactive states to evaluate and the pillar's interaction dimension is `not-run`; (b) browser verification (font readiness, real geometry, console errors) is `not-run`; (c) the offline "Try again" and primary actions are recovery dead ends until Phase 31 wires behavior. These are phase-boundary limits, not regressions, but they keep the pillar below 4.

---

## Contract Notes / Ambiguities

- **`--lx-steel` omitted vs. Role-values row.** The UI-SPEC's "Role values" check lists Steel among the block's values, but the "Steel is links only" rule and the "zero Steel occurrences in driver rules" check forbid it. The implementation omits `--lx-steel`, satisfying the stricter rule. Recommend updating the UI-SPEC Role-values row to drop Steel (and `--lx-focus`) for the driver.
- **Canvas is `#f6f4ef`, not white.** The UI-SPEC Root-and-shell text says "The Canvas is white." The actual Canvas ground is `#f6f4ef`; the white driver panel is therefore slightly more separated than specified. Benign, but the UI-SPEC text should be corrected.
- **`.lx-driver` → `.lx-driver-screen` rename.** The UI-SPEC still names the root `.lx-driver`; the resolved collision (`deferred-items.md`) renamed the driver root to `.lx-driver-screen` and left the board's `.lx-driver` cell untouched. Documented and correct; the UI-SPEC should record the rename.

## Registry Safety

Not applicable — `shadcn_initialized: false`, `Tool: none`, no third-party registry. Registry audit skipped.

---

## Files Audited

- `hosts/operator/lib/operator_host/components/stop_screen.ex`
- `hosts/operator/lib/operator_host/components/hand_over.ex`
- `hosts/operator/lib/operator_host/components/failed_reason.ex`
- `hosts/operator/storybook/driver_app.ex`
- `hosts/operator/storybook/operator_book.ex` (driver component declaration)
- `hosts/operator/priv/static/assets/app.css` (driver section, lines 268-491; board `.lx-driver` cells at 724-728, 980-982; Canvas ground at 43)
- `hosts/operator/test/driver_app_test.exs`
- `hosts/operator/test/fixtures/manifest/index.json` (driver Scenario rows)
- `bin/verify_operator_host`, `bin/verify_operator_host_prod` (driver wiring/pin)
- `lib/fablebook/catalog_components.ex` (section-heading suppression / label derivation)
- `lib/fablebook/story.ex`, `lib/fablebook/catalog.ex` (title derivation, coverage)
- `.planning/phases/30-driver-app-screens/30-UI-SPEC.md` (baseline)
- `30-01/02/03-PLAN.md`, `30-01/02/03-SUMMARY.md`, `30-CONTEXT.md`, `deferred-items.md`
- `.planning/references/OWNER-UX-FEEDBACK.md`, `GLOSSARY.md`

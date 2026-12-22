# Phase 29 — UI Review

**Audited:** 2026-12-21
**Baseline:** `29-UI-SPEC.md` (approved; Phase 27/28 board contracts remain the board baseline)
**Screenshots:** Foundations at 1440×900, 768×1024, 375×812 and 320×800; overview and board at 1440×900 (gitignored capture directory).
**Interaction captures:** off (`workflow.ui_interaction_capture` is false). Interaction findings are code-derived.
**Registry audit:** not applicable — no `components.json`; the chrome is hand-authored CSS and HEEx.

---

## Pillar Scores (as audited)

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 3/4 | Every declared string matches; zero tracking printed `0em`; the differences `h2` absorbed the proposal badge. |
| 2. Visuals | 2/4 | Desktop hierarchy strong; type specimens collapsed at 768px; tables compressed at 320px. |
| 3. Color | 4/4 | Palette and 60/30/10 roles hold; no Signal value in the chrome stylesheet. |
| 4. Typography | 2/4 | Declared specimen sizes were not faithfully rendered at 768px and 320px. |
| 5. Spacing | 2/4 | Tables had no minimum widths; the differences `#` column collapsed. |
| 6. Experience Design | 3/4 | Read-only behavior, empty states, captions, focusable regions and 44px targets hold. |

**Overall as audited: 16/24**

---

## Blockers Found and Resolved

| # | Finding | Resolution | Evidence |
|---|---------|------------|----------|
| 1 | Type specimens collapsed at 768px (56px rendered at 13.7px) because the fixed `viewBox="0 0 320 80"` scaled the SVG and the two-column row survived above 767px | Removed the fixed `viewBox` so SVG user units are CSS pixels; stacked `.foundations-type-row` below 1024px | `foundations.ex` specimen SVG; `assets/css/fablebook.css` `@media (max-width: 1023px)`; browser test at 768×1024 |
| 2 | Tables never scrolled; `overflow-wrap: anywhere` broke words at 320px and 768px | Added per-table minimum widths (roles 560px, glossary 640px, contrast 720px, differences 760px), restored `overflow-wrap: normal`, nowrapped status badges and difference numbers | `assets/css/fablebook.css` table rules; 768px browser test asserts every table wrapper scrolls |
| 3 | Differences `#` column collapsed to 37px at desktop | Gave the first column `width: 6%` and nowrapped its cells | `assets/css/fablebook.css` |

## Warnings Resolved

- Zero tracking now renders `0` instead of `0em` (`tracking/1` zero clause).
- The proposal badge moved out of the differences `h2` into a `.foundations-heading-row`, so the heading's accessible name is clean; the browser test's badge-strip workaround was removed.
- Sub-block separation moved to 24px and prose paragraph spacing to 16px.

## Remaining Advisories (not blocking)

- The UI-SPEC sentence "the only Signal values in the Foundations markup are generated SVG `fill` attributes" conflicts with its own requirement to print swatch hex values. The implementation follows the anatomy; the contract sentence should be reconciled in a future amendment.
- The 768–1279px responsive table should be corrected: the 160px swatch and 280px card minimum tracks plus the 256px sidebar yield 2 swatch columns and 1 card column at 768px, not the 4–5 and 2–3 the contract claims.
- The hosted exact-head `e2e` receipt is `not-run` until the phase branch runs in CI.

---

## Files Audited

- `lib/fablebook/catalog_components/foundations.ex`
- `lib/fablebook/book_live.ex`
- `assets/css/fablebook.css`, `priv/static/fablebook.css`
- `hosts/operator/design/**` (canon data additions)
- `hosts/operator/test/{catalog_ui,canon,operator_browser,canon_conformance,canon_copy}_test.exs`
- `test/fablebook/storybook_value_lint_test.exs`
- `bin/verify_e2e`, `bin/verify_operator_host`, `bin/verify_canon`
- Phase 29 `UI-SPEC.md`, `CONTEXT.md`, plans and summaries

## Verification After Fixes

- `hosts/operator` `catalog_ui_test`, `canon_test`, `operator_host_test` — 66 passed.
- `bin/verify_e2e` — vanilla 11 browser tests and operator 7 browser tests passed, including the new 768×1024 overflow and table-scroll assertions.
- `bin/build_chrome_assets` — shipped stylesheet regenerated in sync.

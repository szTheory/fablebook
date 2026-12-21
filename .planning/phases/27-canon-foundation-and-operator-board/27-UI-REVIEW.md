# Phase 27 — UI Review

**Audited:** 2026-12-20
**Baseline:** `27-UI-SPEC.md` (approved 2026-12-20)
**Screenshots:** not captured — no operator dev server is reachable and the operator host has no browser harness until Phase 29. Rendered geometry is `not-run`.
**Interaction captures:** off (`workflow.ui_interaction_capture` is false).
**Evidence:** structural source/CSS audit, server-side render via `Phoenix.LiveViewTest.render_component/2`, and `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs` (18 passed).

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| Copywriting | 4/4 | Exact source copy, status words, CET windows, kg weights, mono ids; empty/error copy correctly absent. |
| Visuals | 3/4 | Clear hierarchy and chip-plus-word status; Weight header alignment fixed; rendered geometry not measured. |
| Color | 3/4 | Role discipline and chip contrast excellent; the bulk-button focus ring was below 3:1 and is fixed. |
| Typography | 4/4 | Exactly 12/13/22/28px and 400/600/700 (wordmark only). |
| Spacing | 4/4 | Canon 4/8/12/16px scale via `--lx-space-1..4`; raw px only for documented geometry. |
| Experience Design | 2/4 | Grid semantics, AT content loss and inert-button signalling fixed; no keyboard model by design (static depiction). |

**Overall: 20/24** (at audit time). No blockers.

## Fixes applied after the audit

1. **Focus-ring contrast** — the bulk buttons' `:focus-visible` ring now uses `var(--lx-bulk-text)` (Paper on Ink 14.78:1 light, Night on Fog 13.49:1 dark), not Steel on Ink (1.92:1).
2. **AT content loss in narrow mode** — `.lx-route`, `.lx-driver` and `.lx-window` are absolutely positioned and clipped (`clip-path: inset(50%)`) instead of `display: none`, so assistive technology keeps all seven fields while the visual grid shows four tracks.
3. **Grid semantics** — the grid now carries `aria-readonly="true"`, `aria-multiselectable="true"`, `aria-rowcount` and `aria-colcount`; the rail is `<nav aria-label="Product">`, the main column is `<main>`, and the inert bulk buttons carry `aria-disabled="true"`.

The UI-SPEC's Board Anatomy and Responsive Contract were amended to match.

## Remaining minor recommendations (non-blocking)

- The search depiction is styled like an input but is a static `<span>`; this is a documented source difference and contract-intended.
- The dark-scheme focus ring will need the same bulk-bar treatment when Phase 28 adds dark board Scenarios; the role is already in place.
- A future interactive board (Phase 28+) should add a roving tabindex and arrow-key navigation if the grid becomes actionable.

## Files audited

`27-UI-SPEC.md`, `27-CONTEXT.md`, the five plans and summaries, `27-REVIEW.md`, `27-VALIDATION.md`, `deferred-items.md`, `hosts/operator/storybook/dispatch_board.ex`, `hosts/operator/storybook/operator_book.ex`, `hosts/operator/priv/static/assets/app.css`, the four copied font/license files, `hosts/operator/test/dispatch_board_test.exs`, `hosts/operator/lib/operator_host.ex`, the host canon token/scheme/waiver files, `lib/fablebook/book_live.ex`, `lib/fablebook/render.ex`, `priv/static/fablebook.css`, and `GLOSSARY.md`.

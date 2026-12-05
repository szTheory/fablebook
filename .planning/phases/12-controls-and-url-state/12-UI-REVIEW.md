# Phase 12 — UI Review

**Audited:** 2026-12-04
**Baseline:** `.planning/phases/12-controls-and-url-state/12-UI-SPEC.md`, approved Phase 10 catalog contract, and the pinned Fablebook brand/owner UX guidance
**Screenshots:** Not captured. A previous bounded probe found HTTP 200 on port 8080, but did not verify the route or checkout. No browser was launched for this re-audit. Rendered layout at 320px, 375px, 768px, 1279px, and 1280px, 200% text zoom, and Canvas media overflow remain unobserved.
**Interaction captures:** off

This is a code-only re-audit. No tests were run. The approved Canvas media scope remains in force and was not visually verified.

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 4/4 | Empty, invalid, recovery, and copy feedback strings match the Phase 12 contract. |
| 2. Visuals | 3/4 | Markup and CSS establish the Canvas/Inspector hierarchy and breakpoints; rendered layout and media overflow remain unobserved. |
| 3. Color | 3/4 | Quiet borders and status copy now use neutral roles; muted `#37393f` and the solid Ink CTA are not covered by the Phase 12 color-role table. |
| 4. Typography | 3/4 | Generated source is now 14px; validation and recovery copy render at inherited 14px/600 instead of the declared 13px/400 error role. |
| 5. Spacing | 4/4 | New Inspector spacing uses the declared 4/8/16/24px scale and 44px control targets. |
| 6. Experience Design | 3/4 | Typed errors now have persistent polite live regions and recovery states are present; interaction behavior was not captured in this re-audit. |

**Overall: 20/24**

---

## Top 3 Priority Fixes

1. **Complete the responsive Canvas/media review** — the most important browser backstop is still open, so narrow-screen control reachability and embedded-media overflow are unknown — when browser access is available, verify the intended route and checkout at 320px, 375px, 768px, 1279px, and 1280px plus 200% text zoom, including Canvas media.
2. **Match validation copy to its typography role** — error and recovery messages are more prominent than the declared error text style — set `.scenario-control-error`, `.scenario-state-error`, and copy failure/hint text to 13px/400/1.4, or update the contract if 14px/600 is the intentional emphasis.
3. **Close the remaining color-role gap** — muted `#37393f` and the solid Ink `Copy as scenario` button have no explicit role in the Phase 12 palette table — map them to declared roles or document the muted-text and primary-action exceptions in the contract.

---

## Detailed Findings

### Pillar 1: Copywriting (4/4)

- **PASS:** The no-attrs heading and body, typed invalid-value message, URL recovery action, copy CTA, invalid-copy hint, and clipboard feedback match the approved strings: `lib/fablebook/book_live.ex:121`, `:628`, `:635-636`, `:733`, `:740`, `:743`, `:751`.
- **PASS:** The serializer uses the approved TODO description and “case” vocabulary: `lib/fablebook/controls/draft_scenario.ex:6`.
- **PASS:** No generic “Submit”, “Click Here”, “OK”, “Cancel”, or “Save” label appears in the Scenario Inspector copy.

### Pillar 2: Visuals (3/4)

- **PASS:** The selected Canvas and Inspector share the Scenario view; at 1280px and wider the Inspector occupies a 300–360px side column, while the Canvas stays in the main column: `lib/fablebook/book_live.ex:576-617`, `hosts/operator/priv/static/assets/app.css:826-846`, `:1311-1333`.
- **PASS:** Below 768px the text-labeled `Attrs` disclosure opens the independently scrollable sheet. Labels and long source have wrapping/containment rules: `hosts/operator/priv/static/assets/app.css:1269-1295`, `:986-999`; `hosts/operator/priv/static/assets/app.js:165-200`.
- **WARNING:** CSS establishes the intended layout but cannot prove the rendered balance, keyboard focus appearance, or embedded-media behavior. The previous 8080 response did not establish that it served this checkout or route. The required viewport and Canvas media checks remain unobserved; the approved media scope is not excluded.

### Pillar 3: Color (3/4)

- **PASS:** The previous colored error/success treatments are gone. Quiet control borders use Hairline, and typed errors, URL recovery, and copy status use Ink on neutral surfaces: `hosts/operator/priv/static/assets/app.css:873-876`, `:901-905`, `:917-922`, `:962-970`, `:993-1007`.
- **WARNING:** The phase color table lists White, Paper, Ink, Hairline, and a destructive color that is unused here. The new disabled/helper text still uses unlisted `#37393f` at `hosts/operator/priv/static/assets/app.css:949-952`, `:1015-1018`; the primary `Copy as scenario` action uses a solid Ink fill at `:934-945`, although the spec names active selection and focus as Ink accent roles.
- Stylesheet literal counts are `#17181c`: 35, `#d9d6ce`: 18, `#f6f4ef`: 11, `#fff`: 16, `#37393f`: 7. These counts include the host Canvas styles and cannot establish the rendered 60/30/10 area split without a capture.

### Pillar 4: Typography (3/4)

- **PASS:** The stylesheet uses Schibsted Grotesk and the declared 400/600 weights; body and page headings use 14px and 24px, and the Inspector heading uses 16px: `hosts/operator/priv/static/assets/app.css:3`, `:22-30`, `:63-75`.
- **RESOLVED:** Generated Elixir source is now 14px/1.5 and wraps within its selectable block: `hosts/operator/priv/static/assets/app.css:986-999`.
- **WARNING:** The spec declares error text at 13px/400/1.4. Typed and URL error selectors inherit the 14px body size and set weight 600; copy hint and failure paragraphs also use weight 600: `hosts/operator/priv/static/assets/app.css:917-922`, `:962-965`, `:1002-1008`. This is a repeated but non-blocking mismatch in validation feedback.
- The UI-SPEC checker already left 13px metadata legibility as a browser flag. Its rendered legibility remains unobserved here.

### Pillar 5: Spacing (4/4)

- **RESOLVED:** New Inspector padding, label/control gaps, row gaps, code-block padding, and URL recovery padding use 4px, 8px, 16px, or 24px; the controls and actions meet the 44px minimum: `hosts/operator/priv/static/assets/app.css:840-854`, `:869-912`, `:925-938`, `:986-1006`.
- No Phase 12 Inspector spacing remains at 12px or uses arbitrary pixel/rem values. The existing shell has separate legacy spacing declarations outside the new Inspector rules.

### Pillar 6: Experience Design (3/4)

- **RESOLVED:** Each typed error paragraph remains in the markup as an `aria-live="polite"` and `aria-atomic="true"` region; fields link it through `aria-describedby` and set `aria-invalid`: `lib/fablebook/book_live.ex:660-713`.
- **PASS:** Malformed URL state has a visible alert and Restore action; clipboard success uses `role="status"`, failure exposes an alert and a labeled, focusable, selectable code region: `lib/fablebook/book_live.ex:622-633`, `:742-759`.
- **PASS:** Copy is disabled during invalid drafts or while pending. The mobile disclosure updates `aria-expanded`, closes on Escape, and restores focus to the `Attrs` button: `lib/fablebook/book_live.ex:724-731`, `hosts/operator/priv/static/assets/app.js:170-200`.
- **WARNING:** These interaction findings are source-derived. This re-audit did not capture typing, announcement, clipboard, URL history, or the mobile sheet in a browser; responsive reachability and actual Canvas media overflow remain open backstops.

---

## Files Audited

- `lib/fablebook/book_live.ex`
- `lib/fablebook/controls/draft_scenario.ex`
- `hosts/operator/priv/static/assets/app.css`
- `hosts/operator/priv/static/assets/app.js`
- `hosts/operator/storybook/phase12_controls_demo.ex`
- `hosts/operator/storybook/operator_book.ex`
- `.planning/phases/12-controls-and-url-state/12-UI-SPEC.md`
- `.planning/phases/12-controls-and-url-state/12-CONTEXT.md`
- `.planning/phases/12-controls-and-url-state/12-01-SUMMARY.md` through `12-04-SUMMARY.md`
- `.planning/phases/12-controls-and-url-state/12-01-PLAN.md` through `12-04-PLAN.md`
- `.planning/phases/12-controls-and-url-state/12-UI-REVIEW.md` (previous review)
- `GLOSSARY.md`, `.planning/references/OWNER-UX-FEEDBACK.md`, `.planning/references/fablebook-brand-intake.md`, `.planning/intent/sources/2026-11-11-06-fablebook-brand-intake.md`
- `AGENTS.md`, `CLAUDE.md`, `.planning/VERIFICATION.md`, `docs/adr/README.md`

**Recommendation count:** 3 priority fixes; 0 minor recommendations.

## Post-Audit Remediation — 2026-12-04

The code-level recommendations were addressed after this re-audit:

- Validation, recovery, and copy failure text now uses the declared 13px/400/1.4 error role.
- Disabled and empty-state helper text now uses Ink; the UI contract documents Ink as the primary `Copy as scenario` action while preserving Hairline on quiet control borders.
- The focused control/copy selectors passed 10 tests, and the updated copy selector with the scoped side-effect API denylist passed 6 tests.

The rendered responsive check remains open: verify the selected Scenario Canvas, including media, at 320px, 375px, 768px, 1279px, and 1280px and at 200% text zoom when browser access is available.

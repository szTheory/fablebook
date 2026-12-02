# Phase 10 — UI Review

**Audited:** 2026-12-02
**Baseline:** Approved Phase 10 UI-SPEC.md
**Code baseline:** HEAD a100aebfcc3d07679db3fe4ba888acaa965923a5 plus the current uncommitted accessibility and typography corrections
**Screenshots:** Not captured. Per task instructions, port 8080 was not accessed because it belongs to an unrelated user-owned Docker service. The existing browser receipt predates the current corrections and retained no images.
**Interaction captures:** off (workflow.ui_interaction_capture is false)

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 4/4 | Required UI copy matches the contract; empty Components copy has a semantic heading. |
| 2. Visuals | 3/4 | Code provides clear page and Canvas anchors, but current presentation has no image evidence. |
| 3. Color | 3/4 | The Ink select boundary is justified by its contrast; missing current images limit review of surface balance. |
| 4. Typography | 4/4 | Heading order and Components/Section labels now use their declared type roles. |
| 5. Spacing | 4/4 | Catalog spacing follows the declared scale; navigation and fallback controls meet 44px. |
| 6. Experience Design | 3/4 | Semantic navigation and recovery states are present; current corrected behavior was not recaptured. |

**Overall: 21/24**

---

## Top 3 Priority Fixes

1. **Clarify the select-boundary exception in a future UI-SPEC revision** — its Ink border is a functional control boundary with required contrast, not decorative accent use — document this scoped exception while retaining the neutral palette and focus ring.
2. **Capture current desktop and narrow-screen images** — without images the updated visual balance cannot be confirmed — use a Fablebook-owned local host when available and retain the captures under the ignored review directory.
3. **Recapture Scenario and fallback keyboard behavior** — the browser receipt predates the heading and typography corrections — verify current heading navigation, Tab/Shift+Tab, Enter/Space where appropriate, select operation, and focus visibility in a fresh browser review.

---

## Detailed Findings

### Pillar 1: Copywriting (4/4)

- **Positive evidence:** The approved Components, empty Book, empty Journey, reflection-failure, no-values, unavailable, and “Needs a story” copy remains present. No generic Submit/Save/Cancel actions or invented product actions were found. The empty Components title is an h4 with the exact approved wording at `lib/fablebook/catalog_components.ex:20-25`.
- **Positive evidence:** Scenario titles remain authored, and group labels remain non-routing. The selected Scenario title is an h1 before the grouped navigation at `lib/fablebook/book_live.ex:248-272`.

### Pillar 2: Visuals (3/4)

- **Positive evidence:** The 256px sidebar, white main panel, grouped Journey cards, selected Scenario Canvas, Paper selection/hover treatment, and bookmark marker remain in code. Scenario card titles are underlined and the cards use Hairline borders (`hosts/operator/priv/static/assets/app.css:97-114,435-457`). The selected Scenario title precedes grouped navigation in the markup (`lib/fablebook/book_live.ex:248-272`).
- **WARNING — no current image evidence:** The existing `10-BROWSER-REVIEW.md` reports DOM/layout, keyboard, and overflow checks, but explicitly says its screenshot calls retained no image. That receipt is based on an earlier code state and predates the current heading and typography corrections. Port 8080 was not accessed because the service there is user-owned and unrelated, so this audit could not visually confirm the updated spacing, borders, or color-area balance.

### Pillar 3: Color (3/4)

- **Positive evidence:** Hairline `#D9D6CE` is used for the sidebar divider, component preview, Journey cards, empty states, Canvas frame, and narrow-screen sidebar divider. Selected rows and keyboard focus use Ink `#17181C` (`hosts/operator/priv/static/assets/app.css:47-53,112,303,439,562,581,741`).
- **Accessibility tradeoff — no remaining select-border defect:** The fallback `<select>` uses an Ink border against white (`hosts/operator/priv/static/assets/app.css:283-292`). The existing CSS contract assertion requires a minimum 3:1 boundary contrast (`hosts/operator/test/operator_host_test.exs:178-196`); Ink on white is 17.74:1, while Hairline on white is 1.45:1 and would fail that threshold. Ink is a neutral palette color and here identifies a functional control boundary rather than adding decorative accent to a link or component row. Keep the Ink boundary and the existing separate focus ring. This is a narrowly scoped accessibility affordance against the UI-SPEC's otherwise reserved accent-use language (`10-UI-SPEC.md:70-81`); the review does not classify it as a color defect.
- **WARNING — surface balance is unverified:** No current screenshots are available to assess the rendered 60/30/10 area balance after the latest corrections. The code's neutral colors and their assigned roles align with the spec, but current visual proportions were not observed.

### Pillar 4: Typography (4/4)

- **Positive evidence:** The main title is 22px/600/1.2, section headings are 16px/600/1.4, and body text is 14px/400/1.5 (`hosts/operator/priv/static/assets/app.css:22-29,61-74`). The Components heading now explicitly uses 16px/600/1.4 (`hosts/operator/priv/static/assets/app.css:169-174`), as do product Section headings (`hosts/operator/priv/static/assets/app.css:208-214`). The Scenarios h2 is explicitly 16px/600/1.4 (`hosts/operator/priv/static/assets/app.css:518-524`).
- **Positive evidence:** Remaining catalog sizes and weights use the declared 13px/14px/16px/22px and 400/600 scale; group headings are 13px/600 and wrap (`hosts/operator/priv/static/assets/app.css:200-214,325-334`). The selected Scenario outline is now h1 → h2 (“Scenarios”) → h3 group headings (`lib/fablebook/book_live.ex:248-259`).

### Pillar 5: Spacing (4/4)

- **Positive evidence:** Catalog spacing uses the declared 4/8/16/24/32/48px rhythm for list gaps, padding, and section grouping; the desktop sidebar remains 256px, and the mobile layout changes below 768px (`hosts/operator/priv/static/assets/app.css:97-114,134-162,216-223,420-443,731-783`).
- **Positive evidence:** Book/Journey/Scenario links, breadcrumbs, fallback controls, and recovery links have 44px minimum heights (`hosts/operator/priv/static/assets/app.css:118-120,150-161,283-286,493-503,530-535,570-575`). The earlier browser receipt reported no horizontal overflow at 320, 375, 768, or 1280px; its viewport evidence predates the current corrections.

### Pillar 6: Experience Design (3/4)

- **Positive evidence:** Components uses a labeled semantic section and nested headings/lists; Scenario navigation uses an h2 followed by h3 group labels and native links with `aria-current="page"` (`lib/fablebook/catalog_components.ex:20-30`, `lib/fablebook/book_live.ex:248-272`). Focus styling is visible, and reduced-motion styling is present (`hosts/operator/priv/static/assets/app.css:47-53,804-810`).
- **Positive evidence:** Code includes the empty Book/Journey/Components states, scoped reflection-failure alert, declared-only native select fallback, no-values state, stale-route recovery, and polite Canvas readiness status (`lib/fablebook/catalog_components.ex:20-95`, `lib/fablebook/book_live.ex:225-228,275-282,658-665`). Existing host assertions cover connected states, but tests were not run for this audit.
- **WARNING — current dynamic behavior is not recaptured:** The browser receipt records Tab, Enter, focus outline, selection navigation, and stale-route recovery on an earlier code state. Current source corrections are semantic/style changes, but keyboard interaction and focus visibility on the corrected UI were not re-observed. Interaction capture was off by configuration.

---

## Files Audited

- `lib/fablebook/book_live.ex`
- `lib/fablebook/catalog_components.ex`
- `lib/fablebook/catalog.ex`
- `hosts/operator/storybook/operator_book.ex`
- `hosts/operator/priv/static/assets/app.css`
- `hosts/operator/test/catalog_ui_test.exs` (source review only; tests not run)
- `hosts/operator/test/operator_host_test.exs` (source review only; tests not run)
- `.planning/phases/10-story-model-and-catalog/10-BROWSER-REVIEW.md`
- `.planning/phases/10-story-model-and-catalog/10-UI-SPEC.md`
- `.planning/phases/10-story-model-and-catalog/10-CONTEXT.md`
- `.planning/phases/10-story-model-and-catalog/10-01-PLAN.md` through `10-05-PLAN.md`
- `.planning/phases/10-story-model-and-catalog/10-01-SUMMARY.md` through `10-05-SUMMARY.md`

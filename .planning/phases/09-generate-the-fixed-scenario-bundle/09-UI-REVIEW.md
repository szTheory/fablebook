# Phase 09 — UI Review

**Audited:** 2026-12-01  
**Baseline:** Abstract 6-pillar standards; no `UI-SPEC.md` exists for this phase.  
**Screenshots:** Not captured (source-only scope; Phase 09 keeps browser checks `not-run`).  
**Interaction captures:** off (`workflow.ui_interaction_capture=false`; no browser interaction capture attempted).

**Source update:** Re-audited after D-02 disclosure change `28ada32`; the assertions added in `b296a81` and `cb96d98` were inspected but not run during this audit.

## Scope and Applicability

The UI safety check reported `frontend:false, hasUiFiles:false, block:false`. The phase nevertheless contains a user-facing Phoenix HEEx Scenario presenter and its host CSS. The six pillars apply to that narrow Scenario presentation; they do not meaningfully apply to the bundle command, citation projection, or output-path handling. This is a source-only review of the presenter and its surrounding Canvas state handling. There is no approved visual baseline, and rendered layout, color area balance, and responsive behavior remain unverified.

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 3/4 | The Canvas now explicitly marks the Logistify name fictional and uncleared; repeated “Illustrative” labels remain a minor polish issue. |
| 2. Visuals | 3/4 | Source structure has a clear heading-to-facts hierarchy and responsive rules; rendered composition was not captured. |
| 3. Color | 2/4 | The `Failed` status uses the same neutral panel treatment as other content, with no failure-state color role. |
| 4. Typography | 3/4 | Type scale is restrained, but the Scenario requests `Archivo` without a bundled or declared font face. |
| 5. Spacing | 3/4 | Most spacing follows a 4/8px rhythm; the fact cards use a one-off 14px padding value. |
| 6. Experience Design | 3/4 | Empty and renderer-error states exist; the iframe status flow is source-visible but was not exercised in a browser. |

**Overall: 17/24**

## Top 3 Advisory Follow-ups

All remaining findings are advisory follow-ups; no blocker remains from the D-02 copy finding.

1. **Give failed status a distinct semantic treatment** — `Failed` currently blends into the generic panel color, making the key scenario state less prominent — add a status-specific data attribute and a high-contrast failure color role.
2. **Make the Scenario font deterministic** — `Archivo` is requested but not shipped or declared, so the preview falls back based on the host machine — bundle the intended font where permitted or use the locally available font family.
3. **Align fact-card spacing with the rest of the layout** — the cards use a one-off 14px padding value — use 16px or document the intentional exception.

## Detailed Findings

### Pillar 1: Copywriting (3/4)

- **Resolved:** The Canvas footer now explicitly says, “The Logistify name is a fictional demo name and is not cleared for real-world use,” followed by the illustrative-records/actions notice (`lib/fablebook/render.ex:99-102`). This satisfies the D-02 requirement (`09-CONTEXT.md:20`). Assertions for the exact disclosure are present in the Canvas parity and host view tests (`hosts/operator/test/bundle_test.exs`, `hosts/operator/test/operator_host_test.exs`); they were inspected, not run, during this review.
- **WARNING — advisory copy polish:** “Illustrative actions” is repeated in the section heading, before each action, and in the footer (`lib/fablebook/render.ex:86-102`). Keep the explicit notice once and shorten the repeated labels.

### Pillar 2: Visuals (3/4)

- **WARNING:** The source establishes a sensible focal hierarchy: brand line, `h1`, status, summary, definition-list facts, then separate illustrative actions and a footer (`lib/fablebook/render.ex:64-100`). CSS constrains the presentation to 960px, uses two fact columns, and collapses the facts to one column at 720px (`hosts/operator/priv/static/assets/app.css:426-483`, `539-605`). There is no screenshot or UI-SPEC to confirm the actual balance, line wrapping, or clipping at those sizes; score reflects source structure only.

### Pillar 3: Color (2/4)

- **WARNING — advisory follow-up:** `.status-word` uses the same `--preview-panel` background and `--preview-text` foreground as generic content (`hosts/operator/priv/static/assets/app.css:461-470`); the `Failed` value has no state-specific selector or attribute (`lib/fablebook/render.ex:70`). Add a failure-state role so the status is visually distinct while remaining readable without color alone.
- The host stylesheet contains 8 unique hex colors; `.operator-preview` declares 5 local `--preview-*` variables (`hosts/operator/priv/static/assets/app.css:426-431`). Source alone cannot establish the 60/30/10 visual distribution or confirm the effective contrast in the rendered Canvas. No screenshot or contrast evidence was captured.

### Pillar 4: Typography (3/4)

- **WARNING — advisory follow-up:** The Scenario requests `Archivo, system-ui, -apple-system, "Segoe UI", sans-serif` (`hosts/operator/priv/static/assets/app.css:441`), while the only local `@font-face` and font asset found are Schibsted Grotesk (`hosts/operator/priv/static/assets/app.css:10-15`). Unless the host machine already has Archivo, the rendered type silently changes to a fallback. Load the intended face or use the shipped family explicitly.
- The Scenario uses a compact scale of 13px labels, inherited 14px body text, and 22px `h1`; ordinary text inherits 400 and headings/status use 600. The hierarchy is source-visible, though actual font metrics were not visually checked.

### Pillar 5: Spacing (3/4)

- **WARNING — advisory follow-up:** The host styles mostly use 4/8px increments for gaps, margins, and padding, but each fact card has `padding: 14px` (`hosts/operator/priv/static/assets/app.css:486-490`). No spacing scale is declared in a UI-SPEC. Align the card padding to 16px or document the intentional 14px value.

### Pillar 6: Experience Design (3/4)

- Empty facts produce explanatory copy, and the actions section disappears when the action list is empty (`lib/fablebook/render.ex:82-95`). Action labels are static `<span>` elements, consistent with the phase’s “no live dispatch or external changes” boundary (`lib/fablebook/render.ex:92-100`).
- **WARNING:** Canvas rendering errors fall back to the unavailable state (`lib/fablebook/book_live.ex:204-210`). The parent Canvas has a loading status and source paths for incomplete and failed loads (`lib/fablebook/book_live.ex:167-183`, `hosts/operator/priv/static/assets/app.js:21-39`, `82-105`), but those transitions were not run because this audit is source-only and Phase 09 explicitly keeps browser checks `not-run`.
- No confirmation or disabled-action behavior applies to this static Scenario presentation because the visible action labels do not trigger actions.

## Minor Recommendations

1. Reduce repeated “Illustrative” labels while retaining the explicit brand and records disclaimer.

## Files Audited

- `.planning/phases/09-generate-the-fixed-scenario-bundle/09-01-PLAN.md`, `09-01-SUMMARY.md`
- `.planning/phases/09-generate-the-fixed-scenario-bundle/09-02-PLAN.md`, `09-02-SUMMARY.md`
- `.planning/phases/09-generate-the-fixed-scenario-bundle/09-03-PLAN.md`, `09-03-SUMMARY.md`, `09-CONTEXT.md`
- `lib/fablebook/render.ex`, `lib/fablebook/book_live.ex`
- `hosts/operator/priv/static/assets/app.css`, `hosts/operator/priv/static/assets/app.js`
- `hosts/operator/storybook/operator_book.ex`, `hosts/operator/storybook/operator_bundle.ex`, `hosts/operator/README.md`
- `hosts/operator/test/bundle_test.exs`, `hosts/operator/test/operator_host_test.exs`
- `hosts/operator/test/fixtures/bundles/failed_shipment.md`
- `AGENTS.md`, `CLAUDE.md`, `.planning/intent/NORTH-STAR.md`, `.planning/intent/CLEARANCE.md`, `GLOSSARY.md`, `docs/adr/README.md`, `.planning/VERIFICATION.md`


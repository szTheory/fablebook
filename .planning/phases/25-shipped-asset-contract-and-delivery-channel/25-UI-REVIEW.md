# Phase 25 — UI Review

**Audited:** 2026-12-20
**Baseline:** `25-UI-SPEC.md` (approved design contract) — audited as an extraction: the shipped stylesheet must be pixel-identical to the accepted operator chrome and add no design value.
**Screenshots:** not captured (no Fablebook host serving; `:4000` is an unrelated Playstead app, `:8080` is Traefik — code-only audit)
**Interaction captures:** off (`workflow.ui_interaction_capture` is false)

> **Evidence method.** This phase ships assets that no host consumes yet: `hosts/operator/lib/operator_host.ex:143-152` wires its own `live_session` and does not pass `asset_base`, so the operator renders its existing `/assets/app.css` + `/assets/app.js` unchanged. Extraction fidelity was proven by byte-diff against the operator stylesheet and by reading the content/drift contract tests, not by browser rendering. Every browser-observable behavior (styled chrome, hook mount, nonce under a live CSP) is **not-run** and owned by Phase 26.

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 3/4 | All 15 declared copy strings match verbatim; apostrophe style is inconsistent (curly vs straight) across empty states. |
| 2. Visuals | 4/4 | Byte-identical extraction preserves the operator hierarchy; clear `h1` focal point; no unlabeled icon-only controls. |
| 3. Color | 3/4 | Palette faithful (white/warm/ink/hairline/muted, no destructive); one undeclared translucent-ink shadow value and a code-block role contradiction in the contract. |
| 4. Typography | 4/4 | Exactly five sizes (13/14/16/20/24) and two weights (400/600); code block is 14px/1.5 monospace; no truncation. |
| 5. Spacing | 3/4 | Exact scale (4/8/16/24/32/48, 12px exceptions, no 64px, no arbitrary values); one 36px interactive target violates the 44px floor. |
| 6. Experience Design | 3/4 | Empty/loading/error/disabled/partial states and nonce/digest delivery all present; mobile Browse/Attrs disclosure JS is not shipped, so a fresh host cannot reach the mobile inspector. |

**Overall: 20/24**

**BLOCKER count: 0.** No delivered Phase 25 scope breaks the operator's task completion. The mobile disclosure gap is the highest-priority WARNING and must close in Phase 26.

---

## Top 3 Priority Fixes

1. **The shipped bundle cannot operate the mobile `Browse` / `Attrs` disclosures** — `assets/js/fablebook.js:134-138` registers only `FablebookCanvas`, `FablebookCopyScenario`, `FablebookJourneySteps`; the CSS hides `.scenario-inspector` at ≤767px (`assets/css/fablebook.css:1107-1109`) and leaves `#scenario-attrs-toggle` `hidden` (`book_live.ex:799-808`). A host that links only the package has no way to open the inspector, so the primary **Copy as scenario** CTA is unreachable on mobile. — **Fix:** either ship the disclosure logic in the package (a fourth hook, or installer-emitted script) or amend the UI-SPEC Interaction Contract "Mobile layout" section to assign it explicitly to the host and add a Phase 26 acceptance check.

2. **`.book-overview-scenarios li > a` is a 36px target, below the declared 44px floor** — `assets/css/fablebook.css:440-445` (`min-height: 36px`) contradicts `25-UI-SPEC.md:103` ("every interactive target is at least 44px high") and makes secondary Scenario links in the Book overview noticeably smaller than every 44px nav row. — **Fix:** raise to `min-height: 44px`, then re-run `bin/build_chrome_assets` so the committed copy stays byte-identical.

3. **Empty-state copy mixes curly and straight apostrophes** — `book_live.ex:684` uses "Explore this Book’s navigation" (U+2019) while `catalog_components.ex:25` uses "Add components to the Book's components list" (U+0027); the UI-SPEC reproduces both. — **Fix:** normalize to one apostrophe style in both strings and update the UI-SPEC Copywriting Contract table to match.

---

## Detailed Findings

### Pillar 1: Copywriting (3/4)

Verified every declared string against the markup. All 15 rows of the UI-SPEC Copywriting Contract are present verbatim: `Copy as scenario` (`book_live.ex:929`), `Restore scenario` (:824), `Browse` (:509), `Attrs` (:807, :816), `Return to Books` (:1708), empty Book (:683-684), empty host (:962-963), empty components (`catalog_components.ex:24-25`), empty Journey (:663-664), empty attrs (:831-832), unavailable (:5, :1706-1707), expired Canvas (:1763, :1767), render failure/timeout/memory (:1764, :1769, :1757, :1772, :1775), clipboard success/failure (:939, :947, :949), invalid attrs (:936, :288), journey preview/step (:643, :1071). No generic labels (`Submit`/`OK`/`Cancel`/`Save`) and no "variant"/"variation"/"sandbox"/user-facing "workbench" in rendered text.

- **WARNING — apostrophe inconsistency:** `book_live.ex:684` (`Book’s`, curly) vs `catalog_components.ex:25` (`Book's`, straight). Visible to users across two adjacent empty states.
- **WARNING — unenumerated shipped headings:** `No Journeys are listed for this Book.` (`book_live.ex:593`), `Available states` (:661), `Screen states` (:720), `Scenarios` (:740), `Journeys` (:585), `Steps` (:1053), and the visually hidden `Loading screen: …` (:768) are shipped chrome copy not listed in the contract table. Not defects, but the contract is incomplete relative to what ships.

### Pillar 2: Visuals (4/4)

The extraction is byte-identical to the accepted operator chrome, verified by diff: operator `app.css:99-1062` == shipped `fablebook.css:39-1002` (964 lines, `diff` exit 0); operator mobile `1177-1304` == shipped `1004-1131` (content identical, closing brace added at `1131`); operator wide `1315-1338` == shipped `1133-1156` (identical). Visual hierarchy is therefore unchanged.

- Clear focal point: a single `h1` in `.catalog-main` (`book_live.ex:585-586`, :639, :716) above a 24/20/16/14/13px scale.
- No icon-only controls: `Browse` is a text button with a CSS chevron (`fablebook.css:1022-1049`); the brand lockup is an `<img>` with `alt="Fablebook UI catalog"` (`book_live.ex:491-496`).
- Landmarks are labelled (`aria-label`/`aria-labelledby` on the sidebar, main, breadcrumbs, screen-states, scenario-navigation, canvas-shell, copy panel).
- The one sub-44px target (`.book-overview-scenarios li > a`, 36px) is scored under Spacing to avoid double-counting; it does not affect focal point or hierarchy.

### Pillar 3: Color (3/4)

Shipped palette matches the declared values (counts from `assets/css/fablebook.css`): `#fff` ×14 (dominant), `#f6f4ef` ×9 (secondary), `#17181c` ×31 (ink/primary text/selection/focus/primary action), `#d9d6ce` ×18 (hairline), `#37393f` ×5 (muted ink). No `#B42318` (destructive is declared-but-unused, as the contract requires). No gilt/adopter colors. Accent is confined to the declared roles: `[aria-current="page"]` border + `::before` bookmark marker (`fablebook.css:333-355`), focus outline (`:34-37`, `:575-578`), `Copy as scenario` fill (`:876-889`), `Edited` chip border (`:801-807`), and primary text.

- **WARNING — undeclared shadow value:** `fablebook.css:1125` uses `box-shadow: 0 -8px 24px rgb(23 24 28 / 16%)`. The Color table attributes "sheet shadow edge" to Hairline `#D9D6CE`; the shipped shadow is translucent ink instead. Pre-existing, but not declared.
- **WARNING — contract contradiction:** the Color table lists "code block surface" under Dominant `#FFFFFF` and "code block background" under Secondary `#F6F4EF`; the shipped `.scenario-copy-source` uses `#f6f4ef` (`fablebook.css:938`). One row is wrong.
- **WARNING — Ink on a control border:** `.component-fallback select` uses `border: 1px solid #17181c` (`fablebook.css:258`) against the contract's "Do not apply Ink to every control or border." Single, pre-existing occurrence.

### Pillar 4: Typography (4/4)

The shipped scale exactly matches the preserved Phase 10 contract. Sizes: 13px ×9, 14px ×4, 16px ×8, 20px ×2, 24px ×1 — the declared five and no others. Weights: 400 ×2, 600 ×31 — the declared two and no others. `.scenario-copy-source` uses `font: 14px/1.5 ui-monospace, SFMono-Regular, Menlo, Consolas, monospace` (`fablebook.css:940`), matching "system monospace at 14px/1.5". Long labels wrap (`overflow-wrap: anywhere`) and prose measures are 60ch/65ch; no truncation.

- **Note (not a shipped defect):** the UI-SPEC role table maps "child labels" to 13px/**400**, but `.book-overview-child-label` (`fablebook.css:425-430`), `.component-section h3` (`:171-178`), and `.scenario-group-heading` (`:296-305`) ship 13px/**600**. This is the accepted operator value, faithfully preserved; the role-table label is imprecise and should be corrected when the contract is next touched. The phase's mandate is pixel-identity, so the implementation is correct.

### Pillar 5: Spacing (3/4)

Spacing scale is exact: 4/8/16/24/32/48px, with the declared 12px exceptions preserved at `.components-tree` (`fablebook.css:108-111`) and `.component-tier + .component-tier` (`:155-157`). No `64px` and no arbitrary bracket values (verified by grep). Geometry exceptions are present: 256px sidebar (`:41`), 680px canvas (`:993`), 1280px wide breakpoint (`:1133`), 12px sheet radius + 999px pills (`:804`, `:1124`), 2px/4px focus (`:34-37`), 1px borders, 60ch/65ch prose.

- **WARNING — sub-floor target:** `.book-overview-scenarios li > a { min-height: 36px; }` (`fablebook.css:440-445`) is the only interactive target below the declared 44px floor (every other row/control is `min-height: 44px`). On touch this is a hard-to-hit target and a visible rhythm break from the 44px sidebar rows.

### Pillar 6: Experience Design (3/4)

State coverage is strong and code-verified. Empty: empty Book, no-Book host, empty Journey, empty attrs, empty components. Loading: `#canvas-status` is a visually hidden polite live region (`book_live.ex:761-769`); no spinner. Error: typed `error_panel` headings/copy for expired token, render failure, timeout, memory limit (`:1746-1775`); unavailable state (`:1701-1711`); clipboard failure exposes a labelled, focusable source block (`:941-956`). Disabled/pending: `Copy as scenario` is disabled while invalid or pending and carries `aria-busy` (`:913-927`). Destructive: `Restore scenario` is recoverable (not destructive), as the contract requires. Nonce: both Fablebook-authored tags read `assigns[assigns.csp_nonce_assign_key]` (`:462-472`), and `csp_nonce_assign_key` is a validated literal-atom router option (`lib/fablebook/router.ex:33`, `:236-247`). Delivery: exact `text/css`/`text/javascript`, `public, max-age=31536000, immutable`, stale-digest 404 (`lib/fablebook/assets.ex:30-45`); the script is classic with no `defer`/`async`/`type`, asserted at `test/fablebook/assets_delivery_test.exs:88-89`. Hooks match the contract (`assets/js/fablebook.js:18-138`): `FablebookCanvas` includes Phase 24 interception + status responder and removes both listeners on destroy; `FablebookCopyScenario` reads `dataset.copySource` and pushes `scenario_copy_result`; `FablebookJourneySteps` reveals/focuses the selected step unless a hash is present.

- **WARNING — mobile disclosures are styled but not shipped:** `.catalog-navigation-toggle` and `.scenario-attrs-toggle` are `hidden` until host JS removes it, and `.scenario-inspector` is `display: none` below 768px (`fablebook.css:1107-1109`). The shipped bundle has no Browse/Attrs toggle, so a fresh host renders an unreachable mobile inspector (and primary CTA). The UI-SPEC Chrome Surface Inventory says these are "host JS today", but the Interaction Contract "Mobile layout" section describes them as required and the Host-Owned vs Shipped Boundary table does not assign them to the host. The operator is unaffected (`hosts/operator/priv/static/assets/app.js:129-193` keeps the toggles), but the package is incomplete for a fresh host.
- **Browser-observable behavior is not-run:** styled chrome, hook mount order, nonce under a live CSP, and reduced-motion are contract constraints here and proven in Phase 26's `e2e` lane (ADR 0010). This is recorded as not-run, not pass.
- **Reduced motion is correctly scoped:** `@media (prefers-reduced-motion: reduce)` targets `.ui-catalog` and `.canvas-document` descendants (`fablebook.css:1158-1168`) rather than a global `*`, satisfying the contract's no-leak rule.

---

## Files Audited

- `.planning/phases/25-shipped-asset-contract-and-delivery-channel/25-UI-SPEC.md`
- `.planning/phases/25-shipped-asset-contract-and-delivery-channel/25-CONTEXT.md`
- `.planning/phases/25-shipped-asset-contract-and-delivery-channel/25-01..05-SUMMARY.md`
- `.planning/phases/25-shipped-asset-contract-and-delivery-channel/25-01-PLAN.md`, `25-03-PLAN.md`, `25-04-PLAN.md`, `25-05-PLAN.md`
- `assets/css/fablebook.css`, `priv/static/fablebook.css` (byte-identical)
- `assets/js/fablebook.js`, `priv/static/fablebook.js` (byte-identical)
- `lib/fablebook/book_live.ex`, `lib/fablebook/catalog_components.ex`, `lib/fablebook/assets.ex`, `lib/fablebook/router.ex`
- `test/contract/asset_css_content_test.exs`, `test/contract/asset_js_content_test.exs`, `test/contract/asset_drift_test.exs`, `test/fablebook/assets_delivery_test.exs`
- `hosts/operator/priv/static/assets/app.css` (extraction source), `hosts/operator/priv/static/assets/app.js`, `hosts/operator/lib/operator_host.ex`
- `mix.exs` (package `files:` allowlist)

**Registry audit:** shadcn not initialized (`components.json` absent; Elixir/Phoenix project) — registry safety section not applicable.

# Phase 26 — UI Review

**Audited:** 2026-12-20
**Baseline:** `26-UI-SPEC.md` (approved consumption-and-proof contract) and the inherited approved `25-UI-SPEC.md` chrome contract
**Screenshots:** not captured (no Fablebook dev server; `:8080` is a Traefik dashboard, `:4000` an unrelated Playstead app)
**Interaction captures:** off (`workflow.ui_interaction_capture` is false)

> **Evidence method.** This is a consumption-and-proof phase: it adds no UI surface and inherits the Phase 25 chrome values unchanged. The browser receipt is the hosted exact-head `e2e` run [50614551650](https://github.com/szTheory/fablebook/actions/runs/50614551650) on PR #180, job `e2e` (156178284057), head `b70cf9d336aedc8d072709d357bc02dd81f65693` (the merged head), step `bin/verify_e2e` **success**, `7 passed, 46 excluded`. The single CSP console error in that log is the intentional nonce-less inline-script positive control in `canvas_browser_fidelity_test.exs:244-272`, not the new proof. Anything not observed there or in code is `not-run`, never `pass` (ADR 0010).

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 3/4 | Docs deliverable is accurate; inherited empty-state apostrophe style is inconsistent (curly vs straight). |
| 2. Visuals | 3/4 | Core catalog chrome is browser-proven; the full-page `:unavailable` state renders outside `.ui-catalog`, so on vanilla its `h1` falls back to 16px/400 and the card has no page wrapper. |
| 3. Color | 3/4 | Palette faithful and accent-scoped; inherited undeclared translucent-ink sheet shadow and one ink control border. |
| 4. Typography | 4/4 | Exactly five sizes (13/14/16/20/24) and two weights (400/600); code block 14px/1.5 monospace. |
| 5. Spacing | 4/4 | Exact 4/8/16/24/32/48 scale, 12px exceptions, no 64px, no arbitrary values; every interactive target ≥44px. |
| 6. Experience Design | 2/4 | Hooks and zero-error proof are green, but the full-page unavailable state's only recovery link hardcodes the operator mount (404 on vanilla) and the vanilla host lacks the host-owned mobile disclosures. |

**Overall: 19/24**

**BLOCKER count: 1.** The full-page unavailable state on a non-operator host has no working recovery link; the browser proof never visits that state. The mobile inspector gap is a WARNING (inherited and assigned to the host by the approved contract, but not demonstrated by the committed vanilla example).

---

## Top 3 Priority Fixes

1. **The full-page unavailable state is broken on every host not mounted at `/admin/dev/fablebook`** — `lib/fablebook/book_live.ex:1708` hardcodes `href="/admin/dev/fablebook"` for `Return to Books`, and `:490` hardcodes the same for the no-Book brand link. On vanilla (mounted at `/dev/fablebook`) both 404. The state's copy (`:5`) says "Choose an available Scenario from the sidebar", but the `:unavailable` live-action branch at `:1016-1018` renders no sidebar. Because that branch is outside `.ui-catalog`, vanilla's Tailwind preflight (`hosts/vanilla/priv/static/assets/css/app.css:56-58`, `h1 { font-size: inherit; font-weight: inherit }`) makes "Screen unavailable" render at body size (16px/400) instead of the declared 24px/600, and `.unavailable-page` has no rule in the shipped CSS. — **Fix:** use `@book_info.path` (with a host-configurable fallback for the no-Book case) for both links; render the sidebar or change the copy for the full-page state; add `.unavailable-state h1` (24px/600) and a page wrapper rule to `assets/css/fablebook.css`; add a browser-proof visit to `/dev/fablebook/book` asserting the link target and computed `h1`. Rebuild the committed CSS with `bin/build_chrome_assets`.

2. **The vanilla host cannot open the mobile inspector** — the shipped CSS hides `.scenario-inspector` at ≤767px (`assets/css/fablebook.css:1107-1109`) and leaves `#scenario-attrs-toggle` `hidden` (`book_live.ex:799-808`); only the operator host carries the disclosure JS (`hosts/operator/priv/static/assets/app.js:116-188`). `hosts/vanilla/assets/js/app.js` has no `catalog-navigation-toggle` or `scenario-attrs-toggle` logic (verified by grep), so on the e2e host a phone-sized viewport cannot reach **Copy as scenario** in the inspector. The README documents the behavior as host-owned, but the committed example host does not demonstrate it. — **Fix:** copy the disclosure logic into `hosts/vanilla/assets/js/app.js`, or mark the vanilla example desktop-only in the README and add a docs drift assertion for the host-owned mobile sentence so it cannot silently age.

3. **Inherited copy and contract drift** — the empty-state apostrophe style is inconsistent: `book_live.ex:684` uses `Book’s` (U+2019) while `catalog_components.ex:25` uses `Book's` (U+0027); `26-UI-SPEC.md:126` still calls the Book-overview Scenario link "36px" although `assets/css/fablebook.css:440-445` is now `min-height: 44px`. — **Fix:** normalize one apostrophe style across both strings and the contract table; delete the stale 36px parenthetical from `26-UI-SPEC.md`.

---

## Detailed Findings

### Pillar 1: Copywriting (3/4)

**Verified.** The docs deliverable is correct and guarded:
- `README.md:121-135` names `<mount>/assets/css-:digest` and `<mount>/assets/js-:digest`, forbids a host-local Fablebook `<link>`/`<script>`, shows the vanilla merge line in one `javascript` fence, notes the operator-style `{...window.FablebookHooks}` merge, lists `canvas_pipeline`, `canvas_root_layout`, `csp_nonce_assign_key`, and marks the mobile `Browse`/`Attrs` disclosures and parent Canvas watcher as host JavaScript.
- `usage-rules.md:5-7` replaces the stale "no options" line with the three real options and the merge rule.
- `test/contract/docs_drift_test.exs` compares the documented asset paths, merge line, router schema, operator routes/session keys, vanilla workbench session, root layouts, ADR option sets, and a seeded divergence. `test/fablebook/install_docs_test.exs` still matches the README router fence to `hosts/vanilla/lib/vanilla_web/router.ex` (hosted `core` jobs green).
- The UI catalog strings are unchanged from the Phase 25 contract: `Copy as scenario` (`book_live.ex:929`), `Restore scenario` (:824), `Browse` (:509), `Attrs` (:807, :816), `Return to Books` (:1708), empty Book (:683-684), empty host (:962-963), empty components (`catalog_components.ex:24-25`), empty Journey (:663-664), empty attrs (:831-832), unavailable (:5, :1706-1707), expired Canvas (:1763, :1767), render failure/timeout/memory (:1764, :1769, :1757, :1772, :1775), clipboard success/failure (:939, :947, :949), invalid attrs (:936, :288), journey preview/step (:643, :1071).
- No generic labels (`Submit`/`OK`/`Cancel`/`Save`), no "variant"/"variation"/"sandbox", and no user-facing "workbench" in the rendered strings or docs (grep clean).

**WARNING — apostrophe inconsistency (inherited):** `book_live.ex:684` (`Book’s`, curly) vs `catalog_components.ex:25` (`Book's`, straight). Two adjacent empty states render different apostrophe glyphs.

**Minor — unenumerated shipped headings (inherited):** `No Journeys are listed for this Book.` (`book_live.ex:593`), `Available states` (:661), `Screen states` (:720), `Scenarios` (:740), `Journeys` (:585), `Steps` (:1053), and the visually hidden `Loading screen: …` (:768) are shipped chrome copy not listed in the contract table. Not defects, but the contract is incomplete relative to what ships.

### Pillar 2: Visuals (3/4)

**Verified.** The core catalog chrome is browser-proven on the exact head:
- `.ui-catalog` computed `display: grid`, first track `256px`; `.catalog-sidebar` sticky white with a `1px` `rgb(217, 214, 206)` right border; `.catalog-main` `32px` top/left padding and white; `.canvas-shell` `24px` padding and `1px` top border; `#book-canvas` `min-height: 680px` (`host_consumption_browser_test.exs:59-118`).
- The loaded sheet's `href` ends with `/dev/fablebook/assets/css-<current_hash>` and has parsed rules, so the shipped stylesheet is the source, not merely matching values (`:114-117`).
- Clear focal point: a single `h1` in `.catalog-main` above the 24/20/16/14/13px scale. No icon-only controls: `Browse` is a text button with a CSS chevron (`fablebook.css:1022-1049`); the brand lockup is an `<img alt="Fablebook UI catalog">` (`book_live.ex:491-496`). Landmarks are labelled (`aria-label`/`aria-labelledby` on sidebar, main, breadcrumbs, screen-states, scenario-navigation, canvas-shell, copy panel).
- The operator host's stylesheet no longer defines any chrome selector (`hosts/operator/priv/static/assets/app.css`; grep for `.ui-catalog`, `.catalog-sidebar`, `.catalog-main`, `.canvas-shell`, `#book-canvas`, `.scenario-inspector`, `.book-link`, etc. is empty), so the shipped sheet is the single visual source.

**BLOCKER-adjacent visual deviation — the full-page unavailable state is outside the chrome scope:** the `:unavailable` live-action branch (`book_live.ex:1016-1018`) renders `<main class="unavailable-page">` outside `.ui-catalog` (`:474-476`, closed at `:1014`). The shipped CSS scopes heading typography under `.ui-catalog :where(h1)` (`fablebook.css:15-21`, 24px/600) and has no `.unavailable-page` or `.unavailable-state h1` rule. On vanilla, Tailwind preflight resets `h1` to `inherit` (`hosts/vanilla/priv/static/assets/css/app.css:56-58`), so "Screen unavailable" renders at body size/weight rather than the declared 24px/600; on the operator, the host's bare `h1` rule (`hosts/operator/priv/static/assets/app.css:62-68`) masks the gap. The card also sits flush against the viewport because `.unavailable-page` has no padding/margin rule. This is code-derived, not browser-observed: the e2e proof visits only `/dev/fablebook` and the journey route.

### Pillar 3: Color (3/4)

**Verified.** Palette counts in `assets/css/fablebook.css`: `#fff` ×14 (dominant surfaces), `#f6f4ef` ×9 (secondary ground/tints), `#17181c` ×31 (ink: primary text, selection, focus, copy action), `#d9d6ce` ×18 (hairline), `#37393f` ×5 (muted ink), `#b42318` ×0 (destructive declared but unused, as the contract requires). No gilt or adopter palette colors. Accent is confined to the declared roles: focus outline (`:34-37`), `[aria-current="page"]` border plus `::before` bookmark (`:333-355`), `Copy as scenario` fill (`:876-889`), `Edited` chip border (`:801-807`), and primary text. The browser proof asserts the white sidebar and main panel; the warm secondary is code-verified (hover/selected tints, code block background, disabled action).

**WARNING — undeclared translucent-ink shadow (inherited, accepted in Phase 25):** `fablebook.css:1125` uses `box-shadow: 0 -8px 24px rgb(23 24 28 / 16%)`. It is derived from Ink but not declared in the Color table. The Phase 25 disposition accepted it as a preserved operator value; it remains undeclared in `26-UI-SPEC.md`.

**WARNING — Ink on a control border (inherited):** `.component-fallback select` uses `border: 1px solid #17181c` (`fablebook.css:258`) against the contract's "Do not apply Ink to every control or border." Single occurrence; the other controls use the hairline.

**Note.** The Phase 25 code-block role contradiction is resolved in `26-UI-SPEC.md:157-161`: Dominant no longer lists a code-block surface, and Secondary lists "code block background", matching `.scenario-copy-source { background: #f6f4ef }` (`:938`).

### Pillar 4: Typography (4/4)

**Verified.** The shipped stylesheet uses exactly the declared scale: `13px` ×9, `14px` ×4, `16px` ×8, `20px` ×2, `24px` ×1; weights `400` ×2 and `600` ×31. No other size or weight appears. `.scenario-copy-source` uses `font: 14px/1.5 ui-monospace, SFMono-Regular, Menlo, Consolas, monospace` (`fablebook.css:940`), matching "system monospace at 14px/1.5". Long labels wrap (`overflow-wrap: anywhere`) and prose measures are 60ch/65ch; no truncation.

**Note (not a CSS defect).** The `26-UI-SPEC.md:139` role table maps "child labels" to 13px/**400**, but `.book-overview-child-label` (`:425-430`), `.component-section h3` (`:171-178`), and `.scenario-group-heading` (`:296-305`) ship 13px/**600**. This is the accepted operator value, faithfully preserved; the role-table label is imprecise and should be corrected when the contract is next touched. The full-page unavailable `h1` runtime fallback is scored under Visuals because the shipped CSS scale itself is correct; the missing rule is a scoping issue.

### Pillar 5: Spacing (4/4)

**Verified.** Spacing is exact: 4/8/16/24/32/48px, with the declared 12px exceptions at `.components-tree` (`fablebook.css:108-111`) and `.component-tier + .component-tier` (`:155-157`). No `64px` and no arbitrary bracket values (grep clean). Geometry exceptions are present: 256px sidebar (`:41`), 680px canvas (`:993`), 1280px wide breakpoint (`:1133`), 12px sheet radius + 999px pills (`:804`, `:1124`), 2px/4px focus (`:34-37`), 1px borders, 60ch/65ch prose. Every interactive target is at least 44px: `min-height: 44px` appears 15 times; `#canvas-status`'s 22px is a non-interactive visually hidden live region. The former 36px `.book-overview-scenarios li > a` was raised to 44px in `f0fbad9` (PR #179), so the 44px floor is met. The browser proof asserts the 256px track, 32px main padding, 24px shell padding, and 680px canvas.

**Minor — stale contract value:** `26-UI-SPEC.md:126` still says "the 36px Book-overview Scenario link is a known Phase 25 warning". The shipped value is 44px (`fablebook.css:440-445`). The implementation is correct; the contract reference should be removed so a future executor does not reintroduce the smaller value.

### Pillar 6: Experience Design (2/4)

**Verified.** State coverage is strong and code-verified: empty Book, no-Book host, empty Journey, empty attrs, empty components; `#canvas-status` is a visually hidden polite live region (`book_live.ex:761-769`); typed error panels for expired token, render failure, timeout, and memory limit (`:1746-1775`); unavailable state (`:1701-1711`); clipboard failure exposes a labelled, focusable source block (`:941-956`); `Copy as scenario` is disabled while invalid or pending and carries `aria-busy` (`:913-927`); `Restore scenario` is recoverable (not destructive); reduced motion is scoped and collapses transitions/animations (`fablebook.css:1158-1170`); the journey Step `h3` has `tabindex="-1"` and the hook focuses it (`book_live.ex:1063`, `assets/js/fablebook.js:106-126`); the mobile sheet's Escape handling and focus restore live in the operator host (`hosts/operator/priv/static/assets/app.js:179-187`). The shipped hooks match the contract and remove their listeners on destroy (`assets/js/fablebook.js`). The hosted e2e receipt proves all three hook mounts and zero console/page errors on the new proof's navigation (`host_consumption_browser_test.exs:42-57`; `VanillaWeb.E2e.JsLogger` records both `page_error` and console `:error`, `playwright_ex/.../connection.ex:718-725`).

**BLOCKER — the full-page unavailable state has no working recovery on vanilla.** `book_live.ex:1708` hardcodes `href="/admin/dev/fablebook"`; the vanilla mount is `/dev/fablebook`, so the only link on `/dev/fablebook/book` 404s. The body copy at `:5` says "Choose an available Scenario from the sidebar", but the `:unavailable` live-action branch at `:1016-1018` renders no sidebar. `@book_info.path` is available in this state (`unavailable_socket/1` assigns `book_info: book`, `:1344-1360`) but is not used. The browser proof never visits `/dev/fablebook/book`, so the green e2e run does not cover this state. The no-Book brand link at `:490` has the same hardcoded target.

**WARNING — the vanilla host lacks the host-owned mobile disclosures.** The shipped CSS hides `.scenario-inspector` below 768px (`fablebook.css:1107-1109`) and leaves `#scenario-attrs-toggle` `hidden` (`book_live.ex:799-808`); only the operator host has the toggle JS (`hosts/operator/priv/static/assets/app.js:116-188`). `hosts/vanilla/assets/js/app.js` has none (grep for `catalog-navigation-toggle`, `scenario-attrs-toggle`, `scenario-inspector`, `is-open`, `matchMedia` is empty). On the vanilla host at ≤767px, the inspector and **Copy as scenario** are unreachable. The approved `26-UI-SPEC.md:213-217` assigns this to the host and the README says so, but the committed example host does not demonstrate it, so an adopter copying vanilla inherits the gap.

**Minor — the copy proof accepts either terminal outcome.** `host_consumption_browser_test.exs:151-161` waits for `.scenario-copy-success, .scenario-copy-failure`. That proves the hook ran, which is the mount claim, but it would also pass on a clipboard failure and does not assert the `Copied` text or that `aria-busy` clears. A tighter proof would assert the success branch (or explicitly record the failure branch as the observed outcome).

**Minor — the error collector is global.** `VanillaWeb.E2e.Errors` is a named Agent shared by every browser test and reset only in the new proof's `setup` (`host_consumption_browser_test.exs:37-40`). A late error from a prior test could land after the reset and flake the zero-error assertion. The hosted run passed; keying the Agent by test PID or resetting it in a per-test hook would remove the race.

---

## Registry Safety

Not applicable: `components.json` does not exist (Elixir/Phoenix project), and `26-UI-SPEC.md` lists no third-party component registry. The chrome is hand-authored CSS and JS.

---

## Files Audited

- `.planning/phases/26-host-consumption-and-browser-proof/26-UI-SPEC.md`
- `.planning/phases/26-host-consumption-and-browser-proof/26-CONTEXT.md`
- `.planning/phases/26-host-consumption-and-browser-proof/26-01-PLAN.md`
- `.planning/phases/26-host-consumption-and-browser-proof/26-01-SUMMARY.md`
- `.planning/phases/26-host-consumption-and-browser-proof/26-02-SUMMARY.md`
- `.planning/phases/26-host-consumption-and-browser-proof/26-03-SUMMARY.md`
- `.planning/phases/25-shipped-asset-contract-and-delivery-channel/25-UI-SPEC.md`
- `.planning/phases/25-shipped-asset-contract-and-delivery-channel/25-UI-REVIEW.md`
- `.planning/phases/25-shipped-asset-contract-and-delivery-channel/25-REVIEW-DISPOSITION.md`
- `assets/css/fablebook.css`, `priv/static/fablebook.css`
- `assets/js/fablebook.js`, `priv/static/fablebook.js`
- `lib/fablebook/book_live.ex`, `lib/fablebook/catalog_components.ex`, `lib/fablebook/assets.ex`
- `hosts/vanilla/assets/js/app.js`
- `hosts/vanilla/lib/vanilla_web/router.ex`
- `hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex`
- `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex`
- `hosts/vanilla/lib/vanilla_web/components/layouts/root.html.heex`
- `hosts/vanilla/config/test.exs`, `hosts/vanilla/test/test_helper.exs`
- `hosts/vanilla/test/support/e2e_js_logger.ex`
- `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs`
- `hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs`
- `hosts/vanilla/test/vanilla_web/canvas_browser_{smoke,containment,navigation,reload}_test.exs`
- `hosts/operator/priv/static/assets/app.js`, `hosts/operator/priv/static/assets/app.css`
- `hosts/operator/lib/operator_host.ex`, `hosts/operator/storybook/operator_book.ex`
- `hosts/operator/test/operator_host_test.exs`, `hosts/operator/test/controls_copy_test.exs`
- `test/contract/host_asset_consumption_test.exs`
- `test/contract/docs_drift_test.exs`
- `test/fablebook/assets_delivery_test.exs`
- `README.md`, `usage-rules.md`
- `.github/workflows/ci.yml`, `bin/verify_e2e`, `bin/verify_operator_host`, `bin/verify_ci_hosts`
- Hosted receipt: GitHub Actions run 50614551650, PR #180, job `e2e` 156178284057

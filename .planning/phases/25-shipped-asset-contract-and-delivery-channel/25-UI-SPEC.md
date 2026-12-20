---
phase: "25"
slug: "shipped-asset-contract-and-delivery-channel"
status: approved
shadcn_initialized: false
preset: none
created: "2026-12-19"
reviewed_at: "2026-12-19"
---

# Phase 25 — UI Design Contract

> Visual and interaction contract for shipping the UI catalog's chrome stylesheet and hook bundle. This phase moves the existing chrome into package assets; it does not redesign the UI catalog. The contract below describes and locks the chrome that already renders in `hosts/operator`, so extraction cannot regress it.

---

## Design System

| Property | Value |
|----------|-------|
| Tool | none (hand-authored plain CSS and hand-authored JS; no Tailwind build, no esbuild) |
| Preset | not applicable |
| Component library | none; server-rendered HEEx (`lib/fablebook/book_live.ex`, `lib/fablebook/catalog_components.ex`) plus the chrome classes |
| Icon library | none; text labels and the existing host-provided Fablebook lockup SVG. Do not add an icon set. |
| Font | Schibsted Grotesk, supplied by the host. The host keeps `@font-face`; the shipped stylesheet never declares a font face. System monospace for generated Scenario source. |

This is an Elixir/Phoenix project, so the shadcn gate is not applicable (not React/Next/Vite) and there is no component package to enumerate. The design system is the existing neutral catalog chrome defined in `hosts/operator/priv/static/assets/app.css`.

### Sources and scope

Pre-populated from `25-CONTEXT.md` (locked decisions), ADR 0003, ADR 0005, ADR 0013, `GLOSSARY.md`, `.planning/references/OWNER-UX-FEEDBACK.md`, and the current operator CSS and markup. The operator host's chrome is the visual source of truth; `hosts/vanilla` has no chrome CSS today. This phase adds no color, font, spacing value, motion value, or component. Phase 26 owns host consumption and the browser proof; every browser-observable claim below is `not-run` until then (ADR 0010).

### Asset delivery contract (UI-relevant)

| Property | Value |
|----------|-------|
| Authored source | `assets/css/fablebook.css`, `assets/js/fablebook.js` |
| Shipped asset | `priv/static/fablebook.css`, `priv/static/fablebook.js` |
| URL shape | `<mount>/assets/css-:digest` and `<mount>/assets/js-:digest` (lowercase MD5 path segment) |
| Response headers | `content-type: text/css` / `text/javascript`; `cache-control: public, max-age=31536000, immutable` |
| Stale digest | 404. Never serve different bytes under an immutable URL. |
| Tag shape | Nonce'd `<link rel="stylesheet" href={digest css}>` and classic nonce'd `<script src={digest js}>`; no `defer`, no `async`, no inline `<style>` |
| Drift | Committed bytes are identical to authored bytes; `bin/build_chrome_assets` copies, it does not minify or transform |
| Visual invariant | The rendered UI catalog is unchanged by extraction. No new design system, palette, font, spacing, or motion. |

The stylesheet is linked in both the UI catalog document and the Canvas document. Placement CSS therefore arrives as a digest-addressed link, not an inline `<style>` (ADR 0003 amendment); `test/contract/style_attr_test.exs` stays unchanged.

### Documentation consistency

Two accepted documents still describe the pre-Phase-25 chrome. Phase 25 amends them rather than silently contradicting them:

- ADR 0005's "Chrome assets" decision says `priv/static/fablebook.css` and `fablebook.js` are built with the standalone `tailwind`/`esbuild` Hex binaries. Phase 25 amends ADR 0005 to the hand-authored `assets/` source copied unchanged to `priv/static/` with the drift check: the drift check remains, the build step does not. The `.claude/CLAUDE.md` CSS summary ("standalone Tailwind v4 build committed to `priv/static`, with a drift check") is updated in the same phase to match.
- ADR 0013's "Visual system" line still says "system fonts, and `fb-` tokens in OKLCH". The chrome that Phase 10 reviewed and this phase ships uses Schibsted Grotesk and the hex neutral palette in the Color section below. The superseding owner feedback is `.planning/references/OWNER-UX-FEEDBACK.md` ("use the Fablebook mark/wordmark and Schibsted Grotesk where the surface calls for them"), distilled from INT-20261121-02 and the pinned brand intake, and ADR 0013's own 2026-11-21 product-language amendment. This UI-SPEC follows the shipped, owner-reviewed chrome; a future ADR 0013 amendment should record the font and palette supersession.

---

## Chrome Surface Inventory

Enumerated by `sed -n '99,1062p;1177,1304p;1313p;1315,1338p' hosts/operator/priv/static/assets/app.css | grep -oE '(\.|#)[a-zA-Z][a-zA-Z0-9_-]*' | grep -vE '^#[0-9a-f]{3,8}$' | sort -u` — 89 selectors — hand-authored CSS (no package, no version) — 2026-12-19.

This is a **non-exhaustive** list of known-good chrome selectors, never a closed allowlist: the executor may add a selector when the existing markup needs it, but may not add a new visual value. `.is-open` is a state selector, not a surface. `.book-tree` is the sidebar navigation-tree container, so it is a surface element and is listed under Catalog shell. The command's ranges exclude the host app's own content styles, the operator-preview and record-facts host rules at lines 1305-1312, and the host page rules. Line 1313 is the mobile block's closing brace and is included so the extracted block stays balanced; the mobile block runs 1177-1313.

| Surface | Selectors | Markup source |
|---------|-----------|---------------|
| Catalog shell | `.ui-catalog`, `.catalog-sidebar`, `.catalog-main`, `.catalog-brand`, `.catalog-navigation-toggle`, `.book-tree`, `.visually-hidden`, `.text-link`, `.empty-state`, `.unavailable-state` | `book_live.ex` |
| Sidebar navigation | `.book-link`, `.journey-list`, `.journey-link`, `.scenario-groups`, `.scenario-list`, `.scenario-link`, `.scenario-group-heading`, `.catalog-collection-heading`, `.journey-scenario-group` | `book_live.ex` |
| Components tree | `.components-tree`, `.components-empty`, `.components-empty-heading`, `.component-tier`, `.component-section`, `.component-entry`, `.component-name`, `.component-declarations`, `.needs-story`, `.component-reflection-error`, `.component-fallback`, `.component-no-values`, `.component-preview` | `catalog_components.ex` |
| Book overview | `.book-view`, `.book-description`, `.book-overview-collections`, `.book-overview-collection`, `.book-overview-journeys`, `.book-overview-journey`, `.book-overview-child-label`, `.book-overview-scenarios`, `.book-overview-scenario-group`, `.book-overview-empty`, `.book-overview-section`, `.book-component-overview` | `book_live.ex`, `catalog_components.ex` |
| Journey views | `.journey-view`, `.journey-scenarios`, `.journey-scenario-list`, `.journey-scenario-group-list`, `.journey-scenario-card`, `.journey-scenario-title`, `.journey-scenario-description`, `.journey-steps`, `.journey-step-index`, `.journey-step-list`, `.journey-step-gap`, `.journey-step-frame`, `.empty-journey` | `book_live.ex` |
| Scenario and Screen views | `.screen-view`, `.screen-heading`, `.breadcrumbs`, `.scenario-navigation`, `.scenario-navigation-label`, `.scenario-option`, `.scenario-option-group`, `.screen-description`, `.screen-states`, `.screen-state-option`, `.screen-state-title` | `book_live.ex` |
| Inspector and copy panel | `.scenario-inspector`, `.scenario-inspector-header`, `.scenario-edited`, `.scenario-restore`, `.scenario-attrs-toggle`, `.scenario-control-form`, `.scenario-boolean-input`, `.scenario-control-error`, `.scenario-state-error`, `.scenario-attrs-empty`, `.scenario-copy-panel`, `.scenario-copy-action`, `.scenario-copy-hint`, `.scenario-copy-success`, `.scenario-copy-failure`, `.scenario-copy-source` | `book_live.ex` |
| Canvas frame and document | `.canvas-shell`, `#book-canvas`, `#canvas-status`, `.canvas-document` | `book_live.ex` |

Enumerated by `grep -oE 'Fablebook[A-Za-z]+' hosts/operator/priv/static/assets/app.js | sort -u` — 3 hooks — hand-authored host copy (no package, no version) — 2026-12-19.

| Hook | Mount element | Contract | Today's source |
|------|---------------|----------|----------------|
| `FablebookCanvas` | `#canvas-screen` (Canvas document) | Phase 24 same-origin navigation interception for anchors and forms (skip modifier keys, `download`, `data-phx-link`, `phx-click`, non-`_self` targets, non-http(s), cross-origin and same-document URLs; push `fablebook_navigate` with path + query) and announce `{type: "fablebook:canvas", state: "ready", screen}` to the parent. Remove both listeners on destroy. | `hosts/vanilla/assets/js/app.js` (interception) + `hosts/operator/priv/static/assets/app.js` (announce). The shipped bundle unifies them and becomes the single source of truth. |
| `FablebookCopyScenario` | `#scenario-copy-action` | Read `data-copy-source`, write it to the clipboard, push `scenario_copy_result` with `{status: "copied"}` or `{status: "failed"}`. Remove the click listener on destroy. | `hosts/operator/priv/static/assets/app.js` |
| `FablebookJourneySteps` | `#journey-steps` | On mount and update, scroll the selected step into view and focus its `h3` unless a URL hash is present; no-op when the selected step has not changed. | `hosts/operator/priv/static/assets/app.js` |

Registration contract: one classic IIFE assigns `window.FablebookHooks = {FablebookCanvas, FablebookCopyScenario, FablebookJourneySteps}`. Hosts merge it with `hooks: {...colocatedHooks, ...(window.FablebookHooks || {})}` at LiveSocket construction. The library and installer never edit the host `app.js` (ADR 0019). The bundle is classic, not an ES module, so it executes before the host's deferred `app.js`; the Canvas document receives the same global from the host root layout's `app.js`.

Not shipped in this phase: the parent-side Canvas status watcher, the mobile `Browse` disclosure, and the mobile `Attrs` sheet toggle. Those are host JS today (`hosts/operator/priv/static/assets/app.js`) and are not part of the three-hook contract.

---

## Spacing Scale

The chrome uses these existing values. No value is added, removed, or rounded in this phase.

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | Inline gaps, compact row padding, list gaps |
| sm | 8px | Compact element spacing, nav row padding, card inner gaps |
| md | 16px | Default element spacing, panel padding, card padding |
| lg | 24px | Section padding, sidebar padding, Canvas shell padding |
| xl | 32px | Main content padding, brand separation |
| 2xl | 48px | Main content bottom padding |

Spacing exceptions (existing, non-token offsets; this phase adds no spacing value and preserves these pixels exactly): the components-tree offset and the tier-to-tier heading separation use **12px** — `.components-tree` and `.component-tier + .component-tier`. These are existing layout offsets, not part of the declared scale, and are not promoted to a token.

Other geometry exceptions (not spacing tokens): every interactive target is at least 44px high; the desktop sidebar is 256px; the Canvas frame is at least 680px high; the wide breakpoint is 1280px; the narrow sweep starts at 320px; prose measures are 60ch/65ch; the focus outline is 2px with a 4px offset; hairline borders are 1px; the mobile sheet radius is 12px and pills are 999px. `64px` is not used by the chrome today; do not introduce it.

---

## Typography

This phase changes no typography. The shipped stylesheet preserves the accepted Phase 10 chrome scale unchanged and must be pixel-identical to the current operator chrome; it adds no size, weight, or family. Changing the scale is a redesign and is out of scope. Following the Phase 12 precedent of deferring existing shell typography to Phase 10, this phase declares no typography values of its own; the five sizes below are the Phase 10 approved contract (`.planning/milestones/v0.9-phases/10-story-model-and-catalog/10-UI-SPEC.md`), reproduced here for reference only.

Preserved existing scale (reference — not re-declared by this phase):

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Metadata, error text, child labels, code | 13px | 400 | 1.4 |
| Body, labels, navigation rows, buttons | 14px | 400 | 1.5 |
| Section headings, nav labels, step titles | 16px | 600 | 1.4 |
| Book link and collection heading (existing intermediate size) | 20px | 600 | 1.25 |
| Page heading (`h1`) | 24px | 600 | 1.2 |

Two weights only: 400 and 600. The host keeps the font face; the shipped stylesheet re-expresses the chrome's heading and base typography under `.ui-catalog` so the chrome renders the same on a host with a CSS reset (for example, vanilla's Tailwind preflight). Generated Scenario source uses the system monospace stack at 14px/1.5. Use sentence case. Wrap long labels and values; do not truncate text needed to identify a Book, Journey, Scenario, attr, or control. Numeric values use tabular numerals only where the host already sets them; do not add font features to the chrome.

---

## Color

Keep the existing neutral allocation. The Canvas owns the rendered product's colors; the chrome never introduces a brand hue.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%) | `#FFFFFF` | Sidebar, main panel, Canvas shell, cards, inspector, code block surface |
| Secondary (30%) | `#F6F4EF` | Page ground, hover tint, selected-row tint, code block background, disabled action |
| Accent (10%) | `#17181C` | Active selection border and bookmark marker, visible focus outline, primary `Copy as scenario` action, primary text and selected status text |
| Hairline | `#D9D6CE` | Quiet dividers, card borders, sidebar edge, sheet shadow edge |
| Muted ink | `#37393F` | Existing secondary text: Book description, scenario group heading, empty overview copy, Journey step gap |
| Destructive | `#B42318` | Declared for destructive actions only; none are added in this phase and the chrome does not use it |

Accent is reserved for: the `[aria-current="page"]` selection cue (border, tint, bookmark marker), the visible keyboard focus outline, the `Copy as scenario` button, the `Edited` chip border, and selected/primary text. Do not apply Ink to every control or border. Invalid fields use explicit inline text plus `aria-invalid`; never color alone. Do not introduce gilt or adopter palette colors into the chrome.

---

## Copywriting Contract

Use concise, calm, sentence-case English. Preserve Book, Books, Story, Scenario, Journey, Step, Canvas, Attrs, Override, Control, Preset, Playground, Screen, and UI catalog meanings from `GLOSSARY.md`. Never call a Scenario a "variant" or "variation". Do not use "workbench" in user-facing copy. Buttons start with a verb where the action is a verb.

| Element | Copy |
|---------|------|
| Primary CTA | Copy as scenario |
| Secondary actions | Restore scenario · Browse · Attrs · Return to Books |
| Empty Book (no Scenarios) | Heading: “No Scenarios in this Book yet.” Body: “Explore this Book’s navigation, or add a Scenario to a Story.” |
| Empty host (no Book) | Heading: “No Book is available”. Body: “This development host has no compiled Book to display.” |
| Empty components | Heading: “No components are listed for this Book.” Body: “Add components to the Book's components list to browse them here.” |
| Empty Journey | Heading: “No Scenarios are declared for this Journey.” Body: “Add a Scenario function to the compiled Story to list it here.” |
| Empty attrs | Heading: “This Scenario has no editable attrs.” Body: “Select a Scenario with declared attrs to edit them here.” |
| Unavailable Scenario | Heading: “Screen unavailable”. Body: “This screen is unavailable in this Book. Choose an available Scenario from the sidebar.” |
| Expired Canvas link | Heading: “This Canvas link has expired”. Body: “Reload the UI catalog to refresh this Canvas” |
| Render failure | Heading: “Screen unavailable”. Body: “This Scenario could not be rendered.” Guidance: “Check the Scenario function and its component for errors.” |
| Render timeout | “This Scenario took longer than 2 seconds to render.” |
| Render memory limit | “This Scenario used more memory than the render limit allows.” |
| Clipboard success | Copied |
| Clipboard failure | “Could not copy the Scenario text. Select and copy it from the displayed code.” Source label: “Scenario source” |
| Invalid attr before copy | “Correct the invalid attr before copying the Scenario.” |
| Invalid typed attr | “Enter a valid value for this attr.” |
| Journey without a preview | “An ordered walkthrough is not available yet.” |
| Journey step with no Scenario | “Screen preview not available.” |
| Destructive confirmation | Not applicable. No destructive action is added. `Restore scenario` clears temporary Overrides and remains recoverable with Back; it is not destructive. |

Keep the existing loading/readiness status visually hidden but available to assistive technology (`#canvas-status`, polite live region). Show real failure guidance visibly. Do not add filler text, a visible Canvas heading, or a competing status line.

---

## Interaction Contract

### Focus and selected states

- Visible focus: 2px solid `#17181C` outline with a 4px offset on links, buttons, inputs, selects, the Canvas iframe, and the Scenario source block. In the shipped stylesheet scope this under `.ui-catalog` (and the Canvas document where a chrome control exists) so a host reset cannot remove it.
- Selected navigation: `[aria-current="page"]` on Book, Journey, Scenario and component links, Scenario options, and Screen state options. The cue is a 1px Ink border plus the warm `#F6F4EF` tint plus a 4px Ink bookmark marker at the left edge (`::before`, `clip-path: polygon(0 0, 100% 0, 100% 100%, 50% 78%, 0 100%)`). Keep all three parts; removing any one is a regression.
- Hover: background-color only, 120ms ease-out, on nav rows, Journey cards, Scenario options, and Screen state options. No transform, no shadow, no layout shift.
- Keyboard order follows document order. Do not use `role="tree"`. Focus must stay visible and unobscured.

### Navigation and selection

- The sidebar is a persistent left column at 768px and wider, with the Book tree, Journeys, Scenarios, and the tiered components tree. Selecting a Journey opens its Scenario overview in the main panel; selecting a Scenario opens the Screen view with the Canvas and inspector.
- Breadcrumbs link the Book and Journey parents to their overviews and mark the current Scenario as plain text. Sibling Scenario navigation stays near the breadcrumb. Long breadcrumb and navigation items wrap; they never widen the page.
- The Book overview mirrors the sidebar: Journeys, then Screens, Areas, Patterns, Primitives, with plural headings. A parent Book link opens the overview.

### Mobile layout (below 768px)

- `.ui-catalog` collapses to one column. The sidebar becomes a top bar with a bottom hairline; `.catalog-navigation-toggle` appears (JS removes `hidden`) as a full-width text button labelled `Browse` with a chevron. `aria-expanded="false"` hides `.book-tree`; `aria-expanded="true"` reveals it. Desktop navigation is visible before JavaScript runs.
- `.scenario-inspector` is hidden in flow; the `Attrs` button appears (JS removes `hidden`). Activating it adds `.is-open`: a fixed bottom sheet, full width up to 680px, `max-height: min(78vh, 720px)`, 12px top corners, upward shadow, scroll contained, safe-area bottom padding. Escape closes it and restores focus to `Attrs`. The selected Scenario and Canvas stay usable while it is closed.
- Main padding becomes `8px 16px 16px`; the Canvas shell padding becomes 4px; the Canvas document padding becomes 8px. Keep every control reachable at 320px and 200% text zoom with no horizontal page overflow.

### Wide layout (1280px and wider)

- `.screen-view` becomes two columns: the Canvas column `minmax(0, 1fr)` and the inspector column `minmax(300px, 360px)`. The inspector is sticky at 16px from the top with `max-height: calc(100vh - 32px)` and its own scroll. Between 768px and 1279px the inspector stays in flow below the Canvas, not sticky.

### Canvas frame and Canvas document

- `.canvas-shell` is the frame: 24px padding (4px mobile), 1px hairline border, white surface. `#book-canvas` is a block iframe at 100% width, at least 680px high, no border, white background. `#canvas-status` is a visually hidden polite live region; it carries no visible loading line. A real failure is visible guidance, never a spinner.
- `.canvas-document` is the Canvas document wrapper: `min-height: 100vh`, 16px padding (8px mobile), white background. Fablebook styles only this wrapper and the frame; the Scenario's own markup keeps the host app's styles.
- The Canvas renders through the host pipeline and root layout (ADR 0003). The shipped stylesheet is linked in the Canvas document so `.canvas-document` and `#book-canvas` stay styled after extraction.

### Shipped hooks

- The three hooks behave exactly as listed in the Chrome Surface Inventory. `FablebookCanvas` must include Phase 24's navigation interception; the operator's current hook copy lacks it, so the shipped bundle is the source of truth.
- The bundle is a classic IIFE assigning `window.FablebookHooks`. No `eval`, no `new Function`, no inline JS. No inline-style writes (`style=`, `style:`, `<style>`, `setAttribute("style", …)`, `cssText`); `test/contract/style_attr_test.exs` must pass unchanged. CSSOM property writes are allowed by that test but avoid them.
- Hosts merge the global into `LiveSocket` hooks; the library never edits host assets. The Canvas iframe receives the hooks from the host root layout's `app.js`, and the Canvas branch's nonce'd script runs before that deferred script.

### Nonce and asset loading

- Every Fablebook-authored `<link>` and `<script>` carries the configured nonce, including external asset tags, so a nonce-only CSP works. The nonce key is the validated `csp_nonce_assign_key` router option, default `:csp_nonce`; an unknown option fails as a typed `CompileError`.
- The UI catalog reads the configured key, not a hardcoded `:csp_nonce`. The Canvas session MFA reads `conn.assigns[csp_nonce_assign_key]` so the nonce survives the connected mount; `assign_new(:csp_nonce, fn -> nil end)` remains only as a fallback for direct mounts and tests.
- Asset responses are static bytes; the nonce belongs on the document tags, not on the asset response.

### Motion and reduced motion

- The chrome animates only background-color at 120ms ease-out. It never animates the Canvas; the subject's own motion always plays.
- Under `prefers-reduced-motion: reduce`, transitions collapse to 0.01ms. In the shipped stylesheet scope this rule under `.ui-catalog` and `.canvas-document` descendants so it does not leak a global `*` rule into the host page.

---

## Host-Owned vs Shipped Boundary

The shipped stylesheet must contain no host `:root`, `@font-face`, theme, or `body` rule (ASSET-02). Base element rules that the chrome depends on are re-expressed under `.ui-catalog`; the host keeps its own global versions.

| Rule | Owner | Notes |
|------|-------|-------|
| All selectors in the Chrome Surface Inventory, including responsive blocks and `prefers-reduced-motion` scoped to `.ui-catalog` / `.canvas-document` | Shipped | The extraction target |
| `.visually-hidden` | Shipped | Used by chrome and Canvas status |
| `.canvas-document`, `#book-canvas`, `#canvas-status`, `.canvas-shell` | Shipped | Needed in the Canvas document |
| Scoped base re-expressions under `.ui-catalog`: `box-sizing`, link color/underline offset, heading sizes/margins, `p` margin, focus-visible | Shipped | So the chrome renders the same on a host with a CSS reset |
| `:root` (color-scheme, font family, colors) | Host | Stays in `hosts/operator/priv/static/assets/app.css` |
| `@font-face` | Host | Never shipped; no font file ships |
| `body`, bare `*`, `::selection`, caret and input rules | Host | Global rules stay host-owned |
| Bare `a`, `h1`, `h2`, `p` base rules and the global focus-visible outline | Host | Kept; the shipped sheet adds only scoped chrome equivalents |
| Global `prefers-reduced-motion` `*` rule | Host | The shipped sheet scopes its own reduced-motion rule |
| `.host-home`, `.primary-link` | Host | Host page, not the UI catalog |
| `.operator-preview`, `.preview-brand`, `.preview-header`, `.preview-summary`, `.record-facts`, `.status-word`, `.illustrative-action`, `.illustrative-actions`, `.illustrative-notice`, `.empty-scenario` | Host | The operator Book's own Scenario content styles, not Fablebook chrome |
| `hosts/vanilla/assets/css/app.css` (Tailwind + daisyUI) | Host | Vanilla's own app styles; Phase 26 wires the shipped link |

---

## UI Considerations

Elements: E1 catalog shell and sidebar navigation (`nav`, `list-collection`, `interactive-control`, `static-content`); E2 Book and Journey overview collections (`list-collection`, `nav`, `static-content`); E3 Canvas frame and document (`media`, `interactive-control`); E4 Scenario inspector and copy panel (`form`, `interactive-control`, `static-content`); E5 mobile disclosures (`nav`, `interactive-control`); E6 shipped stylesheet and hook delivery (`media`, `interactive-control`). Applicable state considerations resolved: 29 covered or backstopped, 0 unresolved (22 explicit, 7 backstop). E5's `overflow` consideration is covered by the E1 sidebar backstop and the E4 sheet backstop below; the mobile disclosures add no separate overflow surface, so it has no dedicated row.

Probe provenance: `ui-consideration-probe.cjs` over the six elements reported 28 applicable and 2 unclassified (E3 Canvas, E6 asset delivery); both unclassified elements are reviewed manually below and are covered by the explicit rows. No applicable consideration is left unresolved, so the auto floor (backstop) was not needed to replace any explicit resolution.

Browser-observable backstops are proven in Phase 26's `e2e` lane. Phase 25 records them as contract constraints, not as passed checks (ADR 0010); content, plug, render, and drift tests are this phase's evidence.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| empty | E1 sidebar, E2 collections | ✅ covered | A Book with no Scenarios shows the documented empty Book copy; a host with no Book shows “No Book is available”; empty collections show their documented headings and bodies. |
| loading | E1, E2 | ✅ covered | Navigation and collections are server-rendered and same-LiveView patches are synchronous; no separate loading UI is added. The only loading signal is the visually hidden Canvas status. |
| error | E1, E2 | ✅ covered | A catalog reload failure renders the unavailable state with “Return to Books”; a rejected Scenario renders the unavailable copy. |
| overflow | E1 sidebar | 🧪 backstop | `{ statement: "The sidebar scrolls independently at short viewports and the page has no horizontal overflow at 320px.", verification: backstop }` |
| zero-one-many | E1, E2 | 🧪 backstop | `{ statement: "Zero, one, or many Books, Journeys, and Scenarios render in the same sidebar and overview structures with a single current-selection cue.", verification: backstop }` |
| long-text | E1, E2 | 🧪 backstop | `{ statement: "Long Book, Journey, Scenario, and component names wrap without truncation or widening the sidebar or page.", verification: backstop }` |
| empty | E2 Journey collections | ✅ covered | An empty Journey shows “No Scenarios are declared for this Journey.” with the add-Scenario body; an empty components list shows its documented copy. |
| loading | E2 Journey collections | ✅ covered | Journey previews come from the compiled Book and the live session; no remote loading state is introduced. |
| populated | E2 collections | ✅ covered | Journey cards show the Scenario title and its situation line; the Book overview mirrors the sidebar with plural tier headings. |
| partial | E2 Journey steps | ✅ covered | A step without a Scenario shows “Screen preview not available.” and the Journey still renders its other steps. |
| empty | E3 Canvas | ✅ covered | No selected Scenario renders the unavailable state, never an empty frame. |
| loading | E3 Canvas | ✅ covered | `#canvas-status` is a visually hidden polite live region; no visible loading line, and a real failure becomes visible guidance. |
| error | E3 Canvas | ✅ covered | Expired token, render failure, timeout, and memory-limit states use the documented headings and copy. |
| populated | E3 Canvas | ✅ covered | The Canvas renders through the host pipeline and root layout in a same-origin iframe. |
| long-text | E3 Canvas | 🧪 backstop | `{ statement: "Long Scenario titles wrap in breadcrumbs, Scenario navigation, and the Canvas frame label without widening the page.", verification: backstop }` |
| empty | E4 inspector | ✅ covered | No editable attrs shows “This Scenario has no editable attrs.” and the selection body. |
| loading | E4 copy action | ✅ covered | The copy action carries `aria-busy` while pending; no other async state is added. |
| error | E4 inspector and copy | ✅ covered | Invalid attrs keep the draft visible with inline text and `aria-invalid`; clipboard failure exposes the labelled source block and failure copy. |
| partial | E4 inspector | ✅ covered | Valid Overrides coexist with invalid drafts; `Copy as scenario` is disabled while any invalid draft exists. |
| overflow | E4 code block and sheet | 🧪 backstop | `{ statement: "The Scenario source block scrolls within its own max-height and the mobile sheet scrolls internally without widening the page.", verification: backstop }` |
| long-text | E4 inspector and code | 🧪 backstop | `{ statement: "Long attr labels, values, and generated source wrap or scroll within their containers and remain readable and selectable.", verification: backstop }` |
| loading | E5 mobile disclosures | ✅ covered | The disclosures have no async state; they are local toggles. |
| error | E5 mobile disclosures | ✅ covered | Before JavaScript runs, desktop navigation is visible and the disclosures stay `hidden`; a dead control is never exposed. |
| long-text | E5 mobile disclosures | 🧪 backstop | `{ statement: "The Browse and Attrs labels and a long Book title fit at 320px and 200% text zoom without horizontal overflow.", verification: backstop }` |
| empty | E6 asset delivery | ✅ covered | A stale or unknown digest returns 404; stale bytes are never served under an immutable URL. |
| loading | E6 asset delivery | ✅ covered | The stylesheet link and classic script are nonce'd; the classic script is not deferred, so hooks exist before the host's deferred `app.js`. |
| error | E6 asset delivery | ✅ covered | Digest mismatch is a 404; no console-error claim is made in this phase. |
| populated | E6 asset delivery | ✅ covered | Both tags carry the configured nonce and the responses carry `public, max-age=31536000, immutable`. |
| long-text | E6 asset delivery | ✅ covered | The bundle renders no text; there is nothing to truncate. |

---

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| Not applicable | None | No shadcn or third-party component registry is used; the chrome is hand-authored CSS and JS |

---

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: PASS
- [x] Dimension 3 Color: PASS
- [x] Dimension 4 Typography: PASS
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [x] Dimension 7 Inventory Provenance: PASS

**Approval:** approved

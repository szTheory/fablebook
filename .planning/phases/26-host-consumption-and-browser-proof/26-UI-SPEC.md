---
phase: "26"
slug: "host-consumption-and-browser-proof"
status: approved
shadcn_initialized: false
preset: none
created: "2026-12-20"
reviewed_at: "2026-12-20"
---

# Phase 26 — UI Design Contract

> Consumption-and-proof contract. The approved Phase 25 contract
> (`.planning/phases/25-shipped-asset-contract-and-delivery-channel/25-UI-SPEC.md`,
> `status: approved`) is the design baseline. Phase 26 consumes the shipped chrome and proves
> it in a browser; it adds **no** color, type, spacing, motion, or component value. Every
> browser-observable claim below is `not-run` until the hosted exact-head `e2e` receipt exists
> (ADR 0010).

---

## Design System

| Property | Value |
|----------|-------|
| Tool | none (hand-authored plain CSS and hand-authored JS; no Tailwind build, no esbuild) |
| Preset | not applicable |
| Component library | none; server-rendered HEEx from `lib/fablebook/book_live.ex` and `lib/fablebook/catalog_components.ex` |
| Icon library | none; text labels and the host-provided Fablebook lockup SVG. Do not add an icon set. |
| Font | Schibsted Grotesk, supplied by the host. The shipped stylesheet declares no font face. System monospace for generated Scenario source. |

This is an Elixir/Phoenix project, so the shadcn gate is not applicable (not React/Next/Vite)
and there is no component package to enumerate.

### Baseline inventory

Enumerated by `sed -n '99,1062p;1177,1304p;1313p;1315,1338p' hosts/operator/priv/static/assets/app.css | grep -oE '(\.|#)[a-zA-Z][a-zA-Z0-9_-]*' | grep -vE '^#[0-9a-f]{3,8}$' | sort -u` — 89 selectors — hand-authored CSS — 2026-12-19; and `grep -oE 'Fablebook[A-Za-z]+' hosts/operator/priv/static/assets/app.js | sort -u` — 3 hooks — hand-authored JS — 2026-12-19. Provenance is inherited from the approved Phase 25 contract (`## Chrome Surface Inventory`), which lists every selector and hook. Phase 26 adds none; the inventory is **non-exhaustive** and is not a closed allowlist for the executor.

### Sources and scope

Pre-populated from `26-CONTEXT.md` (locked decisions), the approved `25-UI-SPEC.md`,
`25-UI-REVIEW.md`, ASSET-07/ASSET-08/ASSET-09, `GLOSSARY.md`, and the current host files. This
phase has no new UI surface: it changes which asset source the two Host apps consume, proves
the result in the existing `e2e` lane, and corrects the docs. Any change to a visual value is a
regression against Phase 25, not a Phase 26 decision.

---

## Host Consumption Contract

Both Host apps merge the shipped global at `LiveSocket` construction and carry no local copy of
the three hooks. `BookLive` emits the nonce'd stylesheet link and classic script; hosts add no
Fablebook `<link>` or `<script>` to their root layouts.

| Host app | File | Required shape | Local copies removed | Host-only behavior retained |
|----------|------|----------------|----------------------|-----------------------------|
| Vanilla | `hosts/vanilla/assets/js/app.js` | `hooks: {...colocatedHooks, ...(window.FablebookHooks \|\| {})}` | `fablebookHooks` object; `announceCanvasState`, `sameDocument`, `destination` helpers | Topbar progress bar and the Phoenix live-reload block |
| Operator | `hosts/operator/priv/static/assets/app.js` | `hooks: {...window.FablebookHooks}` | Local `FablebookCanvas`, `FablebookCopyScenario`, `FablebookJourneySteps` definitions; any helper the deletion leaves unused | Parent-side Canvas status watcher (`[data-canvas-frame]` / `[data-canvas-status]`), mobile `Browse` disclosure (`#catalog-navigation-toggle` / `#catalog-navigation`), mobile `Attrs` sheet toggle (`#scenario-attrs-toggle` / `#scenario-inspector`) |

- **Delivery ownership:** the shipped tags come from `BookLive`. The classic script is not
  deferred, so `window.FablebookHooks` exists before the host's deferred `app.js` runs. A host
  never adds its own Fablebook asset tag.
- **Operator routing:** the operator keeps its hand-wired `live_session`, journey-preview
  session, and code reloader. It adds the two asset `get` routes and passes `asset_base` plus
  the configured nonce key through its `live_session` session, matching the macro's shape. It
  does not switch to the router macro.
- **Drift test:** a new `test/contract/host_asset_consumption_test.exs` names both host files
  explicitly and fails when either host lacks the `window.FablebookHooks` merge or defines any
  of the three hook objects locally. Vanilla additionally fails if
  `announceCanvasState`/navigation-interception copy reappears. The test is an addition (`A`),
  so ADR 0021 permits it alongside the host changes; no existing contract test is edited.

---

## Browser Proof Acceptance Contract

One new file under `hosts/vanilla/test/vanilla_web/` tagged `@moduletag browser: :chromium`,
`async: false`, run by `bin/verify_e2e` in the digest-pinned Playwright container. No new CI job
and no `ci.yml` change. The test navigates the UI catalog from a fresh full page load.

| # | Assertion | Target | Expected |
|---|-----------|--------|----------|
| 1 | Shipped stylesheet is applied | `.ui-catalog` | computed `display: grid`; first `grid-template-columns` track `256px` |
| 2 | Sidebar chrome is applied | `.catalog-sidebar` | computed `position: sticky`; `background-color: rgb(255, 255, 255)`; `border-right-width: 1px`; `border-right-color: rgb(217, 214, 206)` |
| 3 | Main chrome is applied | `.catalog-main` | computed `padding-top: 32px`; `padding-left: 32px`; `background-color: rgb(255, 255, 255)` |
| 4 | Canvas frame chrome is applied | `.canvas-shell`, `#book-canvas` | `.canvas-shell` computed `padding: 24px` and `border-top-width: 1px`; `#book-canvas` computed `min-height: 680px` |
| 5 | All three hooks are registered | `window.FablebookHooks` | `Object.keys(...)` sorted equals `["FablebookCanvas", "FablebookCopyScenario", "FablebookJourneySteps"]` |
| 6 | `FablebookCanvas` mounts | `#canvas-screen` inside `iframe#book-canvas` | the parent receives a `fablebook:canvas` message with `state: "ready"` and the screen id |
| 7 | `FablebookCopyScenario` mounts | `#scenario-copy-action` | after a click, a terminal copy outcome appears: `.scenario-copy-success` (“Copied”) or `.scenario-copy-failure`; a stuck `aria-busy="true"` with no outcome is a failure |
| 8 | `FablebookJourneySteps` mounts | `#journey-steps` with a non-empty `data-selected-step` | the selected Step’s `h3` receives focus |
| 9 | Zero browser errors | page + console | no `pageerror` event and no `console` event of type `error`, collected from before navigation and asserted empty at the end |

- **Collection starts before navigation.** The error collector is installed before the first
  `visit`, so load-time failures count. It may use PlaywrightEx's `js_logger` protocol hook or an
  init script that captures `console.error` plus `error`/`unhandledrejection`; either way it must
  observe the whole navigation.
- **No timing crutches.** No `Process.sleep`, fixed `setTimeout`, `async: true`, or screenshot
  diff. Assertions use the runner's wait primitives.
- **Real mounts only.** Each hook must mount on an element rendered by `BookLive`. Calling a hook
  function by hand or injecting a synthetic `phx-hook` element is not acceptable evidence.
- **Fixture requirement.** The vanilla fixture does not render a Journey today. The journey
  assertion needs a real `#journey-steps` element from `BookLive` with a preview and a selected
  Scenario (a `?scenario=` journey route). The plan may add the minimal vanilla journey fixture
  or session preview needed; it must not fabricate the element in the test.
- **Receipt.** The receipt is the hosted exact-head CI run in the existing `e2e` lane. A local
  Playwright run supplements but does not replace it. Any observation that did not run is
  `not-run`, never `pass`. The operator Host app makes no browser claim; its consumption is
  proved by the drift test and the host suite.

---

## Spacing Scale

Inherited unchanged from the approved Phase 25 contract. Phase 26 adds no value.

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | Inline gaps, compact row padding, list gaps |
| sm | 8px | Compact element spacing, nav row padding, card inner gaps |
| md | 16px | Default element spacing, panel padding, card padding |
| lg | 24px | Section padding, sidebar padding, Canvas shell padding |
| xl | 32px | Main content padding, brand separation |
| 2xl | 48px | Main content bottom padding |

Exceptions unchanged: the components-tree offset and tier-to-tier separation use **12px**;
interactive targets are at least 44px high (the 36px Book-overview Scenario link is a known
Phase 25 warning, not a value to copy); the desktop sidebar is 256px; the Canvas frame is at
least 680px; the wide breakpoint is 1280px; focus is 2px with a 4px offset; hairlines are 1px.
`64px` is not used; do not introduce it.

---

## Typography

Inherited unchanged. Five sizes, two weights, host-supplied Schibsted Grotesk.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Metadata, error text, child labels, code | 13px | 400 | 1.4 |
| Body, labels, navigation rows, buttons | 14px | 400 | 1.5 |
| Section headings, nav labels, Step titles | 16px | 600 | 1.4 |
| Book link and collection heading | 20px | 600 | 1.25 |
| Page heading (`h1`) | 24px | 600 | 1.2 |

Generated Scenario source uses the system monospace stack at 14px/1.5. No new size, weight, or
family in this phase.

---

## Color

Inherited unchanged. The Canvas owns the rendered product's colors; the chrome introduces no
brand hue.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%) | `#FFFFFF` | Sidebar, main panel, Canvas shell, cards, inspector |
| Secondary (30%) | `#F6F4EF` | Page ground, hover tint, selected-row tint, code block background, disabled action |
| Accent (10%) | `#17181C` | Active selection border and bookmark marker, visible focus outline, primary `Copy as scenario` action, primary text and selected status text |
| Hairline | `#D9D6CE` | Quiet dividers, card borders, sidebar edge |
| Muted ink | `#37393F` | Secondary text: Book description, scenario group heading, empty overview copy, Journey step gap |
| Destructive | `#B42318` | Declared for destructive actions only; the chrome does not use it and this phase adds none |

Accent is reserved for: the `[aria-current="page"]` selection cue, the visible keyboard focus
outline, the `Copy as scenario` button, the `Edited` chip border, and selected/primary text.
Do not introduce gilt or adopter palette colors into the chrome.

---

## Copywriting Contract

This phase adds no UI copy. The UI catalog strings remain exactly the approved Phase 25
Copywriting Contract; empty, loading, error, and destructive copy are unchanged. The copy
deliverable here is the **documentation surface**.

| Element | Copy |
|---------|------|
| Docs — shipped asset path | `<mount>/assets/css-:digest` and `<mount>/assets/js-:digest` |
| Docs — hook merge | `hooks: {...colocatedHooks, ...(window.FablebookHooks \|\| {})}` (one line; show the vanilla form and note the operator-style `{...window.FablebookHooks}` merge) |
| Docs — router options | `canvas_pipeline` (atom pipeline for the Canvas only), `canvas_root_layout` (`{module, template}` or `false`), `csp_nonce_assign_key` (default `:csp_nonce`) |
| Docs — delivery ownership | “Fablebook renders its own stylesheet link and classic script; do not add your own Fablebook `<link>` or `<script>`.” |
| Docs — host-owned mobile behavior | “The mobile `Browse` and `Attrs` disclosures and the parent Canvas status watcher are host JavaScript, not part of the shipped hooks. A Host app must provide them if it serves the UI catalog on phone-sized screens.” |
| `usage-rules.md` correction | Replace the stale “It takes a path and a Book module, and no options.” with the three real options above. Add: “Merge `window.FablebookHooks` into your `LiveSocket` hooks; never copy the three hooks into your app.” |
| UI empty/error/CTA copy | Not applicable; inherits the Phase 25 Copywriting Contract unchanged |
| Destructive confirmation | Not applicable; no destructive action is added |

`README.md` and `usage-rules.md` must match the shipped path and the real router options, and the
README router fence must keep matching `hosts/vanilla/lib/vanilla_web/router.ex` so
`test/fablebook/install_docs_test.exs` stays green. A new docs drift test compares the documented
router block and asset path against the host files; divergence fails rather than silently aging.
Use `GLOSSARY.md` vocabulary; never call a Scenario a “variant” or “variation”.

---

## Interaction Contract

### Hook registration and load order

- The shipped bundle is one classic IIFE assigning `window.FablebookHooks` with the three hooks.
  Hosts merge that global at `LiveSocket` construction and define no local hook object.
- The classic script executes before the host's deferred `app.js` on a full document load, so
  the global exists when the socket is constructed. The Canvas document receives the same global
  from the host root layout's `app.js`.
- `FablebookCanvas` includes Phase 24 navigation interception and the Canvas status responder;
  the operator's former local copy lacked interception, so the shipped bundle is the single
  source of truth. `FablebookCopyScenario` pushes `scenario_copy_result`. `FablebookJourneySteps`
  reveals and focuses the selected Step unless a URL hash is present.

### Host-only behavior

- The operator keeps the parent-side Canvas status watcher, the mobile `Browse` disclosure, and
  the mobile `Attrs` sheet toggle in its host `app.js`. These are host behavior, not part of the
  three-hook contract, and are not shipped.
- **Mobile layout amendment (closes the Phase 25 review warning):** the mobile disclosures are
  explicitly **host-owned**. The operator keeps them; a fresh Host app must provide them and the
  docs say so. No fourth hook and no installer-emitted script is added in this phase. The
  desktop `e2e` proof makes no mobile claim; the operator makes no browser claim.
- Escape closes the `Attrs` sheet and restores focus to `Attrs`; the selected Scenario and
  Canvas stay usable while it is closed. This behavior is unchanged.

### Motion

- No motion value is added. The chrome animates only background-color at 120ms ease-out; the
  Canvas is never animated; reduced motion collapses transitions to 0.01ms within `.ui-catalog`
  and `.canvas-document` descendants. Phase 26 changes none of this.

---

## Host-Owned vs Shipped Boundary

| Rule | Owner | Notes |
|------|-------|-------|
| All Phase 25 chrome selectors, responsive blocks, and scoped reduced-motion rule | Shipped | Unchanged; the browser proof reads these computed styles |
| `FablebookCanvas`, `FablebookCopyScenario`, `FablebookJourneySteps` and the `window.FablebookHooks` global | Shipped | Hosts merge, never copy |
| Nonce'd stylesheet link and classic script tags | Shipped | Emitted by `BookLive`; hosts add none |
| `:root`, `@font-face`, `body`, bare `*`, global focus and reduced-motion rules | Host | Stays in the host stylesheet |
| Topbar progress bar, live-reload block | Host | Vanilla `app.js` |
| Parent Canvas status watcher | Host | Operator `app.js` |
| Mobile `Browse` disclosure and mobile `Attrs` sheet toggle | Host | Operator `app.js`; documented as host-owned for every Host app |
| Operator Book Scenario content styles (`operator-preview`, `record-facts`, …) | Host | Not Fablebook chrome |
| `hosts/vanilla/assets/css/app.css` (Tailwind + daisyUI) | Host | Vanilla's own app styles |

---

## UI Considerations

No new UI surface is introduced, so there is nothing new to probe. The Phase 25 state coverage
stands unchanged. The browser proof converts the Phase 25 browser-observable backstops that it
actually exercises into covered rows; the rest stay inherited.

Applicable state considerations resolved: 0 new; 3 inherited browser-observable rows covered by
the proof, 4 remain backstops.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| populated | E1 catalog shell, E2 sidebar | ✅ covered | The fresh vanilla UI catalog renders with the computed chrome styles in the Browser Proof Acceptance Contract (rows 1–4). |
| error | E1/E3/E6 browser errors | ✅ covered | The browser reports zero `console` type-`error` events and zero `pageerror` events from before navigation to the end of the run (row 9). |
| populated | E3 Canvas | ✅ covered | Navigating to a Screen mounts `FablebookCanvas` on `#canvas-screen` and the parent receives `fablebook:canvas` ready (row 6). |
| overflow | E1 sidebar | 🧪 backstop | `{ statement: "The sidebar scrolls independently at short viewports and the page has no horizontal overflow at 320px.", verification: backstop }` — the e2e proof runs at the default desktop viewport. |
| zero-one-many | E1, E2 | 🧪 backstop | `{ statement: "Zero, one, or many Books, Journeys, and Scenarios render in the same sidebar and overview structures with a single current-selection cue.", verification: backstop }` |
| long-text | E1, E2, E3 | 🧪 backstop | `{ statement: "Long Book, Journey, Scenario, component, and Step names wrap without truncation or widening the page.", verification: backstop }` |
| error | E3 Canvas | 🧪 backstop | `{ statement: "Expired token, render failure, timeout, and memory-limit states render the documented headings and copy.", verification: backstop }` |
| empty, loading, partial, error | E1–E5 | ✅ covered | Inherited unchanged from the approved Phase 25 contract; not re-proven here. |

Browser-observable claims are Phase 26's own and are `not-run` until the hosted exact-head `e2e`
receipt exists (ADR 0010). Server-rendered markup alone is not a browser proof.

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

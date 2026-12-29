# Phase 35: Design system as a brand book - Research

**Researched:** 2026-12-29
**Domain:** Phoenix LiveView server-rendered chrome page (HEEx, SVG, hand-written CSS), Canvas iframes, canon tokens
**Confidence:** HIGH on codebase facts (read and probed this session); MEDIUM on two CSS behaviours noted below

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### Design contract
- `35-UI-SPEC.md` is approved and authoritative for composition, copy, geometry, states and verification hooks.

#### Decided autonomously
- [Planning] Q: "Any open grey area beyond the UI contract?" → Selected: "No" — the contract resolved all 72 considerations.

### Claude's Discretion
- Internal function-component layout and test file placement.

### Deferred Ideas (OUT OF SCOPE)
None.

**Phase boundary (verbatim):** "Redesign the Design system view (`?view=foundations`) as a brand book a person reads, per INT-20261228-05 and the approved `35-UI-SPEC.md`. No other surface changes."
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| INT-20261228-05 | Design system view read as a brand book: gamut with proportions instead of equal swatches, look book of real components, token names and values as quiet captions, pinned type and palette kept, Canvas keeps its own styles (`.planning/intent/sources/2026-12-28-05-design-system-as-brand-book.md`). It is an intent id, not a REQ row in `REQUIREMENTS.md`. | Canon coverage table, look book design (Pattern 2), test impact list, validation map |
</phase_requirements>

## Summary

The change is small in surface: `lib/fablebook/catalog_components/foundations.ex`, `lib/fablebook/book_live.ex` (two lines plus one attribute), `lib/fablebook/catalog.ex` (one Book option), `assets/css/fablebook.css` (copied to `priv/static`), and `hosts/operator` (Book declaration and tests). No new dependency, no JavaScript, no manifest or bundle golden change, and **no `test/contract/**` or `test/planning/**` file needs to change**, so no ADR 0021 test-only PR is required.

The largest planning risk is not the design. **The branch is already red before Phase 35 starts.** `ui-feedback-and-phase-35-contract` has 10 commits that have no upstream and have never run in CI. Local runs this session show 1 planning-test failure, 6 operator-host failures and 1 operator browser failure (details in "Baseline State"). The first plan must make the baseline green.

The canon holds everything the UI-SPEC draws, with three gaps a planner must handle: the plate component names cannot be derived from the catalog, per-plate light/dark is not honoured (Appearance overrides it, per recorded intent), and several tokens carry an inherited file-level `$description` that must never be printed as a role.

**Primary recommendation:** Plan 1 greens the baseline; then build pure canon view models plus function components; declare the five plates as a new `look_book:` Book option (same shape as `persona_tasks`); point plate iframes at the tokenless Canvas path.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Gamut shares, supporting fields, status, scale, contrast view models | Library (pure functions over the compiled canon) | — | Testable without a browser; root lane can load the operator canon |
| Page composition and markup | Frontend server (LiveView SSR) | — | Read-only page, no `phx-*`, no hook |
| Geometry, responsive layout, motion demo, reduced motion | Static chrome CSS (`priv/static/fablebook.css`) | Book `catalog_stylesheet` | No inline styles allowed |
| Plate data (title, story, scenario, component) | Book declaration (host code) | Library validation in `catalog.ex` | Logistify names must not be hard-coded in the library |
| Plate rendering | Canvas LiveView in an iframe (host pipeline, root layout, host CSS) | `fablebook.js` theme propagation | ADR 0003 two visual systems |

## Baseline State (verified this session, before any Phase 35 code)

| Lane | Result | Failures |
|------|--------|----------|
| `test/planning` plus `asset_css_content`, `asset_drift`, `style_attr`, `canon_source` contract tests | 80/81 | `test/planning/planning_state_test.exs:20` |
| Operator host, `catalog_ui`, `dispatch_board`, `driver_app` | 96/99 | `catalog_ui_test.exs:882`, `catalog_ui_test.exs:967`, `driver_app_test.exs:189` |
| Operator host, other files except `catalog_reload_test.exs` | 102/105 | `journey_catalog_test.exs:10`, `journey_catalog_test.exs:33`, `operator_host_test.exs:220` |
| Operator browser proofs (own server on 4019) | 16/17 | `operator_browser_test.exs:354` |

`catalog_reload_test.exs` was **not-run** (it writes probe files into `storybook/`, which would reload the owner's preview). Vanilla browser proofs and `verify_operator_host_prod` were **not-run**. The root suite result is under "Root suite baseline" at the end of this section.

Causes and fixes:

| Failure | Cause | Fix |
|---------|-------|-----|
| planning `snapshot_phases`, `active_phase_owner "35"` | Phase 35 is in `ROADMAP.md` but not in `.planning/state.json` or `PHASE-MAP.json` `additional_phases`. Reproduced on a clean `git archive HEAD` export. | Add `{"number": "35", "name": "Design system as a brand book", "status": "pending"}` to `state.json` `phases`, and an `additional_phases` entry `{"milestone_key": "logistify-showcase", "milestone_name": "Logistify Showcase and Design Canon", "phase": 35, "name": "Design system as a brand book", "status": "future-pending", "depends_on": ["logistify-showcase:31"]}` to `.planning/migrations/2026-11-11-milestone-reset/PHASE-MAP.json`. Verified on a scratch copy: `errors: []`. |
| `catalog_ui_test.exs:882`, `:967` | Review line no longer counts confirmed entries (INT-20261228-03: "Do not report entries that are confirmed") | Update the expected strings; do not revert the behaviour |
| `journey_catalog_test.exs:10`, `:33`, browser `:354` | Sidebar now lists journeys without steps (commit `92829c0`; INT-20261228-04: "The sidebar lists Journeys only. It does not nest steps.") | Update the tests; the Journey page keeps its own step index |
| `driver_app_test.exs:189` | `min-height: calc(100vh - 2px)` from the canvas-fill fix (`66b178d`) | Reconcile the allowed list or the CSS; keep the fill behaviour (INT-20261223-11) |
| `operator_host_test.exs:220` | `gap: 10px; margin: 10px 0 0` in `.foundations-type-meta` (`assets/css/fablebook.css:1556-1557`); `.persona-tasks h3` also has a `6px` margin | Fix the CSS (multiples of 4). Do not relax the gate. |

These are all host tests or planning data, not contract tests. Planning data (`state.json`, `PHASE-MAP.json`) is outside the ADR 0021 guard table. The branch also adds `.planning/intent/**` files, so no `test/planning/**` file may be modified in the same PR. Whether the UI-feedback commits ship as their own PR first is a phase-structure call; doing so keeps the Phase 35 PR reviewable.

### Root suite baseline

`mix test` at root: 1493/1494 passed, 16 excluded (`floor`, `prod_guard`, `release` tags, so those are **not-run**), 351.6 s. The single failure is the same `planning_state_test.exs:20`. Format, Credo, `xref`, docs and Dialyzer were **not-run** for this baseline.

## Project Constraints (from CLAUDE.md)

- Never lower a quality gate to finish a phase; split instead. At most 5 plans; every phase ends in a merged green PR; push early.
- Never edit a contract test in the same PR as the implementation it guards (ADR 0021). Never auto-accept a visual baseline.
- No runtime eval, no atoms from input (ADR 0004). No new dependency without an ADR; adopters never need Node.
- Chrome CSS is committed to `priv/static` with a drift check; never touch the host's `app.js` or Tailwind config.
- Code is idiomatic and self-documenting, no restating comments; internal modules get `@moduledoc false`; at most 25 public modules.
- Vocabulary from `GLOSSARY.md`; never "variant", "variation" or "sandbox".
- No PII in git (no email addresses, no absolute home paths).
- UI work: read `.planning/references/OWNER-UX-FEEDBACK.md`; run an adversarial pre-presentation pass (hierarchy, first useful content, terms, keyboard/focus, responsive, long content, empty states); confirm the preview runs from this checkout before citing it.
- Before push: format, compile with warnings as errors, `credo --strict`, `xref` (`bin/pre_push`). Run affected workflows locally before hosted CI. Record hosted CI durations against the previous run.
- `.planning/VERIFICATION.md` governs: automate acceptance checks; an unrun check is `not-run`.
- Start edits through a GSD workflow (`/gsd-execute-phase`).

## Standard Stack

No packages are installed, so the Package Legitimacy Audit does not apply.

| Tool | Version | Use |
|------|---------|-----|
| Phoenix function components + HEEx | in `mix.lock` | Page sections |
| SVG presentation attributes (`fill`, `x`, `width`, `rx`) | — | Canon colours without `style=` |
| Hand-written CSS, `bin/build_chrome_assets` (`cp` to `priv/static`) | — | Geometry, motion, responsive |
| `PhoenixTest.Playwright` | `== 0.19.0` (`hosts/operator/mix.exs`) | Browser proofs |

## Architecture Patterns

### System Architecture Diagram

```
Book module (__fablebook_book__)            host design/ (brand + product canon)
  canon: [...]   look_book: [...]  (new)               |
        |                                              v
        v                                    Canon.load (contrast checked at build)
  Catalog.build -> normalize_book (validate look_book) -> catalog.book, catalog.canon
        |
  GET /book/operator?view=foundations
        v
  BookLive -> foundation_sections("foundations") = [:palette, :type, :scale, :lookbook, :contrast]
        |     plate_src = fn entry -> canvas_path(@book_info, entry) end
        v
  Foundations component
     view models (pure): gamut / supporting / status / scale / contrast / plates
        | HEEx + SVG                                  \
        v                                              -> <iframe loading="lazy"> x5
  chrome CSS                                                   |
                                                               v
                             Canvas LiveView through host pipeline, root layout, host CSS
                             (parent sets data-fablebook-theme on every iframe)
```

### Recommended Project Structure

`foundations.ex` is already 755 lines and also serves the persona, job and domain-language views. Recommended (discretion): keep it as the entry component and move the new logic into `lib/fablebook/catalog_components/foundations/` (for example `palette.ex` pure view models, `brand_book.ex` function components), all `@moduledoc false`. The tarball test derives its expected list from `lib/**`, so new files need no allowlist change.

### Pattern 1: Canon-derived view models

Order everything explicitly. Map iteration and string sorting give wrong orders here:

| Data | Required order or rule |
|------|------------------------|
| Core colours | existing `@color_order` |
| Status | `delivered, delayed, failed, in-transit` (the current page sorts alphabetically) |
| Signal fields | `Signal` = `color.signal.signal.*`, then `Display accent` = `color.signal.signal-deep.*` (label map; `humanize` would give "Signal deep") |
| Space tokens | numeric by last path segment (`"10"` sorts before `"2"` as text) |
| Remaining space values | all `dimension.space.*` whose path is not one of the scheme-mapped `space-1..4` role paths |
| Radius chips | from `canon.tokens` `dimension.radius.*`, not the scheme (only `console` is scheme-mapped) |
| Contrast rows | only pairs present in `canon.contrast`; today `contrast_rows/1` maps the fixed 8-name list even if a pair is undeclared |

### Pattern 2: Book-declared look book

**Why a Book option:** `catalog.ex` builds a closed map, so an unknown Book key is silently dropped [VERIFIED: `lib/fablebook/catalog.ex:464-485`]. The component names cannot be derived either: the driver story's subject is `StopScreen`, which delegates [VERIFIED: `hosts/operator/lib/operator_host/components/stop_screen.ex:29-33`: `do: OperatorHost.Components.HandOver.hand_over(assigns)` and `do: OperatorHost.Components.FailedReason.failed_reason(assigns)`]. `persona_tasks` is the precedent: Book data of the shape `{label, story, scenario, icon}`, validated in `valid_persona_tasks?/1` (`catalog.ex:500-515`) and resolved against scenarios, dropping misses (`foundations.ex:625-631`). Reuse that shape and resolution.

Resolution rules: title from the declaration; Scenario title from `scenario.title`; section from the story (may be `nil`, so reject nils before joining with ` · `); phone plate when `CatalogComponents.story_viewports(story)` matches `[{:phone, _, _}]` (same test as `phone_only?/2`, `book_live.ex:1897-1900`). Unresolved entries are omitted, which gives the required empty state for any Book without them.

### Pattern 3: Plate frames use the Canvas path without a token

`canvas_path/2` and `canvas_src/2` are private in `book_live.ex` (lines 1866-1868 and 163-175), so pass a function attribute, `attr :plate_src, :any, default: nil`, like `persona_path`.

`canvas_src/2` returns the plain path when the signer is `nil` (`defp canvas_src(nil, path), do: path`), and the Canvas accepts a missing token (`defp canvas_topic(_socket, nil), do: {:ok, nil}`, `book_live.ex:121`). Recommend passing only `canvas_path/2`:

- The token only lets Canvas events reach the parent event log. The Design system page has no event log.
- With a token, max age is 300 s signed at a 60 s bucket (`canvas_token.ex:7,10,36`), so effective life is 240-300 s. A `loading="lazy"` plate first scrolled into view after that renders "This Canvas link has expired" (`book_live.ex:2216`). A page meant to be read hits this.
- With a token, every frame also reloads once when the parent connects and `src` gains `?fbt=`.

### Anti-Patterns to Avoid

- **`data-canvas-frame` or `phx-*` on plates:** the operator `app.js` queries `[data-canvas-frame]` for its status line.
- **Hard-coding plate ids or `OperatorHost` modules in `lib/`.**
- **New `foundations-status` usage for contrast marks:** use a distinct class such as `foundations-contrast-mark`.
- **A JS mechanism to pin a plate's colour scheme:** contradicts Appearance (below).

## Canon Coverage: does the canon contain what the UI-SPEC assumes?

| Assumption | Verdict | Evidence |
|------------|---------|----------|
| Share sentence on all 10 core colours, both sums 100 | Yes | `logistify.tokens.json` lines 16-135: `About 58/24/10/4/4% of a light screen.`, `About 60/24/8/4/4% of a dark screen.` |
| Share position | Number sits at the **end** of the description | e.g. `"The default background: pages, the driver app and the portal. About 58% of a light screen."` "Leading" in the UI-SPEC means the number after `About`; do not anchor the regex at the start. |
| 34 colour tokens; descriptions on secondary, signal, status | Yes | Catalog build probe; token file walk |
| Space 1..20 (11 values), radius `console` 4, `portal` 6, `driver-app` 8 | Yes | token file `dimension` |
| `motion.duration.move` 200 ms, `motion.easing.enter` | Yes | also `press 100, reveal 150, bar 250`, `exit`; plus artwork `logo-sting`, `stroke-start`, `stroke-stop` outside `duration`/`easing` |
| 6 type specimens, 8 contrast pairs in both schemes | Yes | probe; `contrast.ex:6-15` |
| Five Scenario ids | Yes | `dispatch_board` "The dispatch board" (light), `board_empty` "Empty board" (dark), `board_loading` "Loading board" (dark), `driver_hand_over` "The hand-over" (light), `driver_failed_stop` "What happened?" (light); `dispatch_board.ex:255-329`, `driver_app.ex:328-373` |
| `catalog.stories` available in the component | Yes | `foundations.ex` already does `Enum.flat_map(assigns.catalog.stories, & &1.scenarios)` |
| Component module names for plates | **No** | Pattern 2 |
| Per-plate light/dark | **Not honoured** | below |

**Inherited descriptions:** `description: Map.get(node, "$description", inherited.description)` (`canon/tokens.ex:268`, group inherit at 308-315). `dimension.space.*`, `dimension.radius.portal` and `typography.body` inherit the file blurb ("Logistify brand tokens, version 1.0. ..."). Render descriptions for colour tokens only.

**Per-plate scheme:** a headless probe of the five Canvas URLs showed `board_empty` and `board_loading` render light under Appearance light, and the three light Scenarios render dark under dark. The parent sets `data-fablebook-theme` on every iframe (`assets/js/fablebook.js:202-217`) and host CSS gives it higher specificity than `data-scheme`. This is intended: `GLOSSARY.md` defines Appearance as overriding a Scenario's declared scheme, and INT-20261223-11 says "The appearance picker drives the demo app rendered in the canvas as well as the catalog chrome. An in-canvas per-screen override is optional and only if it stays simple." Verbatim intent outranks the UI-SPEC's `(light)`/`(dark)` annotations, which describe the authored Scenarios. No verification hook asks for pinned schemes. Plan no new mechanism.

## Existing Tests And Guards: what Phase 35 will break or must satisfy

### Operator host tests that pin the old markup (change with the implementation)

| Location | Pins | New expectation |
|----------|------|-----------------|
| `catalog_ui_test.exs:747-769` | `h3.foundations-group-label` Light/Dark/Secondary/Signal/Status; 34 `foundations-swatch`; `<dt>` role names | gamut blocks, fields, strip; bars and chips |
| `catalog_ui_test.exs:782-789` | `=~ "foundations-swatch"` | a new class |
| `catalog_ui_test.exs:803-830` | ids `foundations-tokens, -type, -contrast`; 7 `foundations-role-row` | `-palette, -type, -scale, -lookbook, -contrast` |
| `catalog_ui_test.exs:849` | `refute id="foundations-tokens"` on the language view | passes vacuously after the rename; refute `foundations-palette` |
| `catalog_ui_test.exs:941-965` | `contrast_pairs` helper matches `<h3 class="foundations-contrast-pair">` | pair name is no longer a heading (h3 is for sub-groups only) |
| `catalog_ui_test.exs:970` | `refute ... =~ "foundations-status"` | **fails** on the mandated `foundations-status-strip`; refute `class="foundations-status"` instead |
| `catalog_ui_test.exs:1024` | "No spacing, radius or motion roles..." | "No spacing, corners or motion roles..." |
| `catalog_ui_test.exs` `render_foundations/2` | passes no plate function | pass it, or keep the attr optional |
| `operator_browser_test.exs:160-209` | headings `Color, Typography, Spacing, corners and motion, Contrast pairs`; swatch 34; role rows 7 | `Palette, Typography, Spacing, corners and motion, Look book, Contrast`; new counts |

Only these two test files, `foundations.ex` and `fablebook.css` reference the old selectors or ids.

### Guards the new code must satisfy unchanged

| Guard | Rule |
|-------|------|
| `test/contract/style_attr_test.exs` | No `\bstyle\s*=`, `style:`, `"style"`, `:style`, `<style` in `lib/**`. Note `font-style=` also matches. |
| `test/contract/asset_drift_test.exs` | `priv/static` equals `assets`: run `bin/build_chrome_assets` |
| `test/contract/asset_css_content_test.exs` | No bare element, top-level `*`, `:root`, `body` rules; balanced braces; the **first** `@media (prefers-reduced-motion: reduce)` block's first selector list must start `.ui-catalog` or `.canvas-document`; the **first** `@media (max-width: 767px)` block is checked. Add rules inside the existing blocks, not in new earlier ones. |
| `hosts/operator/test/operator_host_test.exs:220-357` | Across all shipped chrome CSS: `font-size` only 13/14/16/20/24px; `font-weight` only 400/600; every `gap`/`margin`/`padding` number is px and a multiple of 4 (no `em`, `rem`, `%`, `vw`, `2px`, `6px`, `10px`) |
| `catalog_ui_test.exs:791-800` | No `#f0501e` / `#ff6a3d` in chrome CSS |
| `bin/verify_operator_host` | Runs an **explicit file list**; a new operator test file must be added or it never runs in CI |

No manifest or bundle golden changes: the manifest projects only Book `id`, `title`, `description`.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead |
|---------|-------------|-------------|
| Plate URL | String concatenation | `canvas_path/2` |
| Phone detection | New viewport logic | `CatalogComponents.story_viewports/1` |
| Missing-scenario handling | Error branches | The `persona_tasks` comprehension (filters misses) |
| Contrast maths | Recompute | `canon.contrast` report (`stated`, `minimum`) |
| Hex and value formatting | New formatters | existing `color_hex/1`, `color_hex_at/2`, `dimension/1`, `humanize/1` |
| Theme into frames | New JS or params | existing `applyToCanvasFrames` |

## Common Pitfalls

1. **Stretched SVG text.** The UI-SPEC asks for `viewBox="0 0 100 12" preserveAspectRatio="none"` with `<text>` inside segments. Measured: "58%" at 13px renders 238x69 px inside such a viewBox versus 24x15 px in an unscaled layer. Keep the viewBox on a **nested** `<svg>` holding the rects and put labels in the outer SVG with percentage `x`. Widths stay 0-100 viewBox attributes, so the contract holds.
2. **Breakpoint contradiction inside the UI-SPEC.** The anatomy table hides percentages below 480px; the responsive table hides them below 768px and says no new breakpoint. Put the hide rule in the existing `max-width: 767px` block; it satisfies both.
3. **Legend columns without a new breakpoint.** Use `grid-template-columns: repeat(auto-fit, minmax(min(100%, 440px), 1fr))`, tuned so two columns appear at the 1280 width.
4. **Motion demo values live in CSS.** Without inline styles the chrome CSS cannot read canon values, so `200ms` and `cubic-bezier(0.2, 0.7, 0.3, 1)` are written into the stylesheet while the caption reads the canon. Add a test asserting the CSS equals the operator canon's `motion.duration.move` and `motion.easing.enter`. Another Book with different values would see its caption disagree with the demo; note it, do not solve it here.
5. **Reduced motion.** Define the animation inside `@media (prefers-reduced-motion: no-preference)` so rest is the default. Toggle the two captions inside the existing `reduce` block, after its first rule. The existing block also forces one 0.01ms iteration on `.ui-catalog *`, so never rely on the animation's end state.
6. **Plate clipping at contract heights.** Probe at 1280px: hand-over content is 516px in a 476px viewport ("Back" cut), the board 404 in 356. Frames scroll internally, so nothing is lost, but the owner disliked hard bottom cuts on screen views (INT-20261223-11). Heights are contract geometry: keep them and include this in the visual review.
7. **Lazy frames in browser tests.** Scroll each plate into view before waiting for content (`wait_for_frame` already does).
8. **`String.to_integer` is fine; `String.to_atom` is not.** Component modules come from host code and are validated with `is_atom/1`; never build atoms from strings.
9. **`mix xref` / Credo / docs.** `mix ci` compiles with warnings as errors and runs `credo --strict` and `docs --warnings-as-errors`.

## Code Examples

New names (`look_book`, `plate_src`, `foundations-appear`) are proposals.

```elixir
# hosts/operator/storybook/catalog_artwork.ex  (tuple order matches persona_tasks)
look_book: [
  {"Status chips and rows", "dispatch_board", "dispatch_board", OperatorHost.Components.DispatchBoard},
  {"Primary and secondary actions", "driver_app", "driver_hand_over", OperatorHost.Components.HandOver},
  {"Empty state", "dispatch_board", "board_empty", OperatorHost.Components.DispatchBoard},
  {"Loading", "dispatch_board", "board_loading", OperatorHost.Components.DispatchBoard},
  {"Reason choices", "driver_app", "driver_failed_stop", OperatorHost.Components.FailedReason}
]
```

```elixir
# share derivation and fallback (UI-SPEC rules 3-5)
@share ~r/About (\d+)% of a (?:light|dark) screen/

def share(%{description: text}) when is_binary(text) do
  case Regex.run(@share, text) do
    [_, digits] -> String.to_integer(digits)
    nil -> nil
  end
end

def share(_token), do: nil

def widths(shares) do
  missing = Enum.count(shares, &is_nil/1)
  rest = 100 - Enum.sum(Enum.reject(shares, &is_nil/1))

  cond do
    missing == 0 and rest == 0 -> {:declared, shares}
    missing == 1 and rest > 0 -> {:declared, Enum.map(shares, &(&1 || rest))}
    true -> {:equal, Enum.map(shares, fn _ -> 100 / length(shares) end)}
  end
end
```

```heex
<svg class="foundations-gamut-band" width="100%" height="56" aria-hidden="true">
  <svg width="100%" height="100%" viewBox="0 0 100 12" preserveAspectRatio="none">
    <rect :for={s <- @segments} x={s.x} width={s.width} height="12" fill={s.hex} />
  </svg>
  <text :for={s <- @labels} x={"#{s.x + s.width / 2}%"} y="50%" text-anchor="middle"
        dominant-baseline="central" fill={s.label_hex}>{s.share}%</text>
</svg>
```

Outer 4px corners: `border-radius: 4px; overflow: hidden` on `.foundations-gamut-band` [ASSUMED to clip in all target browsers; check visually].

```css
@media (prefers-reduced-motion: no-preference) {
  .ui-catalog .foundations-motion-block {
    animation: foundations-appear 2000ms infinite;
  }
}

@keyframes foundations-appear {
  0% { opacity: 0; transform: translateY(8px); animation-timing-function: cubic-bezier(0.2, 0.7, 0.3, 1); }
  10%, 100% { opacity: 1; transform: none; }
}
```

The 2000ms loop is the presentation interval; 10% of it is the canon's 200ms move.

```elixir
# book_live.ex
defp foundation_sections("foundations"), do: [:palette, :type, :scale, :lookbook, :contrast]

# in the <CatalogComponents.Foundations.foundations> call
plate_src={fn entry -> canvas_path(@book_info, entry) end}
```

Also update the component's `attr :sections` default and the notice guard (`:if={:tokens in @sections}` to `:palette`).

```elixir
# browser proof for reduced motion
@tag browser_context_opts: [reduced_motion: "reduce"]
```

[VERIFIED: probe] `PlaywrightEx.Browser.new_context` passes the unknown option through: `opts=[] reduce_matches={:ok, false}`, `opts=[reduced_motion: "reduce"] reduce_matches={:ok, true}`. This corrects the stack note that the runner cannot emulate reduced motion (there is no first-class option).

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | The legend's "role" is the description with the trailing share sentence removed, since the share is shown beside it | Pattern 1 | Copy tweak |
| A2 | "Other declared durations and easings" means `motion.duration.*` and `motion.easing.*`, not the artwork tokens `logo-sting` and `stroke-*` | Canon Coverage | One caption line |
| A3 | The UI-SPEC naming `canvas_src/2` is about reusing the shipped Canvas URL, not about requiring a token | Pattern 3 | One-line change to pass the signer back |
| A4 | CSS `border-radius` clips the outer SVG band in target browsers | Code Examples | Use a `clipPath` instead |

## Open Questions

None. Per-plate colour scheme is settled by recorded intent (Canon Coverage); plate declaration and file layout are discretion; phase structure is Claude's call.

## Environment Availability

| Dependency | Required By | Available | Version |
|------------|------------|-----------|---------|
| Elixir / OTP | build, tests | yes | 1.20.4 / 29 |
| Node + Playwright (`hosts/vanilla/assets`) | `bin/verify_e2e` only | yes | Node 26.10.0 |
| Owner preview on 127.0.0.1:4055 | visual review | running from this checkout | do not stop it; use port 4019 for test servers |

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit; `PhoenixTest.Playwright` 0.19.0 for the browser lane |
| Config | `test/test_helper.exs`; `hosts/operator/config/test.exs` (`FABLEBOOK_E2E=1`) |
| Quick run | `cd hosts/operator && MIX_ENV=test mix test test/catalog_ui_test.exs test/operator_host_test.exs` and, at root, `mix test test/contract/asset_drift_test.exs test/contract/asset_css_content_test.exs test/contract/style_attr_test.exs test/planning` |
| Full suite | `mix ci`, `bin/verify_operator_host`, `bin/verify_e2e` |

### Phase Requirements to Test Map (INT-20261228-05, UI-SPEC verification hooks)

| Behavior | Type | Location | Exists |
|----------|------|----------|--------|
| Five sections in order, then notice | unit (route) | `catalog_ui_test.exs` | update |
| Shares 58/24/10/4/4 and 60/24/8/4/4; remainder and equal fallbacks | root unit | new `test/fablebook/...`; load with `Canon.load(%{brand: "hosts/operator/design/brand", product: "hosts/operator/design/product"})` (verified from repo root) | Wave 0 |
| All 34 colours appear across gamut, fields, strip | unit | `catalog_ui_test.exs` | update |
| 6 specimen rows, specimen before label | unit | `catalog_ui_test.exs` | update |
| 4 bars, 7 captioned values, 3 chips, 1 demo | unit | `catalog_ui_test.exs` | new cases |
| Demo CSS equals canon duration and easing | unit | operator or root test | Wave 0 |
| Reduced motion: no animation, rest caption | browser | `operator_browser_test.exs` with `reduced_motion` tag | new |
| 5 plates resolve with title and provenance | unit (route) | `catalog_ui_test.exs` | new |
| Book without plate Scenarios shows the empty copy | unit | modify `catalog.book.look_book` in a component render | new |
| Invalid `look_book` entry is rejected | root unit | catalog test | new |
| 8 contrast rows with `Pass`; `Below minimum` and `Not stated` | unit | mutate `canon.contrast` (a failing pair cannot be built from tokens: the build rejects it) | new |
| No `style=`, no `phx-*`, no Signal hex | contract + unit | existing | yes |
| No overflow at 320px; frames load without console or page errors | browser | existing overflow tests plus frame waits | update |
| Other surfaces unchanged | host tests | existing | after baseline is green |
| Hosted e2e duration compared | manual record | `.planning/CI-PERFORMANCE.md` | per run |

### Sampling Rate

- Per task commit: quick run.
- Per plan: `bin/verify_operator_host`; `bin/verify_e2e` when markup or CSS changed.
- Phase gate: full suite plus a green hosted run on the exact PR head.

### Wave 0 Gaps

- [ ] Green baseline (see Baseline State)
- [ ] Root test file for share derivation and fallbacks
- [ ] Browser helpers for lazy plate frames and the reduced-motion case

### Suggested plan shape (discretion, within 5 plans)

1. Green baseline and register Phase 35 in planning owners.
2. Palette, type, scale and contrast: view models, components, CSS, tests.
3. Look book: Book option, validation, frames, tests.
4. Browser proofs, adversarial visual pass (both Appearances, 320/768/1280), CI timing, ship.

Plans 2 and 3 both edit `foundations.ex`, the CSS and `catalog_ui_test.exs`, so run them serially.

## Security Domain

| ASVS Category | Applies | Control |
|---------------|---------|---------|
| V2 Authentication | no | dev-only workbench |
| V3 Session Management | no change | Canvas token code untouched; plates use no token |
| V4 Access Control | no change | existing route and Canvas CSP |
| V5 Input Validation | yes | validate `look_book` tuples in `catalog.ex`; render only resolved Scenarios |
| V6 Cryptography | no | none added |

| Threat | STRIDE | Mitigation |
|--------|--------|------------|
| Markup injection from canon text or Book titles | Tampering | HEEx escaping; never `raw/1` |
| Atom exhaustion | DoS | no atoms from strings (`banned_calls_test.exs`) |
| Crafted frame URL | Tampering | ids come from the catalog and are `URI.encode_www_form`-encoded by `canvas_path/2` |
| CSP regression | Tampering | no inline style or script; host CSP already allows `frame-src 'self'` |

## Sources

All HIGH: repository files cited inline (read this session); local test runs; headless probes of the five Canvas URLs, of SVG text scaling and of reduced-motion context options. No web sources were needed; no external library behaviour changes.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - no new dependencies
- Architecture: HIGH - integration points read; Pattern 3 is a recommendation with verified mechanics
- Pitfalls: HIGH - measured or reproduced, except A4

**Research date:** 2026-12-29
**Valid until:** 7 days, or until the branch moves (baseline results are tied to HEAD `166f7fc`)

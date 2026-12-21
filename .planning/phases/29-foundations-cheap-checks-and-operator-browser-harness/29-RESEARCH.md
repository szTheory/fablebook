# Phase 29: Foundations, cheap checks and operator browser harness — Research

**Researched:** 2026-12-21
**Domain:** Phoenix LiveView catalog view + host-owned canon data + CSS/markup conformance + Playwright e2e
**Confidence:** HIGH on routing, canon data shapes, existing checks and CI constraints (all read this session); MEDIUM on the operator browser server path (one ADR decision needed); HIGH on the two concrete data/UI conflicts found.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### Foundations surface
- Foundations is a new book-level catalog view at `?view=foundations`, beside `?view=overview` and `?view=journeys`. — **Reversibility:** costly — the query shape is a public URL contract pinned by the canonical-URI guard and the catalog UI tests; changing it later touches the router clause, the sidebar link, the canonical query check and every pinned route.
- A Book whose catalog carries no canon hides the Foundations link, and a direct `?view=foundations` URL on such a Book falls back to the overview. No empty Foundations page exists. (Delegated: Claude's discretion.)
- Foundations renders the merged canon (`brand` layered under `product`) from `catalog.canon`, not a second read of the design directory.
- Sections in order: tokens (swatches and type scale), glossary table, personas, jobs, contrast pairs, provenance and source commit, known source differences.
- Token swatches are generated elements with generated classes or SVG, never inline `style`; type specimens use the declared type values; the glossary is a table; persona and job cards link to the Scenarios that cite them.
- Canon prose is rendered as escaped paragraphs split on blank lines. No Markdown renderer is introduced into the catalog view.

#### Role-backed CSS and conformance
- `hosts/operator/priv/static/assets/app.css` stays hand-authored; its `--lx-*` declaration blocks remain the single declaration layer. Phase 29 does not generate the CSS.
- A conformance test in the operator host suite parses the `app.css` declaration blocks and fails when a declared color, type or spacing literal is not present in the canon token values.
- A conformance test over the rendered operator board fails when a rendered color, type or spacing value resolves outside the canon.
- A source lint scans `hosts/operator/storybook/*.ex` screen modules and fails on raw `#hex`, `rgb(`, `hsl(`, `px` and `rem` literals; CSS files are out of its scope because they are the declaration layer.
- The known source differences list lives in a host-owned canon `rule` entry and is rendered by Foundations; the UI-SPEC table is its source.

#### Cheap canon checks
- Pure canon checks run in the root `mix ci` lane; checks over rendered text and accessible names run in the operator host suite.
- Retired wording is derived from data: glossary entries' rejected terms plus the rejected side of the voice entry's `thisNotThat` pairs.
- The glossary and retired-wording checks inspect rendered text nodes and the accessible names `aria-label`, `title`, `placeholder`, `alt` and `value`.
- The declared contrast pairs are checked against the canon's declared values in the root lane; the rendered board's contrast is covered by the existing board contrast test.
- `bin/verify_canon --check-canon` keeps its fixed-mode contract and gains the entry, token-file, provenance-commit and name-not-cleared checks required by the requirement; the lint and `bin/pre_push` wiring already exists from Phase 28.

#### Operator browser harness
- `hosts/operator/mix.exs` gains `phoenix_test_playwright` as a test-only dependency; its `assets_dir` points at `hosts/vanilla/assets`, and the Playwright install stays in that directory. The operator host gains no Node toolchain of its own.
- `bin/verify_e2e` runs the vanilla leg and then the operator leg in the existing `e2e` job; no new job, workflow or CI script is added and `ci.yml` stays under its 250-line cap.
- The operator leg proves the catalog and the operator board with computed geometry (row 32 px, top bar 44 px, rail 156 px, text 13 px), `document.fonts.ready`, and zero console or page errors.
- Phase 29 records no visual baseline and auto-accepts nothing; a screenshot is not an assertion here.
- Measured `e2e` duration is recorded after the first hosted exact-head run and compared with the previous run per the CI performance rule.

### Claude's Discretion
- Canon-less Books: hide the Foundations link, and fall back to the overview for a direct `?view=foundations` URL.

### Deferred Ideas (OUT OF SCOPE)
- Driver screens: Phase 30. Journey as a first-class entry, browser proof of the Journey and the owner review: Phase 31.
- Generated role CSS, a full Markdown renderer in the catalog, CANON-05/06 full lints, Themes, Directions, `mix fablebook.tokens`, Placement and static render stay directional.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| LOGCANON-03 | Foundations renders the canon in the UI catalog: token swatches (SVG or generated classes, never inline styles), type scale, glossary table, persona and job cards linking to the Scenarios that cite them, the eight declared contrast pairs, the source commit and a "known source differences" list; prose is a safe subset or escaped paragraphs. | §3.1 routing seams, §3.2 canon data shapes, §3.3 missing data, §3.4 rendering patterns, §6 pitfalls |
| LOGCANON-04 | The rendered Logistify UI uses role-backed CSS custom properties copied from the canon; a conformance check fails when a used color, type or spacing value is not declared in the canon, and a source lint rejects raw hex/rgb/hsl/px/rem in the Logistify screen modules. | §3.5 declaration-block conformance, §3.6 rendered-board conformance, §3.7 source lint, §4 existing test helpers |
| LOGCANON-05 | Cheap canon checks run in the existing lanes: glossary and retired-wording checks over rendered text and accessible names, the source's declared contrast pairs, and a `thisNotThat` copy check; `bin/verify_canon` runs in `lint` and `bin/pre_push`. | §3.8 data-derived retired wording, §3.9 `bin/verify_canon` delta, §5 `thisNotThat` parsing, §6 retired-word collision |
| (EVID-01 precursor) | The operator-host `e2e` leg runs from `bin/verify_e2e` with the host-only, test-only Playwright dependency and the vanilla assets directory, proving the catalog and the operator board with computed geometry, `document.fonts.ready` and zero console or page errors on hosted exact-head CI. | §3.10 harness, §3.11 ADR 0027 server path, §6 CI constraints |

</phase_requirements>

## Summary

Phase 29 is largely assembly of known seams. The canon loader already exposes the merged entries, tokens, scheme, contrast report and provenance; the frontmatter parser already accepts the `avoid:` lists, `title:` fields and `differences:` list-of-maps the UI-SPEC needs; `BookLive` already has a canonical-query guard for two book-level views; the operator host already renders the board from `var(--lx-*)` declarations that are, today, all canon values; and the `e2e` job already exists with a Playwright container and a single `bin/verify_e2e` step. The phase adds a third view, a pure presentational component, two conformance checks, one data-derived copy check, a small `bin/verify_canon` extension, and a second host leg in the existing e2e script.

Three findings shape the plan:

1. **The operator host has no HTTP adapter in test.** `hosts/operator/config/config.exs` sets `server: false` for the endpoint and ADR 0027 explicitly says "Keep Bandit and serving disabled in test and production, even if the server flag is present." A browser leg therefore needs either (a) a separate operator dev server process started by `bin/verify_e2e` and targeted by the test process through `phoenix_test`, which is fully ADR-0027-compliant, or (b) an ADR 0027 amendment allowing Bandit as `only: [:dev, :test]` with `server: FABLEBOOK_E2E == "1"` in test. Recommendation: (a) first; (b) only if the separate process proves brittle.

2. **The `avoid` data collides with legitimate board copy.** The `shipment` term's avoided words are `order, package, load`, and the board's error state renders `"Could not load shipments."` and the loading state renders `"Loading"`. A data-derived retired-wording check over rendered text will fail on the verb "load". The plan must choose a precise matching rule (phrase/word-boundary plus a documented exception, or restrict must-never-appear retired wording to the voice entry's `Not this:` phrases) and record the decision.

3. **The provenance entry count moves 29 → 30.** `bin/verify_canon` requires every loaded canon file to be listed in `provenance.json` `entries`; adding `design/product/rules/known-source-differences.md` adds one entry. The UI-SPEC's "29 canon entries" is stale by one, whichever count it meant (merged entries become 29, provenance listings become 30). The test must pin the actual rendered value.

Two smaller conflicts are also concrete: the UI-SPEC's status-badge `2px 8px` padding violates the existing chrome spacing gate (`operator_host_test.exs` rejects `2|6|10px` in padding/gap/margin), and the new Foundations rules must keep the chrome's five font sizes and two weights.

**Primary recommendation:** Plan four PR-sized units — (1) canon data additions + Foundations view + chrome CSS + routing, (2) declaration-block + rendered-board conformance + source lint, (3) data-derived copy checks + `bin/verify_canon` delta, (4) operator browser harness via a separate dev server in `bin/verify_e2e`. Keep `test/contract/**` edits out of the implementation PRs (ADR 0021).

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Foundations rendering | Library HEEx (`Fablebook.CatalogComponents.Foundations`) | `BookLive` routing/render | Read-only server-rendered page; no client JS, no bindings |
| Canon data additions | Host-owned canon (`hosts/operator/design/`) | Library parser (unchanged) | Data lives with the Book; `Entry` keeps `data` as-is |
| Canon-less fallback | `BookLive` (`handle_params` / `push_patch`) | Canonical-query guard | URL normalization is a routing concern |
| Declaration-block conformance | Operator host test (CSS text) | — | Deterministic; no browser |
| Rendered-board conformance | Operator host test (render + CSS resolution) | — | Deterministic; proves "used" values |
| Source lint | Root `mix ci` test | — | Scans host source text; CSS excluded |
| Glossary / retired / `thisNotThat` checks | Operator host test (rendered markup) | Vendored tokenizer / `lazy_html` | Needs rendered text + accessible names |
| Declared contrast pairs | Root lane and `bin/verify_canon` | `Fablebook.Canon.Contrast` | Pure canon |
| Browser harness | Operator host `e2e` leg | `bin/verify_e2e` | Real geometry, fonts, console/page errors |
| CI shape | Existing `e2e` job only | `ci.yml` unchanged | 250-line cap and exact `.github` inventory |

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Elixir | 1.20.4 (local) / `~> 1.18` floor | Language | Repo toolchain and floor are already pinned |
| Phoenix | 1.8.18 core lock / 1.8.17 floor lock (operator host) | Router/endpoint | Already resolved in `hosts/operator/mix.lock` |
| Phoenix LiveView | 1.2.18 core / 1.2.9 floor | `BookLive`, HEEx | Already resolved |
| `phoenix_test_playwright` | 0.19.0 (exact, test-only) | Operator browser leg | Same exact pin as `hosts/vanilla`; MIT, 478k downloads, github.com/ftes/phoenix_test_playwright |
| `lazy_html` | 0.1.16 (test-only, operator host) | Parse rendered markup for text/attr checks | Already a test-only dep of `hosts/operator` |
| Playwright | 1.64.1 | Browser binary | Installed by `bin/verify_e2e` into `hosts/vanilla/assets` |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `playwright_ex` | 0.16.0 (transitive, Apache-2.0) | Protocol client | Pulled by `phoenix_test_playwright`; use `unwrap/2` for frame/evaluate |
| `phoenix_test` | 0.14.0 (transitive, MIT) | Test DSL | Pulled by `phoenix_test_playwright` |
| `websockex` | 0.5.2 (transitive, MIT) | WebSocket client | Locked transitively (already in vanilla lock) |

**Version verification:** the exact `phoenix_test_playwright 0.19.0` and `playwright_ex 0.16.0` entries already exist in `hosts/vanilla/mix.lock` and are exercised by the working vanilla browser suite; the operator host must resolve the same versions. Hex metadata fetched 2026-12-21 confirms `phoenix_test_playwright` 0.19.0 is the latest stable, MIT, 478,058 downloads, source `https://github.com/ftes/phoenix_test_playwright` [VERIFIED: hex.pm API].

**Installation:** no new runtime dependency. One test-only dep line in `hosts/operator/mix.exs`:

```elixir
{:phoenix_test_playwright, "== 0.19.0", only: :test, runtime: false}
```

## Package Legitimacy Audit

The `gsd-tools query package-legitimacy check` seam supports only `npm|pypi|crates`; it has no `hex` ecosystem, so it could not be run for this phase [VERIFIED: seam usage error]. The package below is not a new discovery: it is already locked and exercised by `hosts/vanilla` and allowlisted by the root dependency budget.

| Package | Registry | Age / Evidence | Downloads | Source Repo | Verdict | Disposition |
|---------|----------|----------------|-----------|-------------|---------|-------------|
| `phoenix_test_playwright` 0.19.0 | Hex | Already in `hosts/vanilla/mix.lock`; MIT | 478k all-time | github.com/ftes/phoenix_test_playwright | OK | Approved (test-only, operator host) |
| `playwright_ex` 0.16.0 | Hex | Transitive in vanilla lock; Apache-2.0 | 383k | github.com/ftes/playwright_ex | OK | Approved (transitive) |
| `phoenix_test` 0.14.0 | Hex | Transitive in vanilla lock; MIT | 920k | github.com/germsvel/phoenix_test | OK | Approved (transitive) |
| `websockex` 0.5.2 | Hex | Transitive in vanilla lock; MIT | 5.7M | github.com/dominicletz/websockex | OK | Approved (transitive) |

**Packages removed due to SLOP verdict:** none.
**Packages flagged SUS:** none.

## Architecture Patterns

### System Architecture Diagram

```
Request  GET /admin/dev/fablebook/book/operator?view=foundations
   │
   ▼
BookLive.handle_params  ──► assign_current_route(:book)
   │                          └─ assign_book(params) → assign_book_selection(view, …)
   │                               ├─ canonical_book_view_uri?(uri, info, "foundations")? ── no ─► unavailable
   │                               ├─ catalog.canon == nil? ── yes ─► assign overview + push_patch(replace)
   │                               └─ assign_book_view(view: "foundations")
   ▼
BookLive.render
   ├─ sidebar: <nav class="book-view-navigation"> Foundations link (only when canon)
   ├─ header: breadcrumb + h1 Foundations + description
   └─ CatalogComponents.Foundations.foundations(catalog:, canon:, info:, scenario_path:)
        ├─ Tokens      ← canon.tokens (color minus contrast-pairs, typography, fontFamily)
        ├─ Glossary    ← canon.entries kind "term" (body + data["avoid"])
        ├─ Personas    ← kind "persona" + scenarios citing {persona, id}
        ├─ Jobs        ← kind "job" + scenarios citing {job, id}
        ├─ Contrast    ← canon.contrast + color.contrast-pairs.<pair>.<scheme>.{text,ground}
        ├─ Provenance  ← canon.provenance
        └─ Differences ← kind "rule", id "known-source-differences", data["differences"]
```

The page is pure server-rendered HEEx. No `phx-*`, no hook, no network, no file read. SVG presentation attributes carry the canon color/type values; no `style=` anywhere.

### 3.1 BookLive routing seams (verified)

- The two existing book-level views are matched by one clause:

```elixir
defp assign_book_selection(%{"view" => view}, uri, socket, catalog, info)
     when view in ["overview", "journeys"] do
  if canonical_book_view_uri?(uri, info, view),
    do: assign_book_view(socket, catalog, info, view),
    else: unavailable_socket(socket)
end
```
[VERIFIED: lib/fablebook/book_live.ex:1205-1210] — Foundations adds `"foundations"` to the `when` list.

- `assign_book_view/4` sets `book_view`, clears selection, and computes `page_title` [VERIFIED: lib/fablebook/book_live.ex:1232-1248]. It must add `page_title: "#{info.title} — Foundations"` for the new view.
- The canonical guard is path + exact query after stripping state params [VERIFIED: lib/fablebook/book_live.ex:1527-1530; lib/fablebook/url_state.ex:205-218]. `?view=foundations` therefore needs no URLState change.
- Route helpers are private string builders [VERIFIED: lib/fablebook/book_live.ex:1469-1471]: `book_overview_path/1`, `journeys_path/1`; add `foundations_path/1` beside them.
- **Canon-less fallback seam:** `assign_book_selection` returns a socket, and `resolve_params/3` returns `{:noreply, socket}` [VERIFIED: lib/fablebook/book_live.ex:70-81]. To normalize the URL, set a pending-patch assign in the canon-less branch and have `resolve_params/3` return `{:noreply, push_patch(socket, to: book_overview_path(info), replace: true)}`. Do not call `push_patch` from `assign_book_view/4` and discard its socket.
- **Render seam risk:** the current `<section :if={@book_view} class="book-view">` always renders `<div class="book-overview-collections">`, whose section carries `aria-labelledby="book-overview-journeys-heading"`; on `?view=journeys` that id comes from the `h1`, on `?view=overview` from the `h2` [VERIFIED: lib/fablebook/book_live.ex:579-627]. A Foundations view would render that collection with a dangling `aria-labelledby` and the Journeys list. Guard the collections with `:if={@book_view in ["overview", "journeys"]}` and render Foundations in its own branch.

### 3.2 Canon data shapes (verified)

`Fablebook.Canon.load/1` returns `%Fablebook.Canon{entries, tokens, scheme, contrast, provenance, digests}` [VERIFIED: lib/fablebook/canon.ex:16-26]. The catalog carries it as `canon: Canon.t() | nil` [VERIFIED: lib/fablebook/catalog.ex:88-95].

- **Entries** are `%Fablebook.Canon.Entry{id, kind, status, owner, reviewed, layer, file, data, body}`. Kinds and statuses are closed lists:
  - `@kinds ~w(term persona job twin rule section journey voice tone)` [VERIFIED: lib/fablebook/canon/entry.ex:6]
  - `@statuses ~w(confirmed assumed proposal)` [VERIFIED: lib/fablebook/canon/entry.ex:7]
  - `from_frontmatter/2` validates only `kind`, `id` (must equal filename basename), `status`, `owner`, `reviewed`; it stores the rest of the frontmatter verbatim in `data` [VERIFIED: lib/fablebook/canon/entry.ex:31-53]. **No `Entry` change is needed for `avoid:`, `title:` or `differences:`.**
- **Tokens** are `%{path => %{path, type, value, description, extensions, deprecated, raw, alias, resolved}}`; `tokens` returned by `load/1` is the resolved map. Types are closed: `@types ~w(color dimension duration cubicBezier fontFamily typography number boolean string)` [VERIFIED: lib/fablebook/canon/tokens.ex:12].
  - Color values normalize to `%{color_space, components, alpha, hex, css}` with uppercase `hex` [VERIFIED: lib/fablebook/canon/tokens.ex:527-566].
  - Typography values keep `%{"fontFamily" => list|string, "fontSize" => %{"value","unit"}, "fontWeight" => number, "lineHeight" => number|%{...}, "letterSpacing" => %{...}}` [VERIFIED: lib/fablebook/canon/tokens.ex:482-506].
  - Dimension/duration values are `%{"value" => number, "unit" => "px"|"rem"|"ms"|"s"}` [VERIFIED: lib/fablebook/canon/tokens.ex:469-480].
  - Cubic Bezier is a list of four numbers [VERIFIED: lib/fablebook/canon/tokens.ex:441-447].
- **Scheme** is `%{format, default, schemes: %{"light"|"dark" => %{group => %{role => %{path, value}}}}}`; groups are exactly `color font motion radius space type` [VERIFIED: lib/fablebook/canon/scheme.ex:7, 261-317].
- **Contrast** is `%{pair => %{scheme => %{ratio, stated, minimum, ok?}}}` for exactly eight pairs; minimums are declared in code [VERIFIED: lib/fablebook/canon/contrast.ex:6-15]:
  ```elixir
  @minimums %{
    "body" => 4.5, "descriptor" => 4.5, "caption" => 4.5, "application-copy" => 4.5,
    "hero" => 3.0, "link" => 4.5, "focus" => 3.0, "artwork" => 3.0
  }
  ```
  Text/ground hexes come from `tokens["color.contrast-pairs.<pair>.<scheme>.text|ground"].value.hex` (or `.resolved.hex`).
- **Provenance** is the decoded `provenance.json`: `%{"format","source" => %{"repository","tag","commit"},"files" => [...],"entries" => [...],"notices" => [...]}`; the loader enforces a 40-char lowercase commit and a "not cleared" notice [VERIFIED: lib/fablebook/canon/provenance.ex:6-8, 124-242].

**Verified data counts for the operator Book (this session):** merged tokens 104 (103 brand + 1 product typography override); color tokens 66, of which 32 are `color.contrast-pairs.*`, leaving **34 swatches**; **6 typography** tokens; 2 `fontFamily`; light scheme role counts space 4 + radius 1 + motion 2 = **7 role values**; contrast pairs exactly 8. Every `.lx-board` / `.lx-board[data-scheme="dark"]` declaration literal is a canon color or dimension value (script check this session). Provenance today lists **29 entries** and 5 files.

### 3.3 What Foundations needs that is missing (data additions)

| Missing | Source | Shape the parser already accepts |
|---------|--------|----------------------------------|
| `avoid:` on 12 term entries | UI-SPEC §Canon Content Rendering; source `Avoid:` lines | Inline list `avoid: [order, package, load]` or block list; scalars support spaces and `3PL` |
| `title:` on `job-dispatcher` / `job-driver` | UI-SPEC copy table | Plain scalar `title: "Run the dispatch day"` |
| `known-source-differences` rule | UI-SPEC consolidated table (24 rows) | `kind: rule`, `id: known-source-differences`, `differences:` list of maps `number/source/contract/why`; quote values containing `: ` |
| Remove backticks in `shipment.md` body | UI-SPEC §Canon Content Rendering | Body text edit only |
| `thisNotThat` structured field (optional) | UI-SPEC says the `Say:`/`Not this:` body remains the source | No parser change if body parsing is used |

**Parser proof:** the strict frontmatter subset is line-oriented, one-level maps and lists, 2-space indent, max depth 3, max 128 keys, max 1000 list items, quoted dates required [VERIFIED: lib/fablebook/canon/frontmatter.ex:6-11, 208-313]. A list of multi-key maps at depth 2 is supported by `list_value/6 → map_item/6 → item_rest/4 → map_block/7` [VERIFIED: lib/fablebook/canon/frontmatter.ex:251-303]. Quote every difference value to avoid the `": "` plain-scalar rejection [VERIFIED: lib/fablebook/canon/frontmatter.ex:384].

**Provenance consequence:** add `"design/product/rules/known-source-differences.md"` to `provenance.json` `entries` (29 → 30) or `bin/verify_canon`'s `provenance_entry_check` fails [VERIFIED: bin/verify_canon:272-288]. `test/contract/canon_source_test.exs` allows `.md` under the design tree [VERIFIED: test/contract/canon_source_test.exs:37-38, 94-99].

### 3.4 Rendering without inline styles (verified constraints)

- `test/contract/style_attr_test.exs` rejects `\bstyle\s*=`, `\bstyle:`, `["']style["']`, `:style\b`, and `<style\b` across `lib/**/*.{ex,heex}` [VERIFIED: test/contract/style_attr_test.exs:4-10, 20-26]. SVG presentation attributes (`fill`, `stroke`, `font-family`, `font-size`, `font-weight`, `letter-spacing`, `stroke-width`) do **not** match. Avoid `font-style=` (it would match `\bstyle\s*=`).
- `test/contract/canon_source_test.exs` additionally forbids `--fb-` and Signal hexes in the board surfaces, not in `lib/` [VERIFIED: test/contract/canon_source_test.exs:40-49, 141-147].
- Chrome CSS is authored in `assets/css/fablebook.css` and copied byte-for-byte to `priv/static/fablebook.css` by `bin/build_chrome_assets`; `test/contract/asset_drift_test.exs` enforces byte equality [VERIFIED: bin/build_chrome_assets, test/contract/asset_drift_test.exs:8-18].
- The shipped chrome is scanned by `operator_host_test.exs` for `font-size` ∈ `["13px","14px","16px","20px","24px"]` and `font-weight` ∈ `["400","600"]` [VERIFIED: hosts/operator/test/operator_host_test.exs:294-305]. Foundations CSS must stay inside that set; canon specimen sizes (56/28/12/700) must live in SVG attributes, not CSS.
- The same test rejects `2|6|10px` and non-4-multiples in `gap|margin|padding` declarations [VERIFIED: hosts/operator/test/operator_host_test.exs:325-342]. The UI-SPEC's status-badge `2px 8px` padding conflicts; use the spacing table's `xs = 4px` for badge vertical padding and record the UI-SPEC geometry-table deviation.

**Recommended markup shape:** `<svg width="48" height="48" aria-hidden="true"><rect width="48" height="48" rx="4" fill={hex} stroke="#D9D6CE" stroke-width="1"/></svg>`, type specimen `<svg class="foundations-type-specimen" aria-hidden="true"><text font-family={family} font-size={size} font-weight={weight} letter-spacing={tracking}>…</text></svg>`. The adjacent text always carries the path/hex/ratio so nothing is conveyed by color alone.

### 3.5 Declaration-block conformance (operator host test)

- Parse exactly the two `--lx-*` blocks: `.lx-board { … }` and `.lx-board[data-scheme="dark"] { … }` [VERIFIED: hosts/operator/priv/static/assets/app.css:268-325].
- Skip `var(...)` aliases; for each remaining literal, require a canon color hex (case-insensitive) or a canon dimension/radius value (numeric + unit). This session's script confirmed every literal already matches (e.g. `#c9d1da`, `#f4f6f8`, `4px`, `16px`).
- Reuse the existing helper style (`declaration_blocks/1`, `block_declaration/2`, `block_color/2`) from `dispatch_board_test.exs` [VERIFIED: hosts/operator/test/dispatch_board_test.exs:827-864].

### 3.6 Rendered-board conformance (operator host test)

The requirement says a **used** value must be declared. Recommended deterministic check, no browser:

1. For each of the 12 `Operator console` scenarios, render via `Render.render(scenario, %{}, :canvas)` (the existing pattern) [VERIFIED: hosts/operator/test/dispatch_board_test.exs:725-751].
2. Extract every `class="…"` token from the markup.
3. For each class, collect declarations from `app.css` for the color/type/spacing properties, resolving `var(--lx-*)` through the declaration blocks.
4. Assert each resolved color is a canon color hex, each `font-size`/`font-weight`/`line-height` is a canon type value, and each spacing value is a canon dimension — with a **single documented exception list** for component geometry: 44px top bar, 156px rail, 32px row, 28px header row, 14px checkbox, 1px borders, 2px focus ring, 3px checkbox radius, 1.5px checkbox border, 22px wordmark, 18px line-heights, 34px heading line-height, table track widths, 900px/560px container thresholds, 88% font-stretch, 10px skeleton bar, 36px note row, 6px/10px control padding, 2px skeleton radius.
5. Assert the Signal hexes appear zero times in the board CSS and markup (already enforced by `dispatch_board_test.exs:347-356` and `canon_source_test.exs`).

A static "all literals in board rules ⊆ canon ∪ exceptions" check is simpler but weaker; the rendered-class check is what LOGCANON-04 asks for and is still cheap.

### 3.7 Source lint (root `mix ci` lane)

- Scan `hosts/operator/storybook/*.ex` for `#[0-9a-fA-F]{3,6}\b`, `\brgba?\(`, `\bhsla?\(`, `\b\d+(?:\.\d+)?px\b`, `\b\d+(?:\.\d+)?rem\b`.
- This session's scan found **zero** hits in all five storybook files, so the lint starts green. Prose must spell units with a space (`56 px`) as the UI-SPEC requires; the regex does not match a spaced unit.
- Place it as a new root test (e.g. `test/fablebook/` or a new `test/contract/` file; adding a contract test is allowed under ADR 0021, editing one is not).

### 3.8 Data-derived retired wording and `thisNotThat` (operator host test)

- Derive the rejected set from (a) each term entry's `data["avoid"]` and (b) the voice body's `Not this: "…"` lines (8 pairs in `voice.md`) [VERIFIED: hosts/operator/design/brand/voice/voice.md].
- Inspect rendered **operator screen Scenarios** only (`story.section == "Operator console"`), never Foundations/chrome, per the UI-SPEC scope rule.
- Extract text nodes and the accessible names `aria-label`, `title`, `placeholder`, `alt`, `value`. `lazy_html` is already test-only in the operator host; `Fablebook.HTML.Tokenizer` also exists if a raw-token pass is preferred [VERIFIED: lib/fablebook/html/tokenizer.ex:22-26].
- **Collision:** `avoid` for `shipment` includes `load`, and the board renders `"Could not load shipments."` / `"Loading"`. A whole-word, case-insensitive match fails. See §6 Pitfall 1 for the recommended resolution.

### 3.9 `bin/verify_canon` delta

`--check-canon` already checks: entry kinds, required fields, the brand token-file hash, the scheme (6 groups, light+dark, default), all 8 contrast pairs, the name-not-cleared notice in provenance and the Book, section references, provenance-entry containment, the pinned source identity, every provenance file hash, and the required source files [VERIFIED: bin/verify_canon:79-350]. The fixed modes and roots are pinned by `test/contract/canon_verify_wiring_test.exs` [VERIFIED: test/contract/canon_verify_wiring_test.exs:22-31].

Gaps to close for LOGCANON-05:
- Validate **every** token file (enumerate `design/{brand,product}/tokens/*.tokens.json` and assert each loads; today only `logistify.tokens.json` is hash-pinned).
- Assert every entry has a non-empty body (and, if the migration lands, every term has an `avoid` list and every job has a `title`).
- Keep `--check-canon`, `--check-source`, `--self-test` and the roots unchanged. Do **not** edit `canon_verify_wiring_test.exs` in the same PR (ADR 0021); add new assertions in a non-contract test or a separate test-only PR.

`bin/pre_push` already runs `bin/verify_canon --check-canon` [VERIFIED: bin/pre_push:12], and the `lint` job already runs it once [VERIFIED: .github/workflows/ci.yml:29].

### 3.10 Operator browser harness

Existing vanilla pattern (copy it):
- `hosts/vanilla/config/test.exs` sets `server: e2e?`, `http: [ip: {127,0,0,1}, port: 4002]`, and `config :phoenix_test, otp_app: :vanilla, playwright: [assets_dir: "./assets", js_logger: VanillaWeb.E2e.JsLogger, …]` when `FABLEBOOK_E2E == "1"` [VERIFIED: hosts/vanilla/config/test.exs:6-25].
- `hosts/vanilla/test/test_helper.exs` excludes `:browser`, starts an `Agent` named `VanillaWeb.E2e.Errors`, starts `PhoenixTest.Playwright.Supervisor`, and sets `:phoenix_test, :base_url` [VERIFIED: hosts/vanilla/test/test_helper.exs].
- `VanillaWeb.E2e.JsLogger` records `log(:error, …)` into the Agent; `PlaywrightEx` routes both `pageerror` and `console` errors through `log(:error, …)` [VERIFIED: hosts/vanilla/test/support/e2e_js_logger.ex; hosts/vanilla/deps/playwright_ex/lib/playwright_ex/processes/connection.ex:718-724].
- Browser tests use `use PhoenixTest.Playwright.Case, async: false`, `@moduletag browser: :chromium`, `visit`, `assert_has`, and a `js/3` helper that calls `PlaywrightEx.Frame.evaluate` [VERIFIED: hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs:1-227].
- `bin/verify_e2e` installs `playwright@1.64.1` into `hosts/vanilla/assets`, runs `mix deps.get --check-locked`, compile, assets, and `mix test --only browser` [VERIFIED: bin/verify_e2e:14-39].

Operator deltas:
- `hosts/operator/mix.exs`: add `{:phoenix_test_playwright, "== 0.19.0", only: :test, runtime: false}` to `shared` [VERIFIED: hosts/operator/mix.exs:49-61]. Regenerate **both** `hosts/operator/mix.lock` and `hosts/operator/mix.floor.lock`; CI runs `mix deps.get --check-locked` against both [VERIFIED: bin/verify_ci_hosts:36-49].
- `hosts/operator/config/test.exs`: when `FABLEBOOK_E2E == "1"`, set `config :phoenix_test, otp_app: :operator_host, playwright: [assets_dir: "../vanilla/assets", timeout: 10_000, browser_launch_timeout: 60_000, browser_pools: [[id: :default_pool, size: 1]], js_logger: OperatorHost.E2e.JsLogger]`. `assets_dir` is joined then `Path.expand`ed relative to the project cwd [VERIFIED: hosts/vanilla/deps/phoenix_test_playwright/lib/phoenix_test/playwright/config.ex:232-235, 287-306], so `"../vanilla/assets"` resolves from `hosts/operator`.
- `hosts/operator/test/test_helper.exs`: mirror vanilla (exclude `:browser`; when `FABLEBOOK_E2E == "1"`, start the Agent, the Playwright supervisor, and set `base_url` to the operator e2e URL).
- Add a `test/support` path to `elixirc_paths(:test)` (or define the JsLogger in `test_helper.exs`) because the operator host currently compiles only `lib` and `storybook` in test [VERIFIED: hosts/operator/mix.exs:40].
- Add one browser test file tagged `browser: :chromium`; keep it out of `bin/verify_operator_host`'s explicit file list.

**What the browser leg asserts** (from the UI-SPEC): `.catalog-sidebar` sticky/white/1px `#D9D6CE`; `.catalog-main` 32px padding/white; shipped stylesheet present; Foundations `h1`, section order, 34 swatches, 6 type specimens, 7 role rows, 12 glossary rows, 2 persona cards, 2 job cards, 8 contrast rows, provenance commit, 24 difference rows, proposal note; `persona-dispatcher`/`job-dispatcher` `proposal` badges; `shipment` Avoid `order, package, load`; no page overflow at 1280×720 and 320×800; `document.fonts.ready` and `document.fonts.check` for Archivo / Red Hat Mono; board geometry inside the iframe (44/156/32/13); no `pageerror`/console `error` from before the first navigation.

### 3.11 The ADR 0027 server problem (decision required)

`hosts/operator/config/config.exs` sets `server: false` for the endpoint [VERIFIED: hosts/operator/config/config.exs:13], and ADR 0027 says "Keep Bandit and serving disabled in test and production, even if the server flag is present." `hosts/operator/mix.exs` declares Bandit only for `:dev` in the core lane [VERIFIED: hosts/operator/mix.exs:58-60].

Two viable paths:

| Path | How | ADR impact | Risk |
|------|-----|------------|------|
| A. Separate dev server (recommended) | `bin/verify_e2e` starts `MIX_ENV=dev FABLEBOOK_OPERATOR_SERVER=1 FABLEBOOK_OPERATOR_PORT=<port> mix phx.server` as a background process, waits for readiness, runs `MIX_ENV=test FABLEBOOK_E2E=1 mix test --only browser`, then kills the exact PID | None; ADR 0027 already allows a development listener | Process lifecycle + readiness wait in the script; `mix phx.server` needs Bandit (dev dep, present) |
| B. Test listener | Add `{:bandit, "1.15.0", only: [:dev, :test]}`, set `server: FABLEBOOK_E2E == "1"` in test, run one `mix test` | Requires an ADR 0027 amendment | Contradicts the ADR's explicit "disabled in test" line until amended |

Path A keeps `catalog_reload_test.exs`'s `refute OperatorHost.Endpoint.config(:server)` and `verify_operator_host_prod`'s test/prod probes untouched. `phoenix_test_playwright` only needs `:phoenix_test, :base_url`; `Case.new_session/2` reads it and creates a browser context with that base URL [VERIFIED: hosts/vanilla/deps/phoenix_test_playwright/lib/phoenix_test/playwright/case.ex:104-124].

**CI constraints:** `ci.yml` is 240 lines and the cap is 250 [VERIFIED: .github/workflows/ci.yml (240 lines); test/contract/ci_shape_test.exs:513]. The `e2e` job has `timeout-minutes: 20` and runs the pinned Playwright container plus `bin/verify_e2e` [VERIFIED: .github/workflows/ci.yml:179-198]. Node/npm may appear only in the `e2e` and `nightly` job segments [VERIFIED: test/contract/ci_shape_test.exs:12, 570-575]. The `.github` file inventory is exact [VERIFIED: test/contract/ci_shape_test.exs:5-11, 331-340], so no new workflow/action files. Adding a second leg to `bin/verify_e2e` changes no YAML.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Canonical query check | A new URL matcher | `URLState.without_state?/2` via `canonical_book_view_uri?/3` | State-param stripping and canonical ordering already solved |
| DTCG color/dimension formatting | Ad-hoc parsing of token JSON | `Tokens` normalized `value` maps (`.hex`, `%{"value","unit"}`) | Aliases, objects and hex agreement already resolved |
| Contrast math | A second luminance implementation | `Fablebook.Canon.Contrast.ratio/2` and `canon.contrast` | Tolerance/minimum rules already enforced |
| HTML parsing in tests | Regex over markup | `LazyHTML` (operator host test-only) or `Fablebook.HTML.Tokenizer` | Escaping, raw-text elements, attributes |
| CSS parsing | A CSS parser dependency | The existing regex declaration helpers in `dispatch_board_test.exs` | The CSS is small and hand-authored; the helpers are proven |
| Browser console/page-error capture | A custom Playwright protocol client | `PlaywrightEx.JsLogger` via `phoenix_test_playwright` config | `pageerror` and `console` already route through `log(:error, …)` |
| Playwright install per host | A second `node_modules` | `assets_dir: "../vanilla/assets"` | The owner locked one install directory |

## Common Pitfalls

### Pitfall 1: The `avoid` list is not a must-never-appear phrase list

**What goes wrong:** `shipment`'s avoided words are `order, package, load`, but the board's error copy is `"Could not load shipments."` and the loading state says `"Loading"`. A data-derived retired-wording check over rendered text fails immediately on the legitimate verb "load". Other avoided words (`run`, `journey`, `node`, `client`, `account`, `completed`) are also ordinary English that future driver copy could use.
**Why it happens:** the source's `Avoid:` lines mean "don't use this synonym for the concept", not "this string must never appear anywhere".
**How to avoid:** use case-insensitive word/phrase matching, and resolve the collision explicitly. Recommended: treat the voice entry's `Not this:` full phrases as the must-never-appear retired wording; treat glossary `avoid` terms as preferred-term violations with a documented exception list (starting with `load` as the verb in `"Could not load shipments."`), pinned in the test. Record the decision; do not silently drop terms.
**Warning signs:** the check fails on `board_error`/`board_loading` before any new copy is written.

### Pitfall 2: The UI-SPEC's badge padding breaks the chrome spacing gate

**What goes wrong:** `operator_host_test.exs` rejects `2px`/`6px`/`10px` and non-4-multiples in `gap|margin|padding`. The UI-SPEC's component-geometry table says the status badge uses `2px 8px` padding.
**Why it happens:** the UI-SPEC's own spacing table says `xs = 4px` is "Badge vertical padding", contradicting its geometry table.
**How to avoid:** use `padding: 4px 8px` (the spacing token) and note the deviation from the geometry table. Do not weaken the host spacing rule.
**Warning signs:** `refute Regex.match?(~r/\b(?:2|6|10)px\b/, …)` fires on the new badge rule.

### Pitfall 3: Adding a fourth `@book_view` without guarding the overview collections

**What goes wrong:** the `book-view` section renders `<div class="book-overview-collections">` for every non-nil `@book_view`; on Foundations it would render a section whose `aria-labelledby` points at nothing and would list Journeys.
**Why it happens:** the existing code relies on the `h1`/`h2` id swap between overview and journeys.
**How to avoid:** guard the collections with `:if={@book_view in ["overview", "journeys"]}` and render Foundations in a separate branch; add a structural test for the section order and for the absence of the Journeys collection on Foundations.
**Warning signs:** a duplicate `book-overview-journeys-heading` id or a dangling `aria-labelledby` in the Foundations HTML.

### Pitfall 4: The provenance entry count changes

**What goes wrong:** the UI-SPEC says "29 canon entries"; adding `known-source-differences.md` makes provenance `entries` 30 (merged entries 29). A test pinning 29 fails, or the new file is omitted and `bin/verify_canon` fails.
**Why it happens:** `provenance_entry_check` requires every loaded canon file to be listed [VERIFIED: bin/verify_canon:272-288].
**How to avoid:** add the file to `provenance.json` `entries`, decide whether "Canon entries" renders `length(provenance["entries"])` (30) or `length(canon.entries)` (29), and pin the actual rendered value. Correct the UI-SPEC number in the phase evidence.
**Warning signs:** `bin/verify_canon --check-canon` reports "missing from provenance".

### Pitfall 5: ADR 0027 blocks a test-env listener

**What goes wrong:** the natural harness (`server: true` in test) is explicitly forbidden by ADR 0027; the operator host also has no adapter dep in test.
**Why it happens:** the host was deliberately kept development-only.
**How to avoid:** use the separate dev-server path in `bin/verify_e2e` (Path A in §3.11) or record an ADR 0027 amendment before Path B.
**Warning signs:** `mix test` raises "no adapter configured" or the prod/test probes in `verify_operator_host_prod` fail.

### Pitfall 6: `style_attr_test` and `font-style`

**What goes wrong:** the contract regex `\bstyle\s*=` matches `font-style="…"` (word boundary after the hyphen).
**Why it happens:** the test guards against inline styles with a broad pattern.
**How to avoid:** use only `font-family`, `font-size`, `font-weight`, `letter-spacing`, `fill`, `stroke`, `stroke-width` on SVG; never `font-style`.
**Warning signs:** `test/contract/style_attr_test.exs` fails on the new component.

### Pitfall 7: ADR 0021 contract-test separation

**What goes wrong:** `canon_verify_wiring_test.exs`, `tarball_test.exs`, `style_attr_test.exs`, `canon_source_test.exs`, `asset_drift_test.exs`, `host_asset_consumption_test.exs` and `ci_shape_test.exs` live under `test/contract/**`. Editing any of them in the same PR as `lib/**` or `.github/**` fails the delivery guard.
**Why it happens:** ADR 0021.
**How to avoid:** the plan's implementation PRs must not modify `test/contract/**`. Adding a new contract file (`A`) is allowed; editing an existing one (`M`/`D`) is not. If `bin/verify_canon`'s checks need new wiring assertions, land them in a separate test-only PR.
**Warning signs:** the PR diff touches both `test/contract/` and `lib/`.

### Pitfall 8: `ci.yml` line cap and Node placement

**What goes wrong:** adding a job or step to `ci.yml` risks the 250-line cap and the "Node only in e2e/nightly" rule.
**Why it happens:** `ci_shape_test` enforces both.
**How to avoid:** change only `bin/verify_e2e`; keep Node/npm inside that script (not in YAML text outside the `e2e` segment).
**Warning signs:** `ci_shape_test` reports `ci_lines` or `node`.

### Pitfall 9: Canon-less fallback cannot redirect from `assign_book_view/4`

**What goes wrong:** `assign_book_view/4` returns a socket; `push_patch` returns a socket too, but discarding it loses the patch.
**Why it happens:** `handle_params` returns `{:noreply, socket}` from `resolve_params/3`.
**How to avoid:** set a pending-patch assign and return `{:noreply, push_patch(socket, …)}` from `resolve_params/3`.
**Warning signs:** the URL stays `?view=foundations` while the overview renders, or the page crashes.

## Code Examples

### Canon data additions (frontmatter shapes the parser accepts)

```markdown
---
kind: term
id: shipment
status: assumed
owner: "Fablebook"
reviewed: "2026-12-20"
avoid: [order, package, load]
---
One consignment moving from an origin to a destination, with its own id such as LGX-0417-DE.
```

```markdown
---
kind: rule
id: known-source-differences
status: proposal
owner: "Fablebook"
reviewed: "2026-12-21"
differences:
  - number: 1
    source: "Prose: 220px rail"
    contract: "156px rail"
    why: "The drawn board is the layout source; the Canvas is not a 1440px desktop"
  - number: 2
    source: "Prose: 48px top bar"
    contract: "44px top bar"
    why: "Same"
---
Where this Book deliberately differs from the pinned source.
```

### Foundations SVG swatch (no inline style)

```heex
<svg width="48" height="48" aria-hidden="true">
  <rect width="48" height="48" rx="4" fill={@token.value.hex} stroke="#D9D6CE" stroke-width="1" />
</svg>
<code class="foundations-token-path">{@relative_path}</code>
<code class="foundations-token-value">{@token.value.hex}</code>
```

### Routing clause and fallback

```elixir
defp assign_book_selection(%{"view" => view}, uri, socket, catalog, info)
     when view in ["overview", "journeys", "foundations"] do
  cond do
    not canonical_book_view_uri?(uri, info, view) ->
      unavailable_socket(socket)

    view == "foundations" and is_nil(catalog.canon) ->
      socket
      |> assign_book_view(catalog, info, "overview")
      |> assign(:pending_book_patch, book_overview_path(info))

    true ->
      assign_book_view(socket, catalog, info, view)
  end
end
```

`resolve_params/3` then returns `{:noreply, push_patch(socket, to: pending, replace: true)}` when `:pending_book_patch` is set.

### Declaration-block conformance helper (reuse the existing shape)

```elixir
{light, dark} = declaration_blocks(File.read!("priv/static/assets/app.css"))
for block <- [light, dark], {name, value} <- block_literals(block), not var?(value) do
  assert canon_value?(value), "#{name}: #{value} is not a canon value"
end
```

### Operator test helper (mirror vanilla)

```elixir
ExUnit.start(exclude: [:browser])

if System.get_env("FABLEBOOK_E2E") == "1" do
  {:ok, _} = Agent.start_link(fn -> [] end, name: OperatorHost.E2e.Errors)
  {:ok, _} = PhoenixTest.Playwright.Supervisor.start_link()
  Application.put_env(:phoenix_test, :base_url, System.get_env("FABLEBOOK_OPERATOR_E2E_URL"))
end
```

### `bin/verify_e2e` operator leg (separate dev server)

```bash
# after the vanilla leg
( cd hosts/operator
  env -u MIX_EXS -u MIX_LOCKFILE -u MIX_DEPS_PATH -u MIX_BUILD_PATH \
    MIX_ENV=test mix deps.get --check-locked
  MIX_ENV=dev FABLEBOOK_OPERATOR_SERVER=1 FABLEBOOK_OPERATOR_PORT=4019 \
    mix phx.server >/tmp/fablebook-operator-e2e.log 2>&1 &
  server_pid=$!
  trap 'kill "$server_pid" 2>/dev/null || true' EXIT
  for _ in $(seq 1 60); do curl -fsS http://127.0.0.1:4019/ >/dev/null && break; sleep 1; done
  MIX_ENV=test FABLEBOOK_E2E=1 FABLEBOOK_OPERATOR_E2E_URL=http://127.0.0.1:4019 \
    mix test --only browser --warnings-as-errors
)
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `?view=overview` / `?view=journeys` only | Add `?view=foundations` | Phase 29 | Third book-level view; canonical query guard extended |
| Canon data: terms/personas/jobs/rules | Add `avoid`, job `title`, known-differences rule | Phase 29 | Frontmatter shapes already supported; provenance grows by one |
| Board CSS validated by targeted selector assertions | Add declaration-block + rendered-board conformance | Phase 29 | Generic "used value" enforcement |
| One vanilla browser leg | Add operator leg in the same `e2e` job | Phase 29 | Real geometry/fonts/errors for the catalog and board |
| `bin/verify_canon` per-entry field checks | Add per-token-file and body checks | Phase 29 | Closes LOGCANON-05's "every entry, token file" wording |

**Deprecated/outdated:** none in this phase.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Path A (separate dev server) is acceptable under ADR 0027 and works in the pinned Playwright container | §3.11 | If the dev server cannot start or the test cannot reach it, the operator leg needs Path B (ADR amendment) |
| A2 | The UI-SPEC's "29 canon entries" is a stale count and the rendered value should be the actual provenance/merged count | §3.3, Pitfall 4 | A pinned test expectation may need a one-line correction |
| A3 | The retired-wording check can use the voice `Not this:` phrases as must-never-appear and glossary `avoid` with a documented exception | Pitfall 1 | If the owner insists on a literal glossary-avoid check, the board's `"Could not load shipments."` must change or the check must be scoped differently |
| A4 | The badge should use `4px 8px` padding (spacing token) rather than the geometry table's `2px 8px` | Pitfall 2 | A visual reviewer may see a 2px difference; the UI-SPEC should be reconciled |
| A5 | The operator host's `mix.lock` and `mix.floor.lock` can both be regenerated without changing root locks | §3.10 | `verify_ci_hosts` fails on `--check-locked` if either lock is stale |
| A6 | `lazy_html` in the operator host test is sufficient for text/attribute extraction; no browser is needed for the copy checks | §3.8 | A raw-token pass may be preferred; the vendored tokenizer is available |
| A7 | The 24 known-difference rows fit the frontmatter parser when every value is quoted | §3.3 | A value containing `: ` or starting with `#` must be quoted |

## Open Questions (RESOLVED)

1. **Operator server path (A vs B).**
   - What we know: ADR 0027 forbids serving in test; the dev listener is allowed; `phoenix_test_playwright` only needs `base_url`.
   - What's unclear: whether the separate dev-server process is stable enough in the pinned container and whether the owner prefers a one-process test listener.
   - RESOLVED: implement Path A; if it proves brittle, record an ADR 0027 amendment for Path B (Bandit `only: [:dev, :test]`, `server: FABLEBOOK_E2E == "1"` in test, prod untouched). Plan 04 Task 1 implements Path A.

2. **"Canon entries" count (29 vs 30).**
   - What we know: provenance `entries` is 29 today; adding the rule makes it 30; merged entries become 29.
   - What's unclear: which count the UI-SPEC's "29" meant.
   - RESOLVED: render `length(provenance["entries"])` (30) because the UI-SPEC's data-source table names provenance `entries`; pin 30 and correct the UI-SPEC note. Plan 01 pins 30.

3. **Retired-wording semantics.**
   - What we know: the owner decision says glossary rejected terms + voice rejected side; the board legitimately says "Could not load shipments."
   - What's unclear: whether an exception list is acceptable or the canon `avoid` data should be split into "words to avoid" vs "retired phrases".
   - RESOLVED: keep the data-derived set, add a one-line documented exception for the verb "load", and record the decision in the phase evidence. Plan 01 adds `avoid_exceptions: [load]`; Plan 03 asserts it.

4. **`bin/verify_canon` contract-test separation.**
   - What we know: `canon_verify_wiring_test.exs` pins the modes and roots; ADR 0021 forbids editing it with `lib/`/`.github/` changes.
   - What's unclear: whether the plan needs new wiring assertions.
   - RESOLVED: keep `canon_verify_wiring_test.exs` untouched; add new behavior assertions in a non-contract test or a separate test-only PR. Plan 03 proves the new checks by running the script.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir | All lanes | ✓ | 1.20.4 | — |
| Erlang/OTP | All lanes | ✓ | 29 | — |
| Node | e2e only | ✓ | 26.10.0 | — |
| npm | e2e only | ✓ | 11.19.1 | — |
| Playwright | Operator/vanilla e2e | ✓ (installed in `hosts/vanilla/assets/node_modules`) | 1.64.1 | `npm install playwright@1.64.1` in `bin/verify_e2e` |
| curl | Operator e2e readiness | ✓ | 8.7.1 | Poll with `mix run`/`elixir` if absent |
| openssl | `verify_operator_host_prod` only | ✓ | 3.6.3 | — |

**Missing dependencies with no fallback:** none.
**Missing dependencies with fallback:** none.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit (Elixir 1.20.4); `PhoenixTest.Playwright` 0.19.0 for browser |
| Config file | root `mix.exs` / `hosts/operator/mix.exs` / `hosts/operator/config/test.exs` |
| Quick run command | `MIX_ENV=test mix test test/fablebook/... --warnings-as-errors` (root) or `cd hosts/operator && MIX_ENV=test mix test test/... --warnings-as-errors` |
| Full suite command | `mix ci` (root); `bin/verify_operator_host`; `bin/verify_e2e` |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| LOGCANON-03 | Foundations renders 7 sections in order, counts, badges, links, escaped prose | structural | operator `catalog_ui_test.exs` (new tests) | ❌ Wave 0 |
| LOGCANON-03 | Canon-less Book hides the link; direct URL renders overview and normalizes | structural | operator catalog test | ❌ Wave 0 |
| LOGCANON-03 | No `style=`; no `phx-*`; Signal only in generated fills | structural | root `style_attr_test` + operator source scan | ✅ (style) / ❌ (Signal) |
| LOGCANON-04 | Every `--lx-*` literal is a canon value | structural | operator conformance test | ❌ Wave 0 |
| LOGCANON-04 | Every rendered board value resolves to canon or documented exception | structural | operator conformance test | ❌ Wave 0 |
| LOGCANON-04 | Storybook modules contain no raw hex/rgb/hsl/px/rem | structural | root source lint | ❌ Wave 0 |
| LOGCANON-05 | Retired wording and `thisNotThat` absent from rendered board text/attrs | structural | operator copy test | ❌ Wave 0 |
| LOGCANON-05 | 8 contrast pairs meet stated minimums | structural | `bin/verify_canon --check-canon` (lint) + root test | ✅ (verify_canon) |
| LOGCANON-05 | Every entry, token file, provenance commit, notice | structural | `bin/verify_canon --check-canon` | ✅ / extend |
| EVID precursor | Chrome, Foundations, board geometry, fonts, overflow, zero errors | e2e | `bin/verify_e2e` operator leg | ❌ Wave 0 |
| — | `e2e` duration measured | evidence | hosted run link + `CI-PERFORMANCE.md` | ❌ Wave 0 |

### Sampling Rate

- **Per task commit:** `mix format --check-formatted`, `mix compile --warnings-as-errors`, `mix credo --strict`, `mix xref graph --format cycles --label compile-connected --fail-above 0`, `bin/verify_canon --check-canon` (the `bin/pre_push` set).
- **Per wave merge:** the focused operator tests and the root `mix ci` lane.
- **Phase gate:** full `mix ci`, `bin/verify_operator_host`, and a hosted exact-head `e2e` run.

### Wave 0 Gaps

- [ ] `hosts/operator/test/` Foundations structural tests (section order, counts, links, badges, empty states).
- [ ] `hosts/operator/test/` declaration-block + rendered-board conformance tests.
- [ ] Root source-lint test over `hosts/operator/storybook/*.ex`.
- [ ] `hosts/operator/test/` glossary/retired/`thisNotThat` copy test.
- [ ] `hosts/operator/test/operator_browser_test.exs` (browser tag) + `test/support` logger + `test_helper` wiring.
- [ ] `bin/verify_e2e` operator leg.
- [ ] `hosts/operator/mix.lock` and `mix.floor.lock` regenerated.

*(No framework install gap: ExUnit and `phoenix_test_playwright` are already available.)*

## Security Domain

> Required because `security_enforcement` is absent (treated as enabled).

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | — |
| V3 Session Management | No | — |
| V4 Access Control | No | — |
| V5 Input Validation | Yes | Canon frontmatter/token validation (existing); HEEx auto-escaping for all canon prose; SVG attributes built from validated token values |
| V6 Cryptography | No | Existing `:crypto` hashing only; no new crypto |

### Known Threat Patterns for this stack

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Stored XSS via canon prose | Tampering / Elevation | Render as escaped paragraphs; never `Phoenix.HTML.raw` on canon text; no Markdown renderer |
| Inline style injection | Tampering | `style_attr_test` contract; SVG presentation attributes only |
| Path traversal via canon declaration | Information Disclosure | `Canon.resolve_root/2` rejects absolute, `..`, NUL, symlinks [VERIFIED: lib/fablebook/canon.ex:101-153] |
| CSP bypass in the browser leg | Elevation | Do not set `bypass_csp: true`; the existing CSP `script-src 'self' 'nonce-…'` stays in force |
| Console/page error leakage | Information Disclosure | The logger records only in the test process; no production path |

## Sources

### Primary (HIGH confidence)
- Repo files read this session: `lib/fablebook/book_live.ex`, `catalog.ex`, `canon.ex`, `canon/{entry,tokens,scheme,contrast,provenance,frontmatter,layers}.ex`, `catalog_components.ex`, `html/tokenizer.ex`, `assets.ex`, `url_state.ex`; `hosts/operator/{mix.exs,config/config.exs,config/test.exs,lib/operator_host.ex,priv/static/assets/app.css,storybook/{operator_book,dispatch_board}.ex,design/**}`; `hosts/vanilla/{mix.exs,config/test.exs,test/test_helper.exs,test/support/e2e_js_logger.ex,test/vanilla_web/*}`; `bin/{verify_canon,verify_e2e,pre_push,verify_operator_host,verify_operator_host_prod,verify_ci_hosts,verify_root_dependency_boundary,build_chrome_assets}`; `.github/workflows/ci.yml`; `test/contract/{style_attr,tarball,ci_shape,canon_source,canon_verify_wiring,asset_drift,host_asset_consumption,dependency_budget}.exs`; `hosts/operator/test/{catalog_ui,canon,dispatch_board,operator_host,catalog_reload}_test.exs`; `GLOSSARY.md`; `docs/adr/{0013,0021,0027,0028,0029,0030}`; `.planning/{REQUIREMENTS,STATE,ROADMAP,VERIFICATION}.md`; `.planning/references/{OWNER-UX-FEEDBACK,MILESTONE-START-RESEARCH}.md`; phase `29-CONTEXT.md`, `29-UI-SPEC.md`.
- `hosts/vanilla/deps/phoenix_test_playwright/lib/phoenix_test/playwright/{case,config}.ex` and `hosts/vanilla/deps/playwright_ex/lib/playwright_ex/{periphery/js_logger.ex,processes/connection.ex}` — verified `assets_dir`, `base_url`, and `pageerror`/`console` routing.
- Hex API metadata for `phoenix_test_playwright` 0.19.0 (MIT, 478k downloads), `playwright_ex` 0.16.0 (Apache-2.0), `phoenix_test` 0.14.0 (MIT), `websockex` 0.5.2 (MIT) — fetched 2026-12-21.
- Token analysis this session: 104 merged tokens, 34 non-contrast color swatches, 6 typography, 2 fontFamily, 7 role values, 8 contrast pairs; every `.lx-board` literal is a canon value; zero raw-value hits in `hosts/operator/storybook/*.ex`.

### Secondary (MEDIUM confidence)
- ADR 0027's "disabled in test" reading and the separate-dev-server viability; ADR 0021's contract-test separation.

### Tertiary (LOW confidence)
- None material. The package-legitimacy seam has no Hex ecosystem; the audit relies on the existing vanilla lock and Hex metadata.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — versions and pins read from repo locks and Hex metadata.
- Architecture: HIGH for routing/canon/rendering seams (read this session); MEDIUM for the browser server path (ADR 0027 decision).
- Pitfalls: HIGH — each is tied to a concrete file/line and a reproduced conflict.

**Research date:** 2026-12-21
**Valid until:** 2027-01-20 (30 days; stable repo, but re-check `phoenix_test_playwright`/Playwright versions before implementation).

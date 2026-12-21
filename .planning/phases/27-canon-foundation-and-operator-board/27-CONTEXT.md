# Phase 27: Canon foundation and operator board - Context

**Gathered:** 2026-12-20
**Status:** Ready for planning

<domain>
## Phase Boundary

Load the pinned Logistify canon through Fablebook's own parser, DTCG token profile and scheme/role manifest as a brand canon layered under a product canon, expose the resolved canon on the Catalog, and render the operator dispatch board's happy state (source case `case-console-board`) as a real host-owned presentational Screen in the UI catalog. Phase 27 does not enforce citation existence, complete the operator state set, build Foundations, add the driver screens, author the Journey, or add the operator browser harness; those are Phases 28 to 31.

</domain>

<decisions>
## Implementation Decisions

### Canon format and entry kinds
- Canon is two layer roots under `hosts/operator/design/`: `brand/` and `product/`, plus `provenance.json`; the Book declares `canon: [brand: "design/brand", product: "design/product"]` (project-relative under the host root; absolute paths, `..`, NUL and symlinks rejected).
- Entry kinds are `term`, `persona`, `job`, `twin`, `rule`, `section`, `journey`, `voice` and `tone`; one Markdown file per entry, `id` equal to the file basename, required `kind`, `id`, `status` (`confirmed|assumed|proposal`), `owner` and `reviewed` (quoted date).
- The parser is a line-oriented strict subset in `lib/fablebook/canon/frontmatter.ex`: 2-space indentation, one-level block maps, block lists, lists of flat maps, inline scalar lists, plain/single/double-quoted scalars, integers, floats, booleans, null and comments; it rejects anchors, aliases, tags, block scalars, directives, flow maps, unquoted dates, YAML 1.1 booleans, duplicate keys and 3-space indentation, with caps of 16 KiB frontmatter, 256 KiB body, 128 top-level keys, 1000 list items and depth 3.
- A malformed file fails with `%Fablebook.Error{type: :canon_invalid}` whose `details` carry `file`, `line`, `key`, `value` and `fix`, so the UI catalog and `bin/verify_canon` can render the fix without parsing the message.
- Journeys are separate `product/journeys/<id>.md` files, not steps inside job files; this supersedes ADR 0012's 2026-10-28 journey amendment.

### Tokens, scheme/role manifest and contrast
- The source `tokens.json` is copied verbatim to `brand/tokens/logistify.tokens.json`; the reader never writes it. The reader accepts token objects with `$value`, group `$type` inheritance, `$description`, `$extensions`, `$deprecated` and the documented DTCG value types.
- Color `$value` objects are normalized in memory to `%{color_space, components, alpha, hex, css}`; for `srgb` the `hex` is verified from components within 1/255, and string colors normalize to the same shape.
- `$extensions` are preserved verbatim and round-tripped structurally plus as canonical sorted-key bytes, reusing the bundle encoder rather than adding a second one.
- The source's 16 numeric `contrast` keys are accepted only under `color.contrast-pairs.<pair>.<scheme>` as annotations; that is the profile's only documented source deviation.
- Aliases (`$value: "{color.light.paper}"`) resolve against the merged set with cycle detection and a 16-link cap; the alias string is retained with a `resolved` field.
- `design/brand/tokens/scheme.json` (`fablebook-scheme/v1`) declares `default: light`, the `light`/`dark` schemes and role maps for color, font, type, space, radius and motion; a DTCG resolver wins when one exists. Every role must resolve in every scheme.
- CSS role properties use the host namespace `--lx-*` (for example `--lx-paper`, `--lx-ink`, `--lx-status-failed-text`); `--fb-*` is reserved for Fablebook chrome (ADR 0013) and is never used for the Logistify UI.
- `lib/fablebook/canon/contrast.ex` recomputes the eight declared pairs with WCAG 2.2 relative luminance; each must meet its stated minimum and match its stated ratio within 0.05.

### Canon layering, provenance and loading
- Brand loads first, then product; product wins on the same id or token path. A Markdown override must carry `waiver: {reason: "..."}` with a nonempty reason; a token override must have a matching entry in `product/waivers.json`; no deletion syntax; lists are replaced, not appended.
- The resolved canon is exposed as a `canon` key on the Catalog (`%Fablebook.Canon{}`), and is `nil` for Books without a `canon:` option.
- Canon loads at catalog build through `Fablebook.Canon.load/1`, the single filesystem boundary. The catalog stays process-free, cache-free and deterministic; ADR 0012 records that it is a function of the Book declaration, the compiled modules and the canon files.
- `Catalog.membership/1` includes content digests of the canon files, so editing a canon file refreshes an open catalog without a restart.
- `hosts/operator/design/provenance.json` (`fablebook-canon-provenance/v1`) records the source repository, tag, commit, per-file SHA-256 for the copied token file, the two font subsets and the two OFL texts, entry pointers, and the `name-not-cleared` notice. Runtime never constructs a `.cache/` path.
- `bin/verify_canon` is scaffolded in Phase 27; its `--check-source` mode reads `.cache/brand_sources/logistify-brand` only when present and at the pinned commit, otherwise reports `not-run`, never `pass`.

### Operator dispatch board
- A new host Story `OperatorHost.Book.DispatchBoard` (module name sorts before `DispatcherRecovery`, so the board is the opening Canvas as Phase 27 criterion 6 requires) declares one Screen Scenario for source case `case-console-board`, with `persona: "persona-dispatcher"`, `job: "job-dispatcher"`, `group: "Board"`, `state: :happy`, `tags: ["case-console-board"]`.
- The board is a host-owned presentational function component `OperatorHost.Components.DispatchBoard.board/1` under `hosts/operator/storybook/` (dev/test only), decomposed into a top bar, compact rail, filters, table, rows, status chips and the raised bulk bar. No `phx-click`; buttons are inert `type="button"`; row selection is conveyed with `aria-selected` and a visual checkbox.
- Source fidelity: five literal rows (LGX-0417-DE Failed, LGX-0421-DE In transit, LGX-0398-FR Delayed, LGX-0377-DE Delivered, LGX-0430-FR In transit) with the source's routes, drivers, windows, weights and two selected rows; header Status, Shipment, Route, Driver, Window, Weight; status words in text with the source's chip colors; ids in Red Hat Mono; the bulk bar reads "2 selected" with Reassign, Retry and Export; the top bar shows the wordmark as text "Logistify" in Archivo 700 and the source's user.
- Layout: 156 px rail, 44 px top bar, 32 px rows, 13 px dense text, 12 px uppercase labels, 12-column grid with `minmax(0, 1fr)` flexible tracks and fixed 20/88/112/88/64 px tracks; the prose 220/48 px and the drawing's 11/12 px are recorded as known source differences.
- The board adapts with a container query: full seven columns above a 900 px container, the source's narrow four-column table below it, and the rail hidden below 560 px. At the current Canvas width (about 496 to 656 px) the narrow table is what renders, with the compact rail still visible at 560 px and above.
- CSS lives in `hosts/operator/priv/static/assets/app.css` with role-backed `--lx-*` properties on the board root; the component emits only `class` and `data-*`, never `style=`. The two Latin `.woff2` subsets and both OFL license texts are copied from the pinned source into the host with provenance; no logo, photo, sound or other asset is copied.
- The board keeps the name-not-cleared notice. The legacy `DispatcherRecovery` Story and `Fablebook.Render.operator_content/1` are untouched, so the bundle goldens stay stable; the legacy `ops-lead`/`JOB-01`/`JOB-02` citations migrate in Phase 28.

### Verification and lanes
- Pure canon tests run in the root `mix ci` lane; the board and host canon run in the operator host suite via `bin/verify_operator_host`; no new CI job or workflow, and `ci.yml` stays within 250 lines.
- The no-overflow claim is evidenced now by structural CSS/markup invariants (fixed or `minmax(0, ...)` tracks, `min-width: 0`, ellipsis and nowrap cells, the compact table's deterministic width budget) and by a local browser measurement during verification. Hosted operator geometry is `not-run` until the Phase 29 harness; nothing is claimed as a browser pass.
- The manifest fixtures under `hosts/operator/test/fixtures/manifest/` are recorded outputs and are regenerated; `bin/verify_operator_host_prod`'s exact ID pin and `bin/verify_operator_host`'s suite list are updated. `test/contract/**` and `test/planning/**` are never edited in the implementation PR; a new canon-source contract test lands in its own PR.
- Phase 28 owns the requirement-text correction from "eight of nine console cases are dark" to the source's ten console cases (one light, nine dark).

### Decided autonomously
- [Canon format] Q: "How is frontmatter parsed?" → Selected: "A line-oriented strict-subset parser in lib/fablebook/canon/frontmatter.ex" — a local parser change touches only canon fixtures.
- [Canon format] Q: "What is the error contract?" → Selected: "%Fablebook.Error{type: :canon_invalid} with file, line, key, value and fix in details" — an internal error shape on an existing closed type.
- [Canon format] Q: "Where do journeys live?" → Selected: "Separate product/journeys/<id>.md files" — additive files with no consumer yet.
- [Tokens] Q: "How are object color values normalized?" → Selected: "In memory to color_space, components, alpha, hex and css" — no persisted schema changes.
- [Tokens] Q: "How do $extensions round-trip?" → Selected: "Structural equality plus canonical sorted-key bytes, reusing the bundle encoder" — internal representation.
- [Tokens] Q: "Where may the contrast numbers live?" → Selected: "Only under color.contrast-pairs.<pair>.<scheme> as annotations" — a profile-only rule.
- [Tokens] Q: "How do aliases resolve?" → Selected: "Against the merged set with cycle detection and a 16-link cap" — internal resolution.
- [Scheme] Q: "Where is the scheme/role manifest?" → Selected: "design/brand/tokens/scheme.json with fablebook-scheme/v1" — one new file, no consumer until Phase 29.
- [Scheme] Q: "Which CSS property namespace?" → Selected: "--lx-* on the board root, never --fb-*" — CSS names only, no data migration.
- [Layering] Q: "How is an override detected?" → Selected: "Same id or token path across layers, with a required waiver" — a loader-internal rule.
- [Layering] Q: "How is the canon exposed?" → Selected: "A canon key on the Catalog, resolved from the Book's canon: paths" — an additive catalog key.
- [Layering] Q: "How does a canon edit reload the catalog?" → Selected: "Membership includes content digests of the canon files" — an additive membership entry.
- [Provenance] Q: "How is provenance checked at runtime?" → Selected: "A checked-in provenance.json with commit, file hashes, pointers and notices" — a data file with no runtime cache read.
- [Board] Q: "How is the caseId carried?" → Selected: "A scenario tag plus data-case-id and a /cases/0 citation" — no Story option added.
- [Board] Q: "Which rail and row sizes?" → Selected: "156 px rail, 44 px top bar, 32 px rows, 13 px text, 12 px labels" — CSS values.
- [Board] Q: "How is the wordmark shown without copying a logo?" → Selected: "The text Logistify in Archivo 700" — markup only.
- [Board] Q: "Which table renders at the Canvas width?" → Selected: "The source's narrow four-column table below a 900 px container" — a container query.
- [Verification] Q: "Where do pure canon tests run?" → Selected: "The root mix ci lane, with no new job or workflow" — lane placement.
- [Verification] Q: "How is no overflow evidenced before Phase 29?" → Selected: "Structural invariants plus a local browser measurement, with hosted geometry not-run" — evidence labelling only.

### Claude's Discretion
None — every question was decided autonomously or settled by the milestone requirements and the pinned source.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Fablebook.Error` already has `:canon_invalid` and `:invalid_token_set` types, so the canon error contract adds no new error type.
- The sorted-key JSON encoder in `lib/fablebook/bundle/json.ex` is reused for canonical token bytes.
- `Fablebook.Catalog` already validates Book declarations in `normalize_book/2` and exposes `membership/1` for reload; the `canon` key and canon digests extend both.
- `Fablebook.Story` records scenario metadata at compile time; the board needs no Story option change.
- The host already serves `hosts/operator/priv/static/assets/app.css` and the root layout loads it; board CSS joins that file.

### Established Patterns
- Books are plain `__fablebook_book__/0` functions; unknown keys are ignored, so `canon:` must be wired explicitly.
- Stories are discovered by module namespace and sorted by module name; the first Scenario is the default Canvas.
- Host-owned subjects render through the generic attrs/slots branch of `Fablebook.Render`.
- Contract tests under `test/contract/**` and `test/planning/**` are never edited in the implementation PR (ADR 0021).

### Integration Points
- `lib/fablebook/catalog.ex` (`normalize_book/2`, `build_raw/2`, `normalize_build_result/1`, `membership/1`, `stop_metadata/3`).
- New `lib/fablebook/canon/{frontmatter,tokens,scheme,contrast,entry,provenance,canon}.ex` modules.
- `hosts/operator/storybook/operator_book.ex` (Book `canon:` and the new component declaration), new `hosts/operator/storybook/dispatch_board.ex`, `hosts/operator/priv/static/assets/app.css`, `hosts/operator/design/**`.
- `hosts/operator/test/{dispatch_board,operator_host,catalog_ui,catalog_reload}_test.exs`, `hosts/operator/test/fixtures/manifest/*`, `bin/verify_operator_host`, `bin/verify_operator_host_prod`.

</code_context>

<specifics>
## Specific Ideas

- Source case `case-console-board` is the happy state: "Five shipments on one aligned board in light, two rows selected and the bulk bar raised."
- The product surface is the **UI catalog**; never call it a workbench in user-facing copy.
- Owner feedback: show useful content immediately, keep navigation familiar, keep the Canvas quiet, and check every user-facing label against `GLOSSARY.md`.

</specifics>

<deferred>
## Deferred Ideas

- Phase 28: citation enforcement, the remaining nine console cases, coverage, `section:` on Story, `bin/verify_canon` in `lint`/`pre_push`, and the "eight of nine" correction.
- Phase 29: Foundations, role-backed CSS conformance, cheap canon lints, and the operator browser harness.
- Phase 30: driver screens. Phase 31: the Journey, the browser proof and owner review.
- Later: a strict DTCG resolver, Themes, Directions, `mix fablebook.tokens`, the shipper portal, the three-Book split, Placement and static render.

</deferred>

# Phase 27: Canon foundation and operator board - Research

**Researched:** 2026-12-20
**Domain:** Strict Markdown frontmatter parsing, DTCG token reading, canon layering/provenance, and a host-owned presentational Screen
**Confidence:** HIGH for the code seams, source data and test pins; MEDIUM for the two open interpretation points (resolver precedence, UI error rendering)

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### Canon format and entry kinds
- Canon is two layer roots under `hosts/operator/design/`: `brand/` and `product/`, plus `provenance.json`; the Book declares `canon: [brand: "design/brand", product: "design/product"]` (project-relative under the host root; absolute paths, `..`, NUL and symlinks rejected).
- Entry kinds are `term`, `persona`, `job`, `twin`, `rule`, `section`, `journey`, `voice` and `tone`; one Markdown file per entry, `id` equal to the file basename, required `kind`, `id`, `status` (`confirmed|assumed|proposal`), `owner` and `reviewed` (quoted date).
- The parser is a line-oriented strict subset in `lib/fablebook/canon/frontmatter.ex`: 2-space indentation, one-level block maps, block lists, lists of flat maps, inline scalar lists, plain/single/double-quoted scalars, integers, floats, booleans, null and comments; it rejects anchors, aliases, tags, block scalars, directives, flow maps, unquoted dates, YAML 1.1 booleans, duplicate keys and 3-space indentation, with caps of 16 KiB frontmatter, 256 KiB body, 128 top-level keys, 1000 list items and depth 3.
- A malformed file fails with `%Fablebook.Error{type: :canon_invalid}` whose `details` carry `file`, `line`, `key`, `value` and `fix`, so the UI catalog and `bin/verify_canon` can render the fix without parsing the message.
- Journeys are separate `product/journeys/<id>.md` files, not steps inside job files; this supersedes ADR 0012's 2026-10-28 journey amendment.

#### Tokens, scheme/role manifest and contrast
- The source `tokens.json` is copied verbatim to `brand/tokens/logistify.tokens.json`; the reader never writes it. The reader accepts token objects with `$value`, group `$type` inheritance, `$description`, `$extensions`, `$deprecated` and the documented DTCG value types.
- Color `$value` objects are normalized in memory to `%{color_space, components, alpha, hex, css}`; for `srgb` the `hex` is verified from components within 1/255, and string colors normalize to the same shape.
- `$extensions` are preserved verbatim and round-tripped structurally plus as canonical sorted-key bytes, reusing the bundle encoder rather than adding a second one.
- The source's 16 numeric `contrast` keys are accepted only under `color.contrast-pairs.<pair>.<scheme>` as annotations; that is the profile's only documented source deviation.
- Aliases (`$value: "{color.light.paper}"`) resolve against the merged set with cycle detection and a 16-link cap; the alias string is retained with a `resolved` field.
- `design/brand/tokens/scheme.json` (`fablebook-scheme/v1`) declares `default: light`, the `light`/`dark` schemes and role maps for color, font, type, space, radius and motion; a DTCG resolver wins when one exists. Every role must resolve in every scheme.
- CSS role properties use the host namespace `--lx-*` (for example `--lx-paper`, `--lx-ink`, `--lx-status-failed-text`); `--fb-*` is reserved for Fablebook chrome (ADR 0013) and is never used for the Logistify UI.
- `lib/fablebook/canon/contrast.ex` recomputes the eight declared pairs with WCAG 2.2 relative luminance; each must meet its stated minimum and match its stated ratio within 0.05.

#### Canon layering, provenance and loading
- Brand loads first, then product; product wins on the same id or token path. A Markdown override must carry `waiver: {reason: "..."}` with a nonempty reason; a token override must have a matching entry in `product/waivers.json`; no deletion syntax; lists are replaced, not appended.
- The resolved canon is exposed as a `canon` key on the Catalog (`%Fablebook.Canon{}`), and is `nil` for Books without a `canon:` option.
- Canon loads at catalog build through `Fablebook.Canon.load/1`, the single filesystem boundary. The catalog stays process-free, cache-free and deterministic; ADR 0012 records that it is a function of the Book declaration, the compiled modules and the canon files.
- `Catalog.membership/1` includes content digests of the canon files, so editing a canon file refreshes an open catalog without a restart.
- `hosts/operator/design/provenance.json` (`fablebook-canon-provenance/v1`) records the source repository, tag, commit, per-file SHA-256 for the copied token file, the two font subsets and the two OFL texts, entry pointers, and the `name-not-cleared` notice. Runtime never constructs a `.cache/` path.
- `bin/verify_canon` is scaffolded in Phase 27; its `--check-source` mode reads `.cache/brand_sources/logistify-brand` only when present and at the pinned commit, otherwise reports `not-run`, never `pass`.

#### Operator dispatch board
- A new host Story `OperatorHost.Book.DispatchBoard` (module name sorts before `DispatcherRecovery`, so the board is the opening Canvas as Phase 27 criterion 6 requires) declares one Screen Scenario for source case `case-console-board`, with `persona: "persona-dispatcher"`, `job: "job-dispatcher"`, `group: "Board"`, `state: :happy`, `tags: ["case-console-board"]`.
- The board is a host-owned presentational function component `OperatorHost.Components.DispatchBoard.board/1` under `hosts/operator/storybook/` (dev/test only), decomposed into a top bar, compact rail, filters, table, rows, status chips and the raised bulk bar. No `phx-click`; buttons are inert `type="button"`; row selection is conveyed with `aria-selected` and a visual checkbox.
- Source fidelity: five literal rows (LGX-0417-DE Failed, LGX-0421-DE In transit, LGX-0398-FR Delayed, LGX-0377-DE Delivered, LGX-0430-FR In transit) with the source's routes, drivers, windows, weights and two selected rows; header Status, Shipment, Route, Driver, Window, Weight; status words in text with the source's chip colors; ids in Red Hat Mono; the bulk bar reads "2 selected" with Reassign, Retry and Export; the top bar shows the wordmark as text "Logistify" in Archivo 700 and the source's user.
- Layout: 156 px rail, 44 px top bar, 32 px rows, 13 px dense text, 12 px uppercase labels, 12-column grid with `minmax(0, 1fr)` flexible tracks and fixed 20/88/112/88/64 px tracks; the prose 220/48 px and the drawing's 11/12 px are recorded as known source differences.
- The board adapts with a container query: full seven columns above a 900 px container, the source's narrow four-column table below it, and the rail hidden below 560 px. At the current Canvas width (about 496 to 656 px) the narrow table is what renders, with the compact rail still visible at 560 px and above.
- CSS lives in `hosts/operator/priv/static/assets/app.css` with role-backed `--lx-*` properties on the board root; the component emits only `class` and `data-*`, never `style=`. The two Latin `.woff2` subsets and both OFL license texts are copied from the pinned source into the host with provenance; no logo, photo, sound or other asset is copied.
- The board keeps the name-not-cleared notice. The legacy `DispatcherRecovery` Story and `Fablebook.Render.operator_content/1` are untouched, so the bundle goldens stay stable; the legacy `ops-lead`/`JOB-01`/`JOB-02` citations migrate in Phase 28.

#### Verification and lanes
- Pure canon tests run in the root `mix ci` lane; the board and host canon run in the operator host suite via `bin/verify_operator_host`; no new CI job or workflow, and `ci.yml` stays within 250 lines.
- The no-overflow claim is evidenced now by structural CSS/markup invariants (fixed or `minmax(0, ...)` tracks, `min-width: 0`, ellipsis and nowrap cells, the compact table's deterministic width budget) and by a local browser measurement during verification. Hosted operator geometry is `not-run` until the Phase 29 harness; nothing is claimed as a browser pass.
- The manifest fixtures under `hosts/operator/test/fixtures/manifest/` are recorded outputs and are regenerated; `bin/verify_operator_host_prod`'s exact ID pin and `bin/verify_operator_host`'s suite list are updated. `test/contract/**` and `test/planning/**` are never edited in the implementation PR; a new canon-source contract test lands in its own PR.
- Phase 28 owns the requirement-text correction from "eight of nine console cases are dark" to the source's ten console cases (one light, nine dark).

### Claude's Discretion
None — every question was decided autonomously or settled by the milestone requirements and the pinned source.

### Deferred Ideas (OUT OF SCOPE)
- Phase 28: citation enforcement, the remaining nine console cases, coverage, `section:` on Story, `bin/verify_canon` in `lint`/`pre_push`, and the "eight of nine" correction.
- Phase 29: Foundations, role-backed CSS conformance, cheap canon lints, and the operator browser harness.
- Phase 30: driver screens. Phase 31: the Journey, the browser proof and owner review.
- Later: a strict DTCG resolver, Themes, Directions, `mix fablebook.tokens`, the shipper portal, the three-Book split, Placement and static render.
</user_constraints>

## Summary

Phase 27 has two halves that meet at `Fablebook.Catalog`: a pure, filesystem-bounded canon loader
(`Fablebook.Canon.load/1`) that parses strict Markdown frontmatter, reads the pinned Logistify DTCG
token file plus an authored scheme/role manifest, layers a product canon over a brand canon, and
checks provenance without reading `.cache/`; and a host-owned presentational dispatch board that
renders the source case `case-console-board` as the first Screen in the operator Book.

The code seams are narrow and already exist. `Catalog.normalize_book/2` accepts optional Book keys,
`Catalog.build_raw/2` is the build pipeline, `Catalog.normalize_build_result/1` is the error
normalizer, `Catalog.membership/1` is the reload fingerprint, and `Catalog.stop_metadata/3` is the
telemetry stop payload. The only mandatory Catalog change is additive: normalize a `canon:` option,
call `Canon.load/1` in the build pipeline, pass `%Fablebook.Error{}` through `normalize_build_result/1`,
and add canon content digests to `membership/1`. `Fablebook.Error` already has both `:canon_invalid`
and `:invalid_token_set`; `Fablebook.Story` already accepts `persona`, `job`, `state`, `group` and
`tags`; `Fablebook.Render` already has the generic `attrs_slots` branch the board needs. No Story,
Render or BookLive change is required for the board itself.

The highest-risk items are not framework unknowns; they are scope and ordering. The frontmatter
parser must stay inside ADR 0012's strict subset and its 500-line reversal trigger. Adding a Story
that sorts first changes the opening Canvas and several exact host-test pins, so those updates must
be deliberate. The board CSS must be appended after `.operator-preview` in `app.css` or the existing
catalog contrast/type/spacing test will scan it and fail. The manifest fixtures are recorded outputs
and must be regenerated, with a `Recorded-Output-Change:` trailer.

**Primary recommendation:** implement the canon as eight `@moduledoc false` modules behind one
`Fablebook.Canon.load/1` boundary, keep the parser under 500 lines with a source-line guard, and
implement the board as one host component plus one Story with a new `dispatch_board` component
declaration. Split the work into five plans: parser, tokens/scheme/contrast, layering/provenance/
Catalog plus host canon data, board plus host-test/script updates, then ADR amendments, `bin/verify_canon`
scaffold, guards and verification evidence.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Strict frontmatter parsing | Library (`lib/fablebook/canon/frontmatter.ex`) | — | Pure function over bytes; no host knowledge, no runtime eval, no atoms from input. |
| Token profile + scheme/role manifest | Library (`lib/fablebook/canon/tokens.ex`, `scheme.ex`) | — | The profile is Fablebook's own code; the source is read-only data. |
| Contrast recomputation | Library (`lib/fablebook/canon/contrast.ex`) | — | WCAG math is deterministic and belongs beside the token reader. |
| Canon layering + waivers | Library (`lib/fablebook/canon/layers.ex`) | — | Brand/product precedence is a canon rule, not a host rule. |
| Filesystem boundary + provenance | Library (`lib/fablebook/canon.ex`, `provenance.ex`) | Verification script (`bin/verify_canon`) | `Canon.load/1` is the only runtime reader; `.cache/` is only for the opt-in source check. |
| Catalog integration | Library (`lib/fablebook/catalog.ex`) | — | The Catalog is a pure function of the Book, compiled modules and canon files; no process or cache. |
| Canon data (brand/product) | Host (`hosts/operator/design/`) | — | The canon is host-owned, not packaged, and never compiled in prod. |
| Board Story/component | Host (`hosts/operator/storybook/`) | — | Dev/test-only presentational function component; the Canvas renders it through the host pipeline. |
| Board CSS + fonts | Host (`hosts/operator/priv/static/assets/`) | — | The host serves `app.css` and `/assets/fonts/*`; the library ships no Logistify chrome. |
| Manifest/scripts | Host + `bin/` | — | Recorded outputs and suite/ID pins are host-local; no CI workflow change. |

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| CANONCORE-01 | Each required canon kind loads from one Markdown file with the documented strict frontmatter subset; a malformed file fails with file/line/key/value/fix; property-tested, no YAML dependency, bounded hostile-input pass. | `Frontmatter.parse/2` algorithm, `Entry.from_frontmatter/2`, error details, StreamData strategy, hostile table, 500-line guard. |
| CANONCORE-02 | DTCG tokens load with a compatibility profile and scheme/role manifest; color `$value` objects accepted; `$extensions` round-trip; source never written; eight declared contrast pairs recompute. | `Tokens.load/2`, color normalization, alias resolution, `Bundle.JSON` reuse, `Scheme.load/2`, `Contrast.check/1`; exact source hashes and contrast values below. |
| CANONCORE-03 | A Book declares one product canon over a brand canon through `canon:`; host-owned under `hosts/operator/design/`; resolved canon on the Catalog; override without Waiver fails; provenance checked without `.cache/` at runtime. | `Catalog.normalize_book/2`/`build_raw/2`/`normalize_build_result/1`/`membership/1` changes; `Layers.merge/2`; `Provenance.load/2`; source scans. |
| CANONCORE-06 | ADR 0020 records the bounded one-Book/two-Sections topology and later three-Book split; ADR 0012 records separate journey files and the token profile. | Exact amendment content and the `docs_drift_test` preservation constraint. |
| LOGCANON-01 | Brand canon checked in with provenance: terms, voice, tone, microcopy rules, binding rules, the Twin and tokens; imported entries `assumed`, agent mappings `proposal`; two OFL font subsets and licenses copied; no logo/photo/sound; name-not-cleared notice preserved. | Host canon file inventory, entry frontmatter examples, status rule, exact source hashes, asset inventory check. |
| SHOWCASE-01 | The operator dispatch board renders as a real host-owned presentational Screen with the source happy state/copy and `caseId`; 32 px rows, 13 px dense text, status words, mono ids, no page overflow at Canvas width. | Story/component declaration, CSS inventory, host test assertions, existing host-test pins to update, local measurement and `not-run` label. |
</phase_requirements>

## Standard Stack

### Core

No new dependencies are added. The canon and board are built from the existing stack.

| Library / module | Version | Purpose | Why Standard |
|------------------|---------|---------|--------------|
| Elixir stdlib `JSON` | Elixir 1.20.4 | Decode `tokens.json`, `scheme.json`, `waivers.json`, `provenance.json` | `jason` is banned (ADR 0018); stdlib `JSON` is the project rule. |
| Elixir stdlib `Date`, `Path`, `File`, `String`, `Enum`, `Map` | 1.20.4 | Date validation, path safety, bounded reads, parsing | No dependency; `Path.safe_relative/2` rejects absolute and `..` paths (verified on 1.20.4). |
| `:crypto.hash(:sha256, bytes)` | OTP 29 | Provenance and membership digests | Stdlib; already used by `Catalog.module_digest/1` and `bin/verify_logistify_source`. |
| `Fablebook.Bundle.JSON.encode/1` | existing | Canonical sorted-key bytes for `$extensions` | Reuse the bundle encoder; do not add a second encoder. |
| `StreamData` | `~> 1.4` (existing test dep) | Property tests for the parser, tokens and contrast | Already in `mix.exs`; the tokenizer test is the precedent. |
| `lazy_html` | `~> 0.1.16` (existing test dep) | HTML oracle only; **not** a canon parser | ADR 0030; the canon parser is own code, no HTML/YAML parser. |

### Supporting

| Library / module | Version | Purpose | When to Use |
|------------------|---------|---------|-------------|
| `Fablebook.Test.HTMLGenerators` pattern | existing | Reference for `Fablebook.Test.CanonGenerators` | Copy the structure: independent generator + reference encoder + hostile table + source scan. |
| `Fablebook.HTML.Tokenizer` pattern | existing | Reference for bounded hostile-input tests and mutant names | The parser test should mirror its `@rejections` table and line-count/source scan. |
| `Phoenix.Component` `attr`/`~H` | LiveView 1.2.13 | Board component and private function components | Host-owned presentational component; no LiveView bindings. |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Own strict frontmatter parser | `yaml_elixir` / `yamerl` | Banned by ADR 0018; adds dependencies and YAML 1.1 semantics. |
| Own token reader | A DTCG library | No dependency budget; the source is a small profile with object colors and contrast annotations. |
| `Fablebook.Bundle.JSON` for canonical bytes | `JSON.encode!` or a new canonical encoder | `Bundle.JSON` already sorts keys recursively and terminates with a newline; a second encoder risks drift. |
| Stdlib `JSON` | `Jason` | Banned; Phoenix/LiveView treat it as optional. |
| `Path.safe_relative/2` + `File.lstat` | `File.realpath/1` | `File.realpath/1` does **not** exist in Elixir 1.20.4 (verified); `safe_relative` + an lstat walk is the available primitive. |

**Installation:** none.

**Version verification:** no new package is installed. The existing root `mix.exs` pins `stream_data ~> 1.4`, `lazy_html ~> 0.1.16`, `phoenix_live_view >= 1.2.9 and < 2.0.0`, and `elixir ~> 1.18`; the installed toolchain is Elixir 1.20.4 / OTP 29 (verified with `elixir --version`).

## Package Legitimacy Audit

No external packages are installed in this phase. The parser, token reader, scheme reader, contrast math and board are own code using the standard library and existing dependencies. The Package Legitimacy Gate is **not applicable**; no `[ASSUMED]` package names are introduced.

## Architecture Patterns

### System Architecture Diagram

```
Book declaration
  canon: [brand: "design/brand", product: "design/product"]
        |
        v
Fablebook.Catalog.build(book_module)
  normalize_book/2  -> validates canon declaration shape (relative, no .., no NUL)
  Canon.load/1      -> THE single filesystem boundary
       |-- read brand/**/*.md  -> Frontmatter.parse/2 -> Entry.from_frontmatter/2
       |-- read product/**/*.md -> same
       |-- read brand/tokens/*.tokens.json -> Tokens.load/2
       |-- read brand/tokens/scheme.json  -> Scheme.load/2
       |-- Contrast.check/1 (eight declared pairs)
       |-- Provenance.load/2 + verify/2 (checked-in files only)
       `-- Layers.merge/2 (product wins; waivers required)
        |
        v
catalog %{book, stories, components, canon: %Fablebook.Canon{} | nil}
        |
        v
Fablebook.BookLive (assigns catalog)
  sidebar: stories/scenarios sorted by module name
  Canvas: iframe through the host pipeline and root layout
        |
        v
OperatorHost.Book.DispatchBoard (Story, module sorts first)
  Scenario dispatch_board -> %{attrs: %{rows, selected_ids, scheme, case_id}}
        |
        v
OperatorHost.Components.DispatchBoard.board/1
  .lx-board (container: lx-board / inline-size)
  top bar | rail | main | table | rows | chips | bulk bar | notice
        |
        v
hosts/operator/priv/static/assets/app.css (--lx-* role properties)
hosts/operator/priv/static/assets/fonts/*.woff2 (served by Plug.Static)
```

### Recommended Project Structure

```
lib/fablebook/canon/
├── canon.ex          # %Fablebook.Canon{} + load/1 (single filesystem boundary)
├── frontmatter.ex    # strict line-oriented parser (target <= 500 lines)
├── entry.ex          # %Entry{} + from_frontmatter/2 + required fields/kinds
├── tokens.ex         # DTCG profile, color normalization, aliases, canonical bytes
├── scheme.ex         # fablebook-scheme/v1 role manifest
├── contrast.ex       # WCAG 2.2 relative luminance + eight declared pairs
├── provenance.ex     # fablebook-canon-provenance/v1 + per-file hashes
└── layers.ex         # brand -> product merge + waiver rules

test/fablebook/canon/
├── frontmatter_test.exs
├── entry_test.exs
├── tokens_test.exs
├── scheme_test.exs
├── contrast_test.exs
├── provenance_test.exs
├── layers_test.exs
├── catalog_integration_test.exs
└── adr_amendments_test.exs

test/support/fablebook/
├── canon_generators.ex   # independent generator + reference encoder
└── canon_fixtures.ex     # fixture Book with a checked-in canon

test/fixtures/canon/
├── brand/{glossary,voice,rules,twins,tokens}/
├── product/{personas,jobs,sections,journeys}/
└── provenance.json

hosts/operator/design/
├── brand/{glossary,voice,tone,rules,twins,tokens}/
├── product/{personas,jobs,sections,journeys,rules}/
├── product/waivers.json
└── provenance.json

hosts/operator/storybook/
├── operator_book.ex      # Book canon: + dispatch_board component declaration
└── dispatch_board.ex     # OperatorHost.Components.DispatchBoard + OperatorHost.Book.DispatchBoard

hosts/operator/priv/static/assets/
├── app.css               # board CSS appended after .operator-preview
└── fonts/                # two .woff2 + two OFL texts
```

### Pattern 1: Strict frontmatter as a line-oriented state machine

**What:** Parse only the documented subset. The parser is a pure function over the file bytes plus
the file path. It returns a map with string keys, a `key_lines` map for error positions, the body
and the body line. It never creates atoms and never raises for malformed input.

**When to use:** Every canon Markdown file, and the fixture/property tests.

**Example (shape, not final code):**

```elixir
# lib/fablebook/canon/frontmatter.ex
@spec parse(binary(), String.t()) ::
        {:ok, %{data: map(), key_lines: map(), body: binary(), body_line: pos_integer()}}
        | {:error, Fablebook.Error.t()}
def parse(bytes, file) when is_binary(bytes) and is_binary(file) do
  with :ok <- valid_utf8(bytes),
       :ok <- within_total_cap(bytes),
       {:ok, front, body, body_line} <- split_delimiters(bytes, file),
       :ok <- within_frontmatter_cap(front, file),
       :ok <- within_body_cap(body, file),
       {:ok, lines} <- lex_lines(front, file),
       {:ok, data, key_lines} <- parse_block(lines, 0, file, []) do
    {:ok, %{data: data, key_lines: key_lines, body: body, body_line: body_line}}
  end
end
```

### Pattern 2: Token reader normalizes but preserves the raw tree

**What:** Traverse the decoded JSON tree. A node with `$value` is a token; otherwise it is a group.
Inherit `$type`/`$description`/`$extensions` from groups. Normalize color/dimension/duration/
typography values in memory. Keep the raw tree for canonical bytes and `$extensions` round-trip.

**When to use:** `brand/tokens/*.tokens.json` and any product token override.

**Example (color normalization):**

```elixir
defp normalize_color(%{"colorSpace" => "srgb", "components" => [r, g, b]} = value) do
  with true <- Enum.all?([r, g, b], &is_number/1 and &1 >= 0 and &1 <= 1),
       hex = hex_from_components([r, g, b]),
       :ok <- verify_hex(value["hex"], hex),
       alpha = value["alpha"] do
    {:ok,
     %{
       color_space: "srgb",
       components: [r, g, b],
       alpha: alpha,
       hex: hex,
       css: if(is_nil(alpha) or alpha == 1, do: hex, else: rgba([r, g, b], alpha))
     }}
  else
    _ -> {:error, :invalid_color}
  end
end
```

### Pattern 3: Catalog integration is additive and error-preserving

**What:** Normalize the `canon:` option in `normalize_book/2`; load it in `build_raw/2`; pass
`%Fablebook.Error{}` through `normalize_build_result/1`; add canon digests to `membership/1`.
Do not add a telemetry key to `stop_metadata/3`.

**When to use:** The Catalog build and reload paths only.

**Example:**

```elixir
defp build_raw(book_module, reader) do
  with {:ok, declaration} <- book_declaration(book_module),
       {:ok, book} <- normalize_book(declaration, book_module),
       {:ok, canon} <- load_canon(book.canon),
       {:ok, modules} <- story_modules(book, book_module),
       {:ok, stories} <- build_stories(modules, book),
       :ok <- ensure_unique_ids(stories),
       {:ok, components} <- build_components(book.components, stories, reader) do
    {:ok, %{book: book, pages: book.pages, stories: stories, components: components, canon: canon}}
  end
end

defp normalize_build_result({:error, %Error{} = error}), do: {:error, error}
```

### Pattern 4: One board component, one Story, no behavior

**What:** `OperatorHost.Components.DispatchBoard.board/1` renders a static presentational Screen.
The Story passes literal attrs. The component emits only `class` and `data-*`; buttons are inert
`type="button"`; rows carry `aria-selected`.

**When to use:** Phase 27's happy state and Phase 28's additional Scenarios.

**Example (Story):**

```elixir
defmodule OperatorHost.Book.DispatchBoard do
  use Fablebook.Story,
    subject: &OperatorHost.Components.DispatchBoard.board/1,
    tier: :screen

  @scenario title: "The dispatch board",
            desc: "Five shipments on one aligned board in light, two rows selected and the bulk bar raised.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            group: "Board",
            state: :happy,
            tags: ["case-console-board"]
  def dispatch_board do
    %{attrs: %{rows: rows(), selected_ids: ["LGX-0417-DE", "LGX-0421-DE"], scheme: "light", case_id: "case-console-board"}}
  end

  defp rows, do: [ ... five literal source rows ... ]
end
```

### Anti-Patterns to Avoid

- **Expanding the frontmatter subset to fit one entry:** if a real canon need falls outside the
  subset, record it and amend ADR 0012; do not silently add flow maps, anchors or multi-line scalars.
- **Reading `.cache/` at runtime:** `Canon.load/1` must read only the checked-in canon roots and
  `provenance.json`; `.cache/` belongs only to `bin/verify_canon --check-source`.
- **Adding a `canon` key to `stop_metadata/3`:** the reload test pins the exact stop-metadata keys;
  a canon edit is detected through `membership/1`, not telemetry.
- **Putting board CSS before `.operator-preview`:** the existing catalog CSS test slices everything
  before `.operator-preview {` and applies the catalog type/spacing whitelist; board CSS would fail it.
- **Using `--fb-*` or the Signal hex on the board:** `--fb-*` is Fablebook chrome; Signal is artwork
  only and must appear zero times in the board CSS/markup.
- **Copying the logo/photo/sound assets:** only the two `.woff2` subsets and both OFL texts are copied.
- **Using `File.realpath/1`:** it does not exist in Elixir 1.20.4; use `Path.safe_relative/2` plus a
  component-wise `File.lstat` symlink walk.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Canonical sorted-key JSON bytes | A second JSON encoder | `Fablebook.Bundle.JSON.encode/1` | It already sorts keys recursively and ends with a newline; a second encoder would drift. |
| JSON decoding | A JSON parser | Stdlib `JSON.decode/1` | `jason` is banned; stdlib `JSON` is the project rule. |
| Path traversal / `..` rejection | Custom string splitting | `Path.safe_relative/2` | Verified to reject absolute and `..`, normalize `.`, on Elixir 1.20.4. |
| Date validation | Regex-only date check | `Date.from_iso8601/1` after the quoted-date check | Catches invalid calendar dates (e.g. `2026-02-30`). |
| SHA-256 | A hash implementation | `:crypto.hash(:sha256, bytes)` | Stdlib; already used by `Catalog` and `bin/verify_logistify_source`. |
| WCAG contrast math | A library | The 10-line WCAG 2.2 formula | The project already has the formula in `operator_host_test.exs`; keep one implementation in `Canon.Contrast`. |
| HTML parsing for the bundle/glossary | A new parser | `Fablebook.HTML.Tokenizer` + `lazy_html` oracle | Already vendored and property-tested (ADR 0030). |
| Property-test generators | Ad-hoc random data | `StreamData` + a `CanonGenerators` module | Existing pattern (`HTMLGenerators`); shrinking and caps are built in. |
| Canon error rendering | Parsing the message string | `%Fablebook.Error{details: %{file, line, key, value, fix}}` | The error contract is structured; `bin/verify_canon` renders the fields. |

**Key insight:** The only genuinely new algorithms are the strict line parser and the DTCG profile.
Everything else is composition of existing project primitives; adding a dependency would violate the
flat-dependency rule and ADR 0018.

## Common Pitfalls

### Pitfall 1: The parser crosses ADR 0012's 500-line reversal trigger

**What goes wrong:** A line-oriented parser with comments, quoting, block maps, block lists,
lists of maps, scalar decoding, caps and error positions grows past 500 lines.
**Why it happens:** Each construct is small, but the error/position handling multiplies clauses.
**How to avoid:** Keep one `Frontmatter` module with small private helpers; target 350–450 lines;
add a source-line guard in the parser test (strip comments/blank lines, assert <= 500). If it
exceeds 500, stop and propose an ADR 0012 amendment rather than silently continuing.
**Warning signs:** The parser file grows past ~400 lines before the hostile table; helper functions
for flow maps or block scalars appear.

### Pitfall 2: The parser silently accepts a construct outside the subset

**What goes wrong:** A plain scalar containing `: ` becomes a nested map; a YAML 1.1 `yes` becomes
a boolean; an unquoted date becomes a string; a 3-space indent is accepted.
**Why it happens:** The scalar decoder and the line classifier share assumptions.
**How to avoid:** Lock the boundary with the `@rejections` table and property tests; every rejected
case asserts the exact `details` fields and a nonempty `fix`. Reject unknown constructs rather than
guessing.
**Warning signs:** A canon entry loads with a value type the author did not intend; a test fixture
needs a new construct.

### Pitfall 3: `Catalog.normalize_build_result/1` swallows `:canon_invalid`

**What goes wrong:** `Canon.load/1` returns `{:error, %Error{type: :canon_invalid}}`; the catch-all
clause at `catalog.ex:189` wraps it as `:invalid_scenario`, losing `file`/`line`/`key`/`value`/`fix`.
**Why it happens:** The catch-all was written for atom reasons, not `%Error{}` values.
**How to avoid:** Add `defp normalize_build_result({:error, %Error{} = error}), do: {:error, error}`
before the catch-all. Test a malformed canon file through `Catalog.build/1` and assert the exact
`:canon_invalid` details.
**Warning signs:** The catalog error is `:invalid_scenario` for a canon problem.

### Pitfall 4: The canon root is ambiguous between repo root and host root

**What goes wrong:** `Canon.load/1` resolves `design/brand` against `File.cwd!()`. Root tests run
from the repo root; host tests and `bin/verify_operator_host_prod` run from `hosts/operator`.
A root test that builds `OperatorHost.Book` would look for `repo_root/design`, not
`hosts/operator/design`.
**Why it happens:** The Book's `path:` is a route, not a filesystem root; the host root is implicit.
**How to avoid:** Use `File.cwd!()` as the root; keep all `OperatorHost.Book` builds in the host
suite; add a clear `:canon_invalid` `fix` when the canon root is missing. Root canon tests use a
checked-in fixture under `test/fixtures/canon/` relative to the repo root, not the operator Book.
**Warning signs:** A root test builds `OperatorHost.Book`; a canon path resolves to the repo root.

### Pitfall 5: The board Story changes the opening Canvas and breaks exact host pins

**What goes wrong:** `OperatorHost.Book.DispatchBoard` sorts before `DispatcherRecovery`, so the
default catalog route selects `dispatch_board/dispatch_board`. Existing tests pin the old default:
`operator_host_test.exs:108` (`aria-label="Scenarios in Dispatcher recovery"`), `:116` and `:553`
(`src="#{@scenario}"`), `catalog_ui_test.exs:293` and `:379` (`src=.../dispatcher_recovery/failed_shipment`),
and `catalog_ui_test.exs:286/289` (`scenario-option-group Exceptions` in the main view).
**Why it happens:** The first Story/Scenario is the default Canvas; the tests encode the old order.
**How to avoid:** Update those pins deliberately in the same PR as the board, and keep the explicit
`?scenario=failed_shipment` routes unchanged. `bin/verify_operator_host_prod:59` pins the exact ID
list; update it to `dispatch_board/dispatch_board,...`.
**Warning signs:** The catalog tests fail on the `aria-label`, `src`, or `scenario-option-group`.

### Pitfall 6: Board CSS is scanned by the existing catalog CSS test

**What goes wrong:** `operator_host_test.exs:287-292` slices `catalog_css` as everything before
`.operator-preview {` and asserts sizes are in `["13px","14px","16px","20px","24px"]`, weights in
`["400","600"]`, and spacing is multiples of 4 with no 2/6/10px. Board CSS uses 12px/22px/28px and
700, so placing it before `.operator-preview` fails.
**Why it happens:** The test assumes the catalog CSS precedes the legacy operator preview.
**How to avoid:** Append board CSS after `.operator-preview {` (and after the existing media
queries). Put the new `@font-face` rules near the existing one; the test removes `@font-face` blocks
before scanning. Use `@container` for board responsiveness, not `@media (max-width: 767px)`.
**Warning signs:** The catalog chrome test reports a 12px/22px/28px or 700 weight violation.

### Pitfall 7: The runtime reads `.cache/` or writes the pinned source

**What goes wrong:** The loader reads the token file from `.cache/brand_sources/logistify-brand`
instead of the checked-in copy, or a test/reader writes the source file.
**Why it happens:** The source is convenient and already present locally.
**How to avoid:** `Canon.load/1` reads only the checked-in canon roots and `provenance.json`;
`bin/verify_canon --check-source` is the only `.cache/` reader. Add a source scan over
`lib/fablebook/canon/**` for `.cache`, `brand_sources`, `File.write`, `File.rm`, `File.cp`,
`File.mkdir`, `File.rename`. The host canon test hashes the checked-in token file against provenance.
**Warning signs:** A `lib/` reference to `.cache`; the token file's hash changes after a test run.

### Pitfall 8: Contrast math uses the wrong transfer function or ignores the source values

**What goes wrong:** The recomputed ratios drift from the source's stated values, or the module
uses the 2.2 gamma instead of the sRGB piecewise curve.
**Why it happens:** WCAG 2.2 relative luminance is easy to misremember.
**How to avoid:** Use the exact formula; test black/white = 21:1, same color = 1:1, and the 16 source
pairs. The source values and the recomputation match within 0.005 (verified below); the 0.05
tolerance is comfortable. The eight minimums are a documented module attribute from the UI-SPEC.
**Warning signs:** A pair is off by more than 0.05; the hero pair uses the wrong colors (it is
`#C23B10` light / `#FF6A3D` dark, not Ink/Fog).

### Pitfall 9: The scheme manifest role paths do not resolve

**What goes wrong:** A role maps to a missing token path, a token of the wrong type, or a role exists
in `light` but not `dark`.
**Why it happens:** The manifest is authored by hand; the UI-SPEC's role table is easy to transcribe
incompletely.
**How to avoid:** `Scheme.load/2` validates the schema, default, both schemes, the same role keys,
every path, and the token type per group. A host test asserts both schemes resolve. Map the neutral
chip to `color.status.in-transit.chip-*`, not `color.secondary.mist` (mist is `#9AA5B3`, not
`#E6EAEF`).
**Warning signs:** A missing-role error; the dark scheme has fewer keys than light.

### Pitfall 10: The board copies the source's `deliveryWindow` or "corrects" the window text

**What goes wrong:** The window column uses `deliveryWindow` for `LGX-0421-DE`, changing the text.
**Why it happens:** The source has both `window` and `deliveryWindow`; the prose/drawing uses `window`.
**How to avoid:** Copy the UI-SPEC's five literal rows verbatim. Add a host test that asserts the
exact strings. Do not "fix" `Today, 15:00 to 17:00 CET` for `LGX-0421-DE`.
**Warning signs:** A row's window differs from the UI-SPEC table.

### Pitfall 11: The name-not-cleared notice is dropped from the board

**What goes wrong:** The UI-SPEC's "Board Anatomy" does not list a notice row, so the board omits it;
the context requires the board to keep it.
**Why it happens:** The UI-SPEC and CONTEXT.md are slightly out of sync.
**How to avoid:** Follow the locked context: include the notice in the board or the Canvas page using
an existing dense-text/secondary role, no new type size. Assert it in the host test. Flag the
UI-SPEC gap for Phase 28/29.
**Warning signs:** The Canvas body lacks "not cleared for real-world use".

### Pitfall 12: The board's inline-style guard is assumed but not present

**What goes wrong:** The UI-SPEC says the existing `style_attr_test` applies to the board module, but
that test scans only `lib/**` and `assets/js/**`; the board module is in `hosts/operator/storybook/`.
**Why it happens:** The contract's wording generalizes the library test.
**How to avoid:** Add a host test that scans the board module source and the rendered `.lx-board`
fragment for `style=`, `style:`, `:style`, and `phx-*`. Keep `style_attr_test` unchanged.
**Warning signs:** A `style=` attribute appears in the board and no test catches it.

## Runtime State Inventory

Not a rename/refactor/migration phase. Phase 27 adds new library modules, new host canon data, a new
host Story/component, new fonts and new CSS. It does not rename a stored string, a live service
config, an OS-registered name, a secret/env var name, or an installed package. No runtime state
inventory is required.

The only stateful interactions are reads: `Canon.load/1` reads the checked-in canon files at catalog
build; `bin/verify_canon --check-source` optionally reads `.cache/brand_sources/logistify-brand`.
No runtime process, ETS table, `:persistent_term`, or `.cache/` path is created.

## Code Examples

### Frontmatter error details (the contract `bin/verify_canon` renders)

```elixir
%Fablebook.Error{
  type: :canon_invalid,
  message: "Canon frontmatter is invalid",
  details: %{
    file: "design/brand/glossary/shipment.md",
    line: 7,
    key: "reviewed",
    value: "2026-12-20",
    fix: "Quote the date: reviewed: \"2026-12-20\""
  }
}
```

### WCAG 2.2 relative luminance and ratio

```elixir
# Source: WCAG 2.2, relative luminance definition
def relative_luminance(%{components: [r, g, b]}) do
  0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b)
end

defp channel(c) when c <= 0.04045, do: c / 12.92
defp channel(c), do: :math.pow((c + 0.055) / 1.055, 2.4)

def ratio(a, b) do
  {hi, lo} = Enum.min_max([relative_luminance(a), relative_luminance(b)])
  (hi + 0.05) / (lo + 0.05)
end
```

### Catalog membership with canon digests

```elixir
def membership(book_module) when is_atom(book_module) do
  with {:ok, declaration} <- book_declaration(book_module),
       {:ok, book} <- normalize_book(declaration, book_module),
       {:ok, canon} <- load_canon(book.canon),
       {:ok, modules} <- story_modules(book, book_module) do
    with {:ok, module_digests} <- membership_for([book_module | modules]) do
      {:ok, Map.merge(module_digests, canon_digests(canon))}
    end
  end
end

defp canon_digests(nil), do: %{}
defp canon_digests(%Fablebook.Canon{digests: digests}) do
  Map.new(digests, fn {path, digest} -> {"canon:" <> path, digest} end)
end
```

### Board root and container query

```css
/* Append after .operator-preview in hosts/operator/priv/static/assets/app.css */
@font-face {
  font-family: "Archivo";
  src: url("/assets/fonts/Archivo-normal-400-700.woff2") format("woff2");
  font-weight: 400 700;
  font-stretch: 62% 125%;
  font-style: normal;
  font-display: swap;
}

.lx-board {
  --lx-paper: #F4F6F8;
  --lx-panel: #FFFFFF;
  /* ... all light roles ... */
  container: lx-board / inline-size;
  border: 1px solid var(--lx-hairline);
  border-radius: 4px;
  overflow: hidden;
  background: var(--lx-paper);
  font-family: "Archivo", system-ui, sans-serif;
  font-size: 13px;
  line-height: 1.4;
}

.lx-board[data-scheme="dark"] {
  --lx-paper: #0E1217;
  /* ... all dark roles, inert in Phase 27 ... */
}

@container lx-board (min-width: 900px) {
  .lx-row { grid-template-columns: 20px 88px 112px minmax(0, 1fr) 88px minmax(0, 1.3fr) 64px; }
  .lx-rail { display: block; }
}

@container lx-board (min-width: 560px) {
  .lx-row { grid-template-columns: 20px 80px minmax(0, 1fr) 64px; }
  .lx-rail { display: block; }
}

@container lx-board (max-width: 559.99px) {
  .lx-rail { display: none; }
}
```

### Host test: extract the board fragment and assert no inline style/phx/signal

```elixir
[board] = Regex.run(~r/<div class="lx-board".*?<\/div>\s*<\/div>/s, body)
refute board =~ "style="
refute board =~ "phx-"
refute board =~ ~r/#F0501E/i
refute board =~ ~r/#FF6A3D/i
assert board =~ ~s(data-case-id="case-console-board")
assert board =~ ~s(data-scheme="light")
assert length(Regex.scan(~r/aria-selected="true"/, board)) == 2
assert length(Regex.scan(~r/aria-selected="false"/, board)) == 3
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| DTCG color `$value` as a hex string | Object `$value` with `colorSpace`, `components`, optional `alpha`/`hex` | DTCG 2025.10 | The token reader must normalize object colors; the pinned source uses the object form. |
| `resolver.json` | `*.resolver.json` | DTCG 2025.10 | The pinned source has no resolver; the scheme manifest is the Phase 27 path. |
| YAML 1.1 booleans (`yes`/`no`) | Strict `true`/`false` | Project rule (ADR 0012) | The parser rejects YAML 1.1 booleans. |
| Hand-rolled canonical JSON | Stdlib `JSON` + `Bundle.JSON` sorted-key encoder | Project rule (ADR 0018/0009) | Reuse the bundle encoder; no `jason`. |
| `File.realpath/1` for symlink checks | `Path.safe_relative/2` + `File.lstat` walk | Elixir 1.20.4 (verified `File.realpath/1` absent) | Use the available primitive. |

**Deprecated/outdated:**
- ADR 0012's 2026-10-28 "Journeys declared inside job files" amendment: superseded by separate
  `product/journeys/<id>.md` files.
- ADR 0012's `resolver.json` name: use `*.resolver.json`; the strict resolver is deferred.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | The structured `:canon_invalid` error plus `bin/verify_canon` is enough for Phase 27; a UI catalog error panel is optional. | Summary / Open Questions | The owner expects the UI catalog to render the fix; extra UI work and a UI-SPEC gap. |
| A2 | "A DTCG resolver wins when one exists" means fail closed when a resolver is present, because strict resolver support is deferred. | Scheme / Open Questions | A resolver fixture would need real parsing, expanding the phase. |
| A3 | A `journey` entry is authored in Phase 27 to satisfy CANONCORE-01, with resolution/enforcement in Phase 31. | Canon data / Open Questions | Scope creep or a missing required kind. |
| A4 | The scheme manifest's `type` roles map to composite typography tokens; the board CSS uses the UI-SPEC's exact values and Phase 29 reconciles the known differences. | Scheme / Open Questions | Phase 29's conformance check may flag 600 vs 700, 18px vs 1.4, 14px vs 1.2. |
| A5 | A local browser is available for the one local overflow/geometry measurement; otherwise it is `not-run`. | Verification | No local visual evidence; structural invariants remain. |
| A6 | The new canon-source contract test lands in a separate test-only PR after the implementation, because the phase context says so; ADR 0021 allows an `A` guard in the implementation PR but the phase rule is stricter. | Contract tests | PR sequencing/review friction. |
| A7 | The canon root is `File.cwd!()`; root tests do not build `OperatorHost.Book`. | Catalog / Pitfall 4 | A root test resolves `design/` at the repo root and fails. |
| A8 | The board includes the name-not-cleared notice despite the UI-SPEC's anatomy not listing it. | Board / Pitfall 11 | A visual-contract conflict; the locked context wins. |
| A9 | The UI-SPEC's five literal rows and window text are the contract; `deliveryWindow` is not used. | Board | A "corrected" row drifts from the source case. |
| A10 | The 16 contrast annotations are the only source deviation the profile allows. | Tokens | A second deviation needs an ADR amendment. |
| A11 | The brand canon has zero `confirmed` entries; imported recommendations are `assumed`, agent mappings `proposal`. | Canon data | A blanket `confirmed` status would misrepresent owner review. |
| A12 | The board's 12px label and 13px dense text are the UI-SPEC's values, not the source drawing's 11/12px. | Board | A visual regression against the approved contract. |
| A13 | The exact JSON shapes of `scheme.json`, `waivers.json` and `provenance.json` are authored design choices: `fablebook-scheme/v1` with `schemes.<scheme>.<group>.<role> = token.path`; `fablebook-canon-waivers/v1` with `tokens: [{path, reason}]`; `fablebook-canon-provenance/v1` with `source`, `files`, `entries`, `notices`. The context fixes the schemas and fields, not the key layout. | Tokens / Layering / Provenance | A different layout needs the loader and tests to match; the plan should pin one shape early. |

**If this table is empty:** Not applicable; the items above need confirmation or deliberate acceptance
during planning/discussion.

## Open Questions

1. **Does Phase 27 need a UI catalog error panel for `:canon_invalid`?**
   - What we know: The context says the structured error lets "the UI catalog and `bin/verify_canon`
     render the fix"; `BookLive.load_initial_catalog/1` currently ignores catalog errors.
   - What's unclear: Whether "can render" is a Phase 27 deliverable or a Phase 28/29 follow-up.
   - Recommendation: Implement the structured error and `bin/verify_canon` rendering now; add a
     minimal `BookLive` error panel only if it fits Plan 5, and do not invent a new visual system.
   - **Resolved (Phase 27 revision, 2026-12-20):** No `BookLive` error panel in Phase 27; the
     structured `:canon_invalid` error and `bin/verify_canon` rendering are the deliverable.

2. **What does "a DTCG resolver wins when one exists" require in Phase 27?**
   - What we know: The pinned source has no resolver; "strict DTCG resolver" is explicitly deferred.
   - What's unclear: Whether a present resolver should be parsed minimally or rejected.
   - Recommendation: Fail closed with a clear `:canon_invalid` `fix` ("Strict DTCG resolver support is
     deferred; use scheme.json"), so a resolver is never silently ignored.
   - **Resolved (Phase 27 revision, 2026-12-20):** Fail closed on a present resolver, with that
     exact fix text; the scheme manifest is the only role source.

3. **Should the recovery `journey` entry be authored in Phase 27?**
   - What we know: CANONCORE-01 requires a `journey` entry to load; Phase 31 owns the Journey.
   - What's unclear: Whether a minimal placeholder or the real five-step entry is expected.
   - Recommendation: Author the real recovery journey entry now (five story-qualified steps) as canon
     data; Phase 31 adds resolution and enforcement. It satisfies CANONCORE-01 without a consumer.
   - **Resolved (Phase 27 revision, 2026-12-20):** Author the real five-step recovery journey entry;
     no placeholder and no consumer in Phase 27.

4. **How should the scheme manifest reconcile the UI-SPEC's type values with the source tokens?**
   - What we know: The source `typography.heading` is 28px/700/1.2; the UI-SPEC uses 28px/600/34px.
     The source `dense-text` line-height is 1.4; the UI-SPEC uses 18px. The label line-height is 1.2;
     the UI-SPEC uses 14px.
   - What's unclear: Whether the scheme manifest should encode the contract values as product
     overrides/waivers or whether Phase 29's conformance check exempts the documented differences.
   - Recommendation: Map roles to the source tokens now; record the differences in the ADR/UI-SPEC;
     Phase 29 owns the conformance reconciliation. Do not add product token overrides in Phase 27.
   - **Resolved (Phase 27 revision, 2026-12-20):** Override the research recommendation: the product
     canon carries a `typography.heading` token override (28px, weight 600, line height 34px) with a
     matching `product/waivers.json` entry, and the source values are recorded as the difference.

5. **Where does the board's name-not-cleared notice live?**
   - What we know: The context says the board keeps it; the UI-SPEC's "Board Anatomy" omits it.
   - What's unclear: Whether it belongs inside `.lx-board` or on the Canvas page.
   - Recommendation: Put a quiet footer inside the board using the existing dense-text/secondary role,
     with the exact existing copy; assert it in the host test.
   - **Resolved (Phase 27 revision, 2026-12-20):** The board renders the notice footer
     (`<footer class="illustrative-notice" role="contentinfo">`) with the existing host copy, per the
     locked CONTEXT decision and the updated UI-SPEC Board Anatomy; the host test asserts it.

6. **Is a local browser available for the one local measurement?**
   - What we know: The UI-SPEC requires a local browser measurement for overflow/geometry; hosted
     geometry is Phase 29.
   - What's unclear: Whether this environment has a compatible browser.
   - Recommendation: Attempt the local measurement; if no browser, record `not-run` with the reason
     and rely on the structural invariants. Never claim a browser pass.
   - **Resolved (Phase 27 revision, 2026-12-20):** Attempt one local browser measurement; otherwise
     record `not-run` with the reason. No browser pass is claimed.

7. **What is the exact contract-test PR order?**
   - What we know: ADR 0021 allows an added guard (`A`) in the implementation PR; the phase context
     says a new canon-source contract test lands in its own PR.
   - What's unclear: Whether the guard PR is before (with a skip) or after the implementation.
   - Recommendation: Implement first without touching `test/contract/**`/`test/planning/**`, then add
     the new canon-source contract test in a test-only PR against the now-existing files.
   - **Resolved (Phase 27 revision, 2026-12-20):** Implementation first; the canon-source guard lands
     in its own test-only commit and PR after the implementation head exists.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir | Everything | ✓ | 1.20.4 | — |
| Erlang/OTP | Everything | ✓ | OTP 29 (erts-17.1.1) | — |
| Mix | Build/test | ✓ | 1.20.4 | — |
| `.cache/brand_sources/logistify-brand` | `bin/verify_canon --check-source`, source comparison | ✓ | commit `6189eb2` | `not-run` when absent/wrong commit |
| `git` | Source verification | ✓ | available | `not-run` for the source check |
| `openssl` | `bin/verify_operator_host_prod` secret key | ✓ (existing script dependency) | — | existing failure |
| Browser (local) | One local overflow/geometry measurement | not verified | — | Record `not-run`; structural invariants only |
| `mix fablebook.manifest` | Regenerate manifest fixtures | ✓ (host dev/test task) | — | `mix fablebook.manifest --check` fails until regenerated |

**Missing dependencies with no fallback:** none that block the phase.

**Missing dependencies with fallback:** the local browser measurement; fall back to the structural
CSS/markup invariants and record the browser measurement `not-run`.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit + StreamData 1.4 (root); ExUnit + PhoenixTest/LazyHTML (host) |
| Config file | Root `mix.exs` `elixirc_paths(:test)`; host `hosts/operator/mix.exs` `elixirc_paths(:test) = ["lib", "storybook"]` |
| Quick run command (root) | `mix test test/fablebook/canon --warnings-as-errors` |
| Quick run command (host) | `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs test/canon_test.exs --warnings-as-errors` |
| Full suite command (root) | `mix ci` |
| Full suite command (host) | `bin/verify_operator_host` |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| CANONCORE-01 | Each kind loads; malformed file gives file/line/key/value/fix; property + hostile pass; no YAML dep | unit/property | `mix test test/fablebook/canon/frontmatter_test.exs test/fablebook/canon/entry_test.exs --warnings-as-errors` | ❌ Wave 0 |
| CANONCORE-02 | Tokens load with the profile; color objects; `$extensions` round-trip; source unchanged; eight pairs | unit/property | `mix test test/fablebook/canon/{tokens,scheme,contrast}_test.exs --warnings-as-errors` | ❌ Wave 0 |
| CANONCORE-03 | `canon:` on the Book; resolved canon on Catalog; override waiver; provenance without `.cache/` | unit/integration | `mix test test/fablebook/canon/{layers,provenance,catalog_integration}_test.exs --warnings-as-errors` | ❌ Wave 0 |
| CANONCORE-06 | ADR 0012/0020 amendments | docs/source scan | `mix test test/fablebook/canon/adr_amendments_test.exs --warnings-as-errors` | ❌ Wave 0 |
| LOGCANON-01 | Brand canon data, statuses, fonts/licenses, no logo/photo/sound, notice | integration | `cd hosts/operator && MIX_ENV=test mix test test/canon_test.exs --warnings-as-errors` | ❌ Wave 0 |
| SHOWCASE-01 | Board renders happy state/copy/caseId/geometry invariants; opening Canvas | integration + structural CSS | `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs --warnings-as-errors` | ❌ Wave 0 |
| SHOWCASE-01 | Existing host behavior stays green | integration | `bin/verify_operator_host` | ✅ (update pins) |
| SHOWCASE-01 | Manifest and script pins | recorded output + script | `cd hosts/operator && MIX_ENV=dev mix fablebook.manifest --check`; `bin/verify_operator_host_prod` | ✅ (regenerate/update) |
| SHOWCASE-01 | Local overflow/geometry | local browser measurement | manual/local; record evidence | ❌ `not-run` until Phase 29 |

### Sampling Rate

- **Per task commit:** `mix test test/fablebook/canon --warnings-as-errors` for library tasks;
  `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs test/canon_test.exs --warnings-as-errors`
  for host tasks.
- **Per wave merge:** `mix ci` (root) and `bin/verify_operator_host` (host).
- **Phase gate:** root `mix ci`, host `bin/verify_operator_host`, `mix fablebook.manifest --check`,
  and a green exact-head hosted CI run before merge.

### Wave 0 Gaps

- [ ] `test/fablebook/canon/frontmatter_test.exs` — parser property + hostile table + 500-line guard.
- [ ] `test/fablebook/canon/entry_test.exs` — kinds, required fields, quoted date, id/basename.
- [ ] `test/fablebook/canon/tokens_test.exs` — color normalization, `$extensions`, aliases, canonical bytes.
- [ ] `test/fablebook/canon/scheme_test.exs` — schema, default, both schemes, every role resolves.
- [ ] `test/fablebook/canon/contrast_test.exs` — WCAG math + eight pairs + minimums.
- [ ] `test/fablebook/canon/provenance_test.exs` — schema, commit, hashes, paths, symlinks, no `.cache`.
- [ ] `test/fablebook/canon/layers_test.exs` — brand/product precedence, waivers, replacement, no deletion.
- [ ] `test/fablebook/canon/catalog_integration_test.exs` — `canon` key, `nil` for canon-less Books,
  membership digests, `:canon_invalid` pass-through.
- [ ] `test/support/fablebook/canon_generators.ex` — independent generator + reference encoder.
- [ ] `test/fixtures/canon/**` — checked-in fixture canon + fixture Book.
- [ ] `hosts/operator/test/canon_test.exs` — real host canon data, statuses, fonts, notice, source `not-run`.
- [ ] `hosts/operator/test/dispatch_board_test.exs` — catalog resolution, Canvas render, structural
  CSS, no style/phx/signal, contrast, fonts, notice.
- [ ] `bin/verify_canon` — scaffold with `--check-source`, `--check-canon`, `--self-test`.
- [ ] No framework install is needed; `stream_data` and `lazy_html` already exist.

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | Local dev/test canon; no auth surface. |
| V3 Session Management | no | No session state added. |
| V4 Access Control | no | The canon is host-owned; no cross-tenant access. |
| V5 Input Validation | yes | Strict frontmatter subset, caps, `Path.safe_relative/2`, `File.lstat` symlink walk, UTF-8/NUL rejection, duplicate-key rejection, JSON token profile. |
| V6 Cryptography | yes | SHA-256 via `:crypto.hash(:sha256, bytes)`; no hand-rolled crypto. |
| V12 Files and Resources | yes | Bounded reads, no writes, no `.cache/` at runtime, provenance hashes. |
| V14 Configuration | no | No new configuration. |

### Known Threat Patterns for this stack

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Path traversal (`../`, absolute, NUL) in `canon:` or provenance paths | Tampering / Elevation | `Path.safe_relative/2`; reject absolute, `..`, NUL; component-wise `File.lstat` symlink rejection. |
| Symlink escape from the canon root | Elevation | `File.lstat` every component; reject `:symlink`; require `:directory`/`:regular`. |
| Denial of service via huge/deep input | Denial of Service | 16 KiB frontmatter, 256 KiB body, 128 top-level keys, 1000 list items, depth 3, UTF-8 validation. |
| Atom exhaustion from input | Tampering | String keys only; no `String.to_atom`/`List.to_atom`/`binary_to_atom`; the existing `BannedCalls` check covers `lib/`. |
| YAML/JSON parser confusion (duplicate keys, flow maps, anchors) | Tampering | Strict line parser rejects the constructs; stdlib `JSON` for tokens; document that duplicate JSON keys collapse at decode. |
| HTML injection in board copy | Tampering | HEEx escapes by default; no `raw/1`; the board copy is literal data. |
| CSS injection via inline styles | Tampering | No `style=`/`style:`/`:style`; host test scans the board module and fragment. |
| CSP bypass / cross-origin asset | Elevation | No `bypass_csp`; fonts are same-origin `/assets/fonts/*`; the host CSP allows `font-src 'self' data:`. |
| Runtime `.cache/` read or source write | Tampering | `Canon.load/1` reads only checked-in files; source scans forbid `.cache`, `File.write`, `File.rm`, `File.cp`, `File.mkdir`, `File.rename`. |
| Contrast regression / Signal misuse | Information Disclosure | Recompute the eight declared pairs; host test asserts the four chip pairs >= 4.5; assert Signal hex zero times on the board. |

## Exact Source Facts (verified this session)

These are the values the plan will depend on. They were read from the pinned source and the project
files, not inferred.

### Pinned source identity and hashes

`brand_sources.lock.json` pins `logistify-brand` at tag `v1.0`, commit
`6189eb2f013496644ece948f287d69a6695c1156`. `git rev-parse HEAD` in
`.cache/brand_sources/logistify-brand` returns that commit.

| File | SHA-256 |
|------|---------|
| `tokens.json` (source) | `dd923fffd0ed104d664f3178d4beed106131c697d3c2601b54a7efdfa8b8a563` |
| `assets/fonts/web/Archivo-normal-400-700.woff2` | `4c98b9d490d1698ec95f2ff17a6c7d0e72691864c0c5d7bc2a2c161b45afe5ad` |
| `assets/fonts/web/RedHatMono-normal-400.woff2` | `9914ffa64379b1ff4d69d246db13d7d84acceed0872b3a29008ae55020a8ff75` |
| `assets/fonts/OFL-Archivo.txt` | `108b4e57c9c796d3d38d0428ca7ee39de47ad93187302718d9b2d8864b9b716b` |
| `assets/fonts/OFL-RedHatMono.txt` | `435fbfb7e66988b2a06686a4cb966faec733f35d8fe100a1601573c27f3e0bb8` |

The two `.woff2` byte sizes are 90,096 and 22,392, matching the UI-SPEC.

### Token file shape

- Root keys: `$description`, `color`, `font`, `typography`, `dimension`, `motion`.
- No group-level `$type` in the pinned file; every token leaf declares `$type`.
- No `$extensions`, no `$deprecated`, no aliases in the pinned file; these are synthetic-fixture
  coverage requirements.
- Color `$value` objects use `colorSpace: "srgb"`, `components` (3 floats), optional `alpha`,
  `hex`; the source's `hex` matches the components within 1/255.
- The 16 numeric `contrast` annotations live at
  `color.contrast-pairs.<pair>.<scheme>.contrast` and are the profile's only source deviation.

### Recomputed contrast pairs (all 16 match the source within 0.005)

| Pair | Light text / ground | Light stated | Dark text / ground | Dark stated | Minimum |
|------|--------------------|--------------|--------------------|-------------|---------|
| body | `#1B222C` / `#F4F6F8` | 14.78 | `#D5DBE3` / `#0E1217` | 13.49 | 4.5 |
| descriptor | `#566170` / `#F4F6F8` | 5.80 | `#9AA5B3` / `#0E1217` | 7.52 | 4.5 |
| caption | `#566170` / `#FFFFFF` | 6.29 | `#9AA5B3` / `#171D25` | 6.79 | 4.5 |
| application-copy | `#1B222C` / `#FFFFFF` | 16.01 | `#D5DBE3` / `#171D25` | 12.16 | 4.5 |
| hero | `#C23B10` / `#F4F6F8` | 4.94 | `#FF6A3D` / `#0E1217` | 6.60 | 3.0 |
| link | `#2D4F7C` / `#F4F6F8` | 7.69 | `#8FB4E8` / `#0E1217` | 8.82 | 4.5 |
| focus | `#2D4F7C` / `#F4F6F8` | 7.69 | `#8FB4E8` / `#0E1217` | 8.82 | 3.0 |
| artwork | `#F0501E` / `#F4F6F8` | 3.30 | `#FF6A3D` / `#0E1217` | 6.60 | 3.0 |

The board's four status chip pairs also match the UI-SPEC and exceed 4.5:1:
In transit 5.20/5.73, Delayed 5.01/7.52, Failed 5.64/6.69, Delivered 5.13/6.35.

### Scheme/role mapping (UI-SPEC table -> token paths)

| Role property | Light token | Dark token |
|---------------|-------------|------------|
| `--lx-paper` | `color.light.paper` | `color.dark.night` |
| `--lx-panel` | `color.light.card` | `color.dark.panel` |
| `--lx-ink` | `color.light.ink` | `color.dark.fog` |
| `--lx-secondary` | `color.secondary.slate` | `color.secondary.mist` |
| `--lx-steel` | `color.light.steel` | `color.dark.steel-light` |
| `--lx-focus` | `color.light.steel` | `color.dark.steel-light` |
| `--lx-hairline` | `color.light.hairline` | `color.dark.night-line` |
| `--lx-control-edge` | `color.secondary.control-edge` | `color.secondary.control-edge-night` |
| `--lx-bulk-surface` | `color.light.ink` | `color.dark.fog` |
| `--lx-bulk-text` | `color.light.paper` | `color.dark.night` |
| `--lx-status-failed-text` | `color.status.failed.text-light` | `color.status.failed.text-dark` |
| `--lx-status-failed-chip` | `color.status.failed.chip-light` | `color.status.failed.chip-dark` |
| `--lx-status-delayed-text` | `color.status.delayed.text-light` | `color.status.delayed.text-dark` |
| `--lx-status-delayed-chip` | `color.status.delayed.chip-light` | `color.status.delayed.chip-dark` |
| `--lx-status-delivered-text` | `color.status.delivered.text-light` | `color.status.delivered.text-dark` |
| `--lx-status-delivered-chip` | `color.status.delivered.chip-light` | `color.status.delivered.chip-dark` |
| `--lx-status-neutral-text` | `color.status.in-transit.text-light` | `color.status.in-transit.text-dark` |
| `--lx-status-neutral-chip` | `color.status.in-transit.chip-light` | `color.status.in-transit.chip-dark` |

The `type` roles can map to `typography.heading`, `typography.dense-text`, `typography.label`,
`typography.ids-and-codes`; `font` to `font.sans`/`font.mono`; `space` to `dimension.space.N`;
`radius` to `dimension.radius.console`; `motion` to `motion.duration.*`/`motion.easing.*`. The
wordmark is a documented brand-identity exception and can be omitted from the `type` roles.

### Board source rows (from the UI-SPEC, matching the pinned records)

| # | Status | Shipment | Route | Driver | Window | Weight | Selected |
|---|--------|----------|-------|--------|--------|--------|----------|
| 1 | Failed | `LGX-0417-DE` | Hamburg to Lyon | M. Keller | Today, 14:00 to 16:00 CET | 412 kg | yes |
| 2 | In transit | `LGX-0421-DE` | Hamburg to Dijon | S. Brandt | Today, 15:00 to 17:00 CET | 1,280 kg | yes |
| 3 | Delayed | `LGX-0398-FR` | Lyon to Basel | A. Moreau | Today, 13:00 to 15:00 CET | 96 kg | no |
| 4 | Delivered | `LGX-0377-DE` | Bremen to Hamburg | S. Brandt | Today, 09:00 to 11:00 CET | 2,040 kg | no |
| 5 | In transit | `LGX-0430-FR` | Strasbourg to Lyon | J. Weber | Tomorrow, 08:00 to 10:00 CET | 740 kg | no |

The source case `case-console-board` is the first console case and is `scheme: "light"`; the other
nine console cases are dark (Phase 28's correction). The source `users[0].name` is `J. Okafor`.

## Exact Code Seams and Test Pins

### `lib/fablebook/catalog.ex` (the only library file that must change)

| Location | Current shape | Required change |
|----------|---------------|-----------------|
| `:56` | `@type catalog :: %{book: map(), pages: [page()], stories: [story()], components: [component()]}` | Add `canon: Fablebook.Canon.t() | nil`. |
| `:116-129` | `build_raw/2` `with` chain ends with `build_components` | Add `{:ok, canon} <- load_canon(book.canon)` after `normalize_book/2`; return `canon: canon` in the catalog map. |
| `:131-196` | `normalize_build_result/1` has specific clauses then a catch-all at `:189` | Add `defp normalize_build_result({:error, %Error{} = error}), do: {:error, error}` before the catch-all. |
| `:198-210` | `stop_metadata/3` `:ok` clause lists `build_id/source/outcome/story_count/scenario_count`; the error clause already handles any `%Error{type: type}` | **No change.** `:canon_invalid` flows through the error clause; adding a canon key would break the exact stop-metadata key pin in `hosts/operator/test/catalog_reload_test.exs:867-879`. |
| `:218-238` | `membership/1` calls `book_declaration`, `normalize_book`, `story_modules`, `membership_for([book_module | modules])` | Add `load_canon(book.canon)` and merge `canon.digests` with `"canon:"` prefixes; widen the spec to `%{(module() | String.t()) => binary()}`. |
| `:330-366` | `normalize_book/2` `with` validates story source, pages, components, bundle | Add `{:ok, canon} <- normalize_canon(Map.get(metadata, :canon))`; include `canon: canon` in the returned book map. Add `normalize_canon/1` clauses: `nil`; keyword/map with exactly `:brand`/`:product` nonempty relative paths; no absolute, `..`, `.` segments, or NUL; otherwise `:error`. |
| `:321-328` | `book_declaration/1` | No change; unknown Book keys are already ignored, but `canon` is now read explicitly. |
| `:609-631` | `story_modules/2` sorts discovered modules by `Atom.to_string/1` | No change; the board sorts first by module name. |

### `lib/fablebook/error.ex`

`:9-29` already lists `:canon_invalid` and `:invalid_token_set`; `:34-53` includes them in the type
union. **No change.** `test/fablebook/error_test.exs:183-204` pins the closed set; adding a type would
break it.

### `lib/fablebook/story.ex`

`:15` `@scenario_option_keys [:title, :desc, :persona, :job, :twin, :state, :group, :tags]` already
includes the board's fields; `:16-29` `@state_classes` includes `:happy`. **No change.** `section:`
is Phase 28 (LOGCANON-02), not Phase 27.

### `lib/fablebook/render.ex`

`:208-251` `operator_content/1` is the legacy fragment and stays untouched; `:335-357` `render_data/2`
routes a component subject through `Slots.build/1` and `apply(entry.subject.module, entry.subject.function, [assigns])`.
The board uses this generic `attrs_slots` branch. **No change.**

### `lib/fablebook/book_live.ex`

`:1456-1465` `select_entry/2` returns `List.first(scenarios)` when no scenario is requested; the
scenario list is `Enum.flat_map(catalog.stories, & &1.scenarios)` (`:1454`). The board is first
because `Catalog.story_modules/2` sorts modules (`:617-624`). `:180-206` reloads when the
`membership` map changes; canon digests make a canon edit reload. **No change.**

### `hosts/operator/storybook/operator_book.ex`

`:4-24` `__fablebook_book__/0`; add `canon: [brand: "design/brand", product: "design/product"]` and a
new component declaration:
```elixir
%{
  id: "dispatch_board",
  subject: %{module: OperatorHost.Components.DispatchBoard, function: :board, arity: 1},
  tier: :screen,
  section: "Board"
}
```
The Story subject must match `{OperatorHost.Components.DispatchBoard, :board}` exactly so
`build_components/3` associates the Story with the component.

### `hosts/operator/mix.exs`

`:40` `defp elixirc_paths(env) when env in [:dev, :test], do: ["lib", "storybook"]` means the board
component/Story are dev/test-only and excluded from prod. No mix.exs change.

### `hosts/operator/priv/static/assets/app.css`

`:118` starts `.operator-preview {`. Append board CSS **after** the existing `.operator-preview` block
and media queries. The new `@font-face` rules can go near the existing `@font-face` at `:10-16`; the
catalog CSS test removes `@font-face` blocks before scanning.

### Host test pins that change because the board is first

| File:line | Pin | Required update |
|-----------|-----|-----------------|
| `hosts/operator/test/operator_host_test.exs:108` | `aria-label="Scenarios in Dispatcher recovery"` | `Scenarios in Dispatch board` for the opening route, or use an explicit scenario route. |
| `:116` | `src="#{@scenario}"` (failed_shipment canvas) | The opening route now points at `.../canvas/operator/dispatch_board/dispatch_board`. |
| `:553` | `book_body =~ "src=\"#{@scenario}\""` | The default book route now points at the board canvas. |
| `hosts/operator/test/catalog_ui_test.exs:286,289` | `scenario-option-group Exceptions` in the main view | The opening story's group is `Board`; the sidebar still lists `Exceptions`. |
| `:293` | `src=.../canvas/operator/dispatcher_recovery/failed_shipment` | The opening route now points at the board canvas. |
| `:379` | `default =~ "src=.../dispatcher_recovery/failed_shipment"` | The default book route now points at the board canvas. |
| `:380` | `scenario =~ "src=.../dispatcher_recovery/failed_shipment"` | Keep: the explicit `?scenario=failed_shipment` route is unchanged. |
| `bin/verify_operator_host_prod:59` | `dispatcher_recovery/failed_shipment,...` | Add `dispatch_board/dispatch_board` at the front. |
| `bin/verify_operator_host:7-8` | suite list | Add `dispatch_board` and `canon` test files. |
| `hosts/operator/test/fixtures/manifest/{index,components}.json` | recorded outputs | Regenerate with `MIX_ENV=dev mix fablebook.manifest`. |
| `hosts/operator/test/generic_bundle_test.exs:13` | `@host_names` | Optional: add `dispatch_board`/`case-console-board` to the no-host-name-in-library guard. |

`hosts/operator/test/catalog_reload_test.exs` does not pin the first Scenario; its reload behavior
should stay green. `hosts/operator/test/bundle_test.exs` filters `failed_shipment`/`bulk_reassignment`
and does not pin the board; the manifest `assert_manifest_current` will fail until regeneration.

### Contract tests and guards

Existing contract tests that must **not** be edited in the implementation PR:
`test/contract/style_attr_test.exs`, `tarball_test.exs`, `dependency_budget_test.exs`,
`ci_shape_test.exs`, `ci_scripts_test.exs`, `docs_drift_test.exs`, `prod_guard_test.exs`,
`host_asset_consumption_test.exs`, `canvas_containment_pins_test.exs`, `banned_calls_test.exs`.
`test/planning/contract_rule_test.exs` enforces the rule over the diff.

New guards worth adding:
- `test/contract/canon_source_test.exs` (separate PR): provenance schema/commit/hashes, copied token
  file bytes, fonts/licenses, no logo/photo/sound, name-not-cleared notice, no `.cache`/writes in
  `lib/fablebook/canon/**`, parser line count <= 500, no `--fb-*`/Signal hex on the board, no `style=`
  in the board module.
- Host tests (`hosts/operator/test/canon_test.exs`, `dispatch_board_test.exs`) are not contract tests;
  they can land in the implementation PR.

## Plan Split (5 plans, dependency-ordered)

1. **Plan 1 — Strict parser and entry model (CANONCORE-01).** `frontmatter.ex`, `entry.ex`, error
   details, `CanonGenerators`, `test/fablebook/canon/{frontmatter,entry}_test.exs`, the 500-line guard.
2. **Plan 2 — Token profile, scheme manifest and contrast (CANONCORE-02).** `tokens.ex`, `scheme.ex`,
   `contrast.ex`, synthetic `$extensions` fixture, alias/cycle tests, exact source hashes/ratios.
3. **Plan 3 — Layering, provenance, Catalog integration and host canon data (CANONCORE-03,
   LOGCANON-01).** `layers.ex`, `provenance.ex`, `canon.ex`, the Catalog changes, `test/fixtures/canon`,
   `catalog_integration_test.exs`, the host `design/**` data, `provenance.json`, fonts/licenses,
   `canon_test.exs`. **This is the largest plan; if it exceeds the phase's ~3-day guidance, split the
   phase rather than lowering a gate.**
4. **Plan 4 — Operator board Story/component/CSS and host pins (SHOWCASE-01).** `dispatch_board.ex`,
   the Book `canon:` + component declaration (coordinate with Plan 3 so only one plan owns
   `operator_book.ex`), `app.css`, host `dispatch_board_test.exs`, update the opening-Canvas pins,
   `bin/verify_operator_host`/`_prod`, regenerate the manifest fixtures with a
   `Recorded-Output-Change:` trailer.
5. **Plan 5 — ADR amendments, `bin/verify_canon`, guards and evidence (CANONCORE-06).** ADR 0012/0020
   amendments, `bin/verify_canon` scaffold with `--check-source`/`--check-canon`/`--self-test`, the
   new contract test (separate PR), local browser measurement/`not-run` record, exact-head CI link.

**File-ownership note:** `hosts/operator/storybook/operator_book.ex` is touched by both the canon
declaration (Plan 3) and the component declaration (Plan 4). Assign it to one plan (recommended:
Plan 4 owns the whole file; Plan 3 supplies the canon data but does not edit the Book), or sequence
Plan 3 before Plan 4. Do not let two plans edit it concurrently.

## Risks and Mitigations

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| Parser exceeds 500 lines (ADR 0012 reversal trigger) | Medium | High | Small helpers; source-line guard; stop and amend the ADR if exceeded. |
| Parser scope creep (flow maps, anchors, block scalars) | Medium | Medium | `@rejections` table; property tests; no new construct without an ADR amendment. |
| `:canon_invalid` swallowed as `:invalid_scenario` | High if missed | High | Add the `%Error{}` clause in `normalize_build_result/1`; test through `Catalog.build/1`. |
| Canon root/cwd ambiguity | Medium | High | Use `File.cwd!()`; keep `OperatorHost.Book` builds in the host suite; clear `:canon_invalid` fix. |
| Opening-Canvas test pins | High (known) | Medium | Update the exact pins listed above in the board PR. |
| Board CSS scanned by the catalog CSS test | High if misplaced | Medium | Append after `.operator-preview`; use `@container`; keep `@font-face` removable. |
| Manifest fixtures stale | High (known) | Medium | Regenerate; `mix fablebook.manifest --check`; `Recorded-Output-Change:` trailer. |
| `.cache/` runtime read or source write | Medium | High | Source scans; provenance hashes; `bin/verify_canon` is the only cache reader. |
| Contrast formula drift | Low | Medium | Exact WCAG formula; known-value tests; the 16 source pairs. |
| Scheme role mismatch | Medium | Medium | Validate every role/path/type in both schemes; host test. |
| Name-not-cleared notice dropped | Medium | Medium | Add it inside the board/Canvas; assert exact copy. |
| Inline style/`phx-*`/Signal leaks | Low | Medium | Host source/fragment scans. |
| Local browser unavailable | Medium | Low | Record `not-run`; structural invariants are the automated evidence. |
| Contract-test PR ordering | Medium | Medium | Implementation PR touches no `test/contract/**`/`test/planning/**`; new guard in a separate PR. |

## Sources

### Primary (HIGH confidence)

- `lib/fablebook/catalog.ex` (`:56`, `:116-129`, `:131-196`, `:198-210`, `:218-238`, `:330-366`,
  `:609-631`) — read this session.
- `lib/fablebook/error.ex` (`:9-29`, `:34-53`) — `:canon_invalid` and `:invalid_token_set` already exist.
- `lib/fablebook/story.ex` (`:15-29`) — `persona`/`job`/`state`/`group`/`tags`/`:happy` already supported.
- `lib/fablebook/render.ex` (`:208-251`, `:335-357`) — legacy fragment and generic `attrs_slots` branch.
- `lib/fablebook/book_live.ex` (`:180-206`, `:1454-1465`) — reload membership and first-Scenario selection.
- `lib/fablebook/bundle/json.ex` (`:1-19`) — canonical sorted-key encoder.
- `lib/fablebook/manifest.ex` (`:149-294`, `:295-343`) — manifest projection, citations, tags, source.
- `lib/fablebook/testing.ex` (`:123-192`, `:380-413`) — generated cases and `assert_manifest_current`.
- `lib/fablebook/html/tokenizer.ex` and `test/fablebook/html/tokenizer_test.exs` — hostile-input and
  property-test precedent.
- `hosts/operator/storybook/operator_book.ex` (`:4-24`, `:27-102`) — Book declaration and legacy Story.
- `hosts/operator/mix.exs` (`:32-44`) — `elixirc_paths(:dev/:test) = ["lib", "storybook"]`.
- `hosts/operator/lib/operator_host.ex` (`:1-25`, `:64-76`, `:283`) — root layout, CSP, `/assets` static.
- `hosts/operator/priv/static/assets/app.css` (`:10-16`, `:118`) — existing font and `.operator-preview`.
- `hosts/operator/test/operator_host_test.exs` (`:93-120`, `:221-356`, `:508-554`) — opening Canvas,
  catalog CSS whitelist, main surfaces.
- `hosts/operator/test/catalog_ui_test.exs` (`:267-299`, `:338-381`) — opening Canvas and default book route.
- `hosts/operator/test/catalog_reload_test.exs` (`:837-884`) — exact telemetry metadata keys.
- `hosts/operator/test/bundle_test.exs` (`:91-131`, `:493-524`) — bundle goldens and manifest assertion.
- `hosts/operator/test/generic_bundle_test.exs` (`:13`, `:42-100`) — host-name guard and goldens.
- `bin/verify_operator_host` (`:7-10`), `bin/verify_operator_host_prod` (`:46-59`), `bin/verify_ci_hosts`
  (`:43-65`), `bin/pre_push` (`:8-18`), `bin/lane` — lanes and exact ID pins.
- `.github/workflows/ci.yml` (`:18-55`, `:198-210`) — lint/core/floor/e2e/ci-gate; no new job.
- `test/contract/style_attr_test.exs` (`:20-26`), `tarball_test.exs` (`:10-18`),
  `dependency_budget_test.exs` (`:4-17`), `docs_drift_test.exs` (`:74-78`),
  `host_asset_consumption_test.exs` (`:33-45`), `ci_shape_test.exs` (`:513`),
  `ci_scripts_test.exs` (`:67-89`), `banned_calls_test.exs` (`:14-43`) — guard constraints.
- `.planning/phases/27-canon-foundation-and-operator-board/27-CONTEXT.md` and `27-UI-SPEC.md` — locked
  decisions and visual contract.
- `.planning/REQUIREMENTS.md`, `.planning/ROADMAP.md`, `.planning/STATE.md`, `.planning/VERIFICATION.md`
  — phase requirements, success criteria, evidence policy.
- `docs/adr/0008`, `0012`, `0018`, `0020`, `0021`, `0024` — catalog purity, canon format, dependency
  budget, host topology, delivery rules, strict-by-default.
- `brand_sources.lock.json` — `logistify-brand` v1.0 at `6189eb2f013496644ece948f287d69a6695c1156`.
- `.cache/brand_sources/logistify-brand/tokens.json`, `brand.json`, `records/logistify/logistify-records.json`
  — token values, 16 contrast annotations, five shipments, `case-console-board`, `persona-dispatcher`,
  `job-dispatcher`, `J. Okafor`.
- `.cache/brand_sources/logistify-brand/assets/fonts/` — the two `.woff2` files and both OFL texts.
- `.planning/references/logistify-brand-intake.md` — source provenance and open review points.

### Secondary (MEDIUM confidence)

- `FABLEBOOK-SEED.md` (`CANON-01`, `CANON-09`, `QA-01`) — canon scope and StreamData invariants.
- `.planning/references/MILESTONE-START-RESEARCH.md` — evidence-first phase guidance.

### Tertiary (LOW confidence)

- None material. The two interpretation points (resolver precedence, UI error rendering) are listed
  in the Assumptions Log and Open Questions; they need confirmation, not more source reading.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — no new packages; stdlib and existing deps verified.
- Architecture: HIGH — the Catalog/Story/Render seams were read and the exact functions named.
- Parser/token algorithms: HIGH for the contract and source data; MEDIUM for the final line count and
  the exact helper decomposition (implementation detail).
- Board visual contract: HIGH — the UI-SPEC is approved and the source rows/contrast values match.
- Test pins: HIGH — the exact host-test lines and script pins were read.
- Resolver precedence / UI error rendering: MEDIUM — open interpretation; see Open Questions.

**Research date:** 2026-12-20
**Valid until:** 2027-01-19 (30 days; the source and ADRs are pinned, but the open interpretation
points should be resolved during planning)

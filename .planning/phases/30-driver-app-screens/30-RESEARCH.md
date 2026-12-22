# Phase 30: Driver app screens - Research

**Researched:** 2026-12-22
**Domain:** Phoenix LiveView host-owned presentational components inside the Fablebook UI catalog; Logistify canon conformance, catalog coverage, recorded outputs
**Confidence:** HIGH for every code seam and every pinned source value; MEDIUM for two UI-SPEC claims that the code contradicts (see Open Questions)

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### Components and Story
- Three public presentational components in `hosts/operator/lib/operator_host/components/`: `StopScreen.stop/1` with an explicit `state` attr, `HandOver.hand_over/1` and `FailedReason.failed_reason/1`. They are host-owned and presentational only (ADR 0002, ADR 0007).
- One `OperatorHost.Book.DriverApp` Story with `section: "Driver app"`, ten Scenarios ordered by state class: next stop, completed, empty, loading, offline, long, many, boundary, hand-over and failed stop.
- Scenario ids are `driver_`-prefixed to avoid cross-Story collisions.
- The components use only the app's real CSS classes plus host placement classes; no inline styles, no `phx-*`, no hooks.
- Section navigation uses the existing Story-section grouping shipped in Phase 28; no new navigation code.

#### Phone width and framing
- The 440 px phone width is enforced by `container-type: inline-size` on the component root plus a `max-width: 440px` column in host CSS, with container queries for the internal layout.
- The screens render as a bare phone-width column on the Canvas background with no device outline. (Delegated: Claude's discretion — the product is the screen, and device art is out of scope.)
- The source's type and target values are content: 17 px body text, 24 px address, 20 px instruction, 56 px targets, expressed in host CSS classes.

#### Copy, schemes and citations
- Every string comes verbatim from the pinned Logistify source's driver cases; no invented copy.
- Each Scenario authors its source-declared scheme through `data-scheme` plus host CSS attribute selectors, matching the Phase 28 board.
- Every driver Scenario cites `persona-driver` and `job-driver`, and its first citation pointer is the source case; copy and data pointers are added to `attrs.citations`.
- The source's no-bulk rule is a Story-scoped reasoned Waiver, not a duplicate screen.

#### Coverage and distinctness
- The catalog coverage report covers the Driver app Section: every applicable state class is a Scenario or a reasoned Waiver, with no gaps.
- A pairwise render-hash test proves no two driver Scenarios render identically.
- The existing operator Scenarios and the Foundations view render unchanged.

#### Decided autonomously
- [Components] Q: "One component or three?" → Selected: "Three public components, the stop screen carrying a state attr" — three modules; splitting or merging is mechanical.
- [Components] Q: "Where do they live?" → Selected: "`hosts/operator/lib/operator_host/components/`" — host code, not library API.
- [Story] Q: "One Story or three?" → Selected: "One `driver_app` Story with ten Scenarios" — splitting later is additive.
- [Width] Q: "How is 440 px enforced?" → Selected: "Container queries plus a max-width root in host CSS" — one rule.
- [Schemes] Q: "How are schemes expressed?" → Selected: "`data-scheme` plus host CSS attribute selectors" — same as the board.
- [Copy] Q: "Where does the copy come from?" → Selected: "The pinned source's driver cases verbatim" — data-driven.
- [Coverage] Q: "The no-bulk rule?" → Selected: "A Story-scoped reasoned Waiver" — no invented screen.
- [Citations] Q: "Persona and job?" → Selected: "`persona-driver` and `job-driver`, first pointer at the source case" — same as the board.
- [Hashes] Q: "Distinctness?" → Selected: "A pairwise render-hash check over the ten Scenarios" — test-only.
- [Navigation] Q: "Section navigation?" → Selected: "The existing grouping" — already shipped.

### Claude's Discretion
- The driver screens are framed as a bare phone-width column, with no device outline.

### Deferred Ideas (OUT OF SCOPE)
- The recovery Journey as a first-class entry, the Journey browser proof and the owner review: Phase 31.
- Placement, static render, Themes, Directions, `mix fablebook.tokens`, the shipper portal and the three-Book split stay directional.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| SHOWCASE-04 | The driver surface renders as real host-owned presentational components — stop, hand-over and failed-reason — with the source's next-stop happy state and copy, 56 px targets, 17 px text, 24 px address and 20 px instruction, constrained to 440 px by container queries and host CSS. | Seam 1 (component/Story shape), Seam 2 (CSS insertion point and container query), §Source data (exact copy and geometry), §Don't Hand-Roll, §Validation Architecture |
| SHOWCASE-05 | The driver components cover next stop, completed, empty, loading, offline, long, many, boundary, hand-over and failed stop as distinct Scenarios with the source's declared copy and visibly distinct data; the source's no-bulk rule is a reasoned Waiver. | §Source data (the eleven driver cases), §Story and coverage contract, §Distinctness check, §Pitfalls (the `completed` retired word) |
| SHOWCASE-06 | Every driver Scenario cites the driver persona and job; coverage is a Scenario or a reasoned Waiver for each applicable state class; no two driver Scenarios render identically. | Seam 3 (coverage expectation changes), Seam 6 (pairwise hash scoping), §Validation Architecture |
</phase_requirements>

## Summary

Phase 30 is an additive host-side phase: three presentational function components under `hosts/operator/lib/operator_host/components/`, one Story module at `hosts/operator/storybook/driver_app.ex` with ten arity-0 Scenarios returning `%{attrs: ...}`, one `.lx-driver` CSS section inserted **before** `.lx-board {` in `hosts/operator/priv/static/assets/app.css`, and one new host test file. It touches no `lib/` code, no contract test, no CI workflow and no new dependency.

The board (`OperatorHost.Components.DispatchBoard`) is an exact template for every seam: the Story declaration, the `%{attrs: ...}` shape, `data-scheme`/`data-case-id`/`data-source-ref`, inert buttons, `citation/1` helpers, and the Story-scoped waiver. The catalog machinery needs no change: `Fablebook.Story` already accepts `section:`, `state_classes:` and `waiver:`; `Fablebook.Catalog` already reports per-section coverage, orphan personas and uncovered jobs; the compiler already validates one subject per Story and a presentational function component subject.

Two things bite if they are not planned for. First, **the board's CSS extraction helper is `String.split(css, ".lx-board {", parts: 2)` and takes everything after** — used by three test files. Driver CSS must therefore be inserted before `.lx-board {` (between `app.css:266` and `app.css:268`) or the board's Signal-absence, role-conformance and geometry assertions break. Second, **adding `stop_screen` to the Book's `components` list shifts `operator_book.ex:35`**, which `catalog_reload_test.exs:386` pins by line number; that is a deliberate recorded-output change, not drift.

Three UI-SPEC claims do not match the code and must be reconciled in planning (all three are cheap, none blocks the phase): the citation pointers `/stops/0`, `/stops/3`, `/stops/6` do not resolve to the stops the UI-SPEC describes (the actual indices are `/stops/2`, `/stops/5`, `/stops/8`); "Foundations gain no visual change" is false because the driver Scenarios make `persona-driver` and `job-driver` cited, so their Foundations cards gain a `Citing Scenarios` list; and the "section heading suppressed, `Driver app` appears once" claim depends on the component id chosen, which the UI-SPEC never states.

**Primary recommendation:** Copy the board's shape exactly — one Story, one subject (`StopScreen.stop/1`), ten arity-0 `%{attrs: ...}` Scenarios dispatching on a `screen` attr — insert the driver CSS block between `app.css:266` and `app.css:268`, declare the Book component with `id: "driver_app"` so the Components-tree heading is suppressed, fix the three stop pointers, and regenerate the manifest fixtures plus the two line/ID pins under one `Recorded-Output-Change:` trailer.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Driver screen markup (stop, hand-over, failed) | Host application code (`hosts/operator/lib/operator_host/components/`) | — | ADR 0002/0007: presentational function components owned by the host, not library API. The library renders whatever subject the Story declares. |
| Story declaration, Scenario data, citations, tags | Host storybook (`hosts/operator/storybook/driver_app.ex`) | Library (`Fablebook.Story` macro validates literal metadata) | ADR 0001/0008: Stories are compiled modules; ids come from module and function names. |
| Phone-width layout, type, targets, lane, skeleton | Host CSS (`hosts/operator/priv/static/assets/app.css`) | Canvas iframe (ADR 0003) | Stories use only the app's real classes; the canvas brings the host's `app.css` through the host's own root layout. |
| Catalog coverage, orphan/uncovered reporting, waiver counting | Library (`Fablebook.Catalog`) — unchanged | — | `section_coverage/1` already computes `gaps = (applicable -- covered) -- waived` from the Story's declarations. |
| Manifest and component contract | Library (`Fablebook.Manifest`) — unchanged | Host fixtures | The manifest is a recorded output; regenerating it is the only change. |
| Verification | Host test suite (`hosts/operator/test/`) plus the root source lint | CI lanes (existing) | No new job, no new workflow; `bin/verify_operator_host` already runs in `core:3` and `floor:3`. |

## Standard Stack

No new library, package, font, icon or token source is introduced. Phase 30 uses only what is already declared.

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| `phoenix_live_view` | `>= 1.2.9 and < 2.0.0` (`hosts/operator/mix.exs:54`) | `Phoenix.Component`, HEEx, `attr` declarations | Already the host's LiveView; the driver components are function components like the board. |
| `phoenix` | `>= 1.8.17 and < 2.0.0` (`hosts/operator/mix.exs:53`) | Router, endpoint, pipeline, root layout | The canvas renders through the host's real pipeline (ADR 0003). |
| `fablebook` (path dep) | `path: "../.."` (`hosts/operator/mix.exs:52`) | `Fablebook.Story`, `Fablebook.Catalog`, `Fablebook.Render`, `Fablebook.Manifest` | No library change is required for this phase. |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `lazy_html` | `~> 0.1.0`, `only: :test` (`hosts/operator/mix.exs:55`) | DOM assertions where needed | Optional; `Fablebook.HTML.Tokenizer` is already the no-browser tokenizer the copy checks use (`hosts/operator/test/canon_copy_test.exs`). |
| `jason` | `~> 1.4`, `only: [:dev, :test]` (`hosts/operator/mix.exs:57`) | Fixture decoding in existing tests | No new use required. |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Three components under `lib/operator_host/components/` | One component with a `screen` attr branching internally | Locked decision (CONTEXT). One component would also satisfy ADR 0002's one-subject rule, but three modules match "stop screen, hand-over, failed-reason" as separate product surfaces. |
| Story subject = `StopScreen.stop/1` delegating | Three Stories, one per screen | Rejected by CONTEXT; also ADR 0002 says one Story per component, and three Stories would each need the same citations and coverage bookkeeping. |
| `@container` queries | Viewport `@media` queries | The canvas is an iframe of arbitrary width; the board already uses `@container lx-board` and the board test refutes `@media` in its CSS section. |
| Declaring `stop_screen` in the Book `components` list | Not declaring it | Declaring it is what puts the Story under a `Driver app` heading in the Components tree; not declaring it leaves the driver Story only in the Journeys list and keeps `components.json` unchanged. See Open Question Q1. |

**Installation:** none. `mix deps.get` in `hosts/operator` already resolves everything.

**Version verification:** no package is added or bumped, so no registry verification applies to this phase. The versions above are read from `hosts/operator/mix.exs` in this session.

## Package Legitimacy Audit

Not applicable. Phase 30 installs no external package, adds no dependency and changes neither `mix.lock` nor `mix.floor.lock`. The only new files are host `.ex` modules, one CSS section, one test file and regenerated fixtures.

| Package | Registry | Age | Downloads | Source Repo | Verdict | Disposition |
|---------|----------|-----|-----------|-------------|---------|-------------|
| — | — | — | — | — | — | none added |

**Packages removed due to [SLOP] verdict:** none
**Packages flagged as suspicious [SUS]:** none

## Architecture Patterns

### System Architecture Diagram

```
Logistify pinned source (records/logistify/logistify-records.json, commit 6189eb2)
  /cases/21..31 (driver) + /copy/driver-* + /stops/* + /shipments/0 + /display/status
            │
            │  copied verbatim into literal Elixir data (no runtime read, no .cache at runtime)
            ▼
OperatorHost.Book.DriverApp  (hosts/operator/storybook/driver_app.ex)
  use Fablebook.Story, subject: &StopScreen.stop/1, section: "Driver app",
      state_classes: [...12], waiver: %{reason:, states: [:bulk_selected, :bulk_done]}
  @scenario title/desc/persona/job/group/state/tags  →  def driver_next_stop, do: %{attrs: %{...}}
            │
            │  Fablebook.Catalog.build/1 discovers Story modules under OperatorHost.Book.*
            ▼
Catalog (stories → scenarios → citations)  ──►  coverage: sections/orphan_personas/uncovered_jobs
            │                                    (gaps = (applicable -- covered) -- waived)
            │
            ├─► Fablebook.Render.render(scenario, %{}, :canvas)
            │        │  Slots.build(attrs) → apply(StopScreen, :stop, [assigns])
            │        ▼
            │   StopScreen.stop/1  ──screen: :stop────► .lx-driver[data-screen="stop"]
            │                     ──screen: :hand_over► HandOver.hand_over/1
            │                     ──screen: :failed───► FailedReason.failed_reason/1
            │        │
            │        ▼
            │   Canvas iframe → host pipeline + OperatorHost.Layouts.root → /assets/app.css
            │        │
            │        ▼
            │   .lx-driver rules (inserted BEFORE .lx-board { in app.css)
            │
            ├─► Fablebook.Manifest.write → hosts/operator/test/fixtures/manifest/{index,components}.json
            │        (render_mode "attrs_slots", render_evidence "supported", source file+line pins)
            │
            └─► bin/verify_operator_host_prod id_probe → exact compiled Story/Scenario ID string
```

Data flows one way. The driver components never read the source at runtime; the pinned records are transcribed into literal Elixir data exactly as the board does today.

### Recommended Project Structure
```
hosts/operator/
├── lib/operator_host/
│   └── components/                    # NEW directory (does not exist today)
│       ├── stop_screen.ex             # OperatorHost.Components.StopScreen.stop/1 (Story subject)
│       ├── hand_over.ex               # OperatorHost.Components.HandOver.hand_over/1
│       └── failed_reason.ex           # OperatorHost.Components.FailedReason.failed_reason/1
├── storybook/
│   ├── operator_book.ex               # MODIFIED: add one component declaration
│   └── driver_app.ex                  # NEW: OperatorHost.Book.DriverApp + 10 Scenarios
├── priv/static/assets/app.css         # MODIFIED: one .lx-driver section before .lx-board {
└── test/
    ├── driver_app_test.exs            # NEW
    ├── dispatch_board_test.exs        # MODIFIED: two coverage expectations become []
    ├── canon_test.exs                 # MODIFIED: two coverage expectations become []
    ├── canon_copy_test.exs            # MODIFIED: new Driver app scope test
    ├── catalog_reload_test.exs        # MODIFIED: position pin 35 → shifted line
    └── fixtures/manifest/             # REGENERATED: index.json + components.json
bin/verify_operator_host_prod          # MODIFIED: exact compiled ID pin
bin/verify_operator_host               # MODIFIED: add driver_app_test.exs to the test list
```

`hosts/operator/lib/operator_host/components/` does not exist today — `hosts/operator/lib/` contains only `operator_host.ex` (which defines `Layouts`, `ErrorHTML`, `SecurityHeaders`, `Home`, `Router`, `BookReload`, `Endpoint`, `Application`). `elixirc_paths(:dev|:test)` is `["lib", "storybook"]` and `elixirc_paths(:prod)` is `["lib"]`, so **the three driver components compile into the production build of the host**. The production boundary probe only forbids `OperatorHost.Book*`, `OperatorHost.BookReload`, `Mix.Tasks.Fablebook.Bundle` and `OperatorHost.Bundle`; `OperatorHost.Components.*` is allowed. This is a deliberate consequence of the locked decision, not a regression.

### Pattern 1: One Story, one subject, three components via a `screen` attr
**What:** `StopScreen.stop/1` is the Story's single subject. Its Scenarios pass `screen: :stop | :hand_over | :failed`; the subject delegates the other two screens to their own public modules.
**When to use:** exactly this phase — ADR 0002 requires one subject per Story and at most one Story per component.
**Example (shape only; the executor writes the real markup):**
```elixir
# hosts/operator/lib/operator_host/components/stop_screen.ex
defmodule OperatorHost.Components.StopScreen do
  @moduledoc false

  use Phoenix.Component

  attr(:screen, :atom, default: :stop)
  attr(:state, :atom, default: :next_stop)
  attr(:scheme, :string, required: true)
  attr(:case_id, :string, required: true)
  attr(:citations, :list, required: true)
  # ... label, address, instruction, status, lane, primary, secondary, message, skeletons

  def stop(%{screen: :hand_over} = assigns), do: OperatorHost.Components.HandOver.hand_over(assigns)
  def stop(%{screen: :failed} = assigns), do: OperatorHost.Components.FailedReason.failed_reason(assigns)

  def stop(assigns) do
    ~H"""
    <div class="lx-driver" data-screen="stop" data-state={@state} data-scheme={@scheme}
         data-case-id={@case_id} data-source-ref={citation_pointer(@citations)}>
      ...
    </div>
    """
  end

  defp citation_pointer([%{pointer: pointer} | _rest]) when is_binary(pointer), do: pointer
  defp citation_pointer(_citations), do: nil
end
```
`OperatorHost.Components.DispatchBoard` (`hosts/operator/storybook/dispatch_board.ex:195-196`) already has exactly this `citation_pointer/1` helper:
```elixir
defp citation_pointer([%{pointer: pointer} | _rest]) when is_binary(pointer), do: pointer
defp citation_pointer(_citations), do: nil
```
Source: `hosts/operator/storybook/dispatch_board.ex:195-196`.

### Pattern 2: The Story declaration and an arity-0 data Scenario
**What:** the Story options are literal keyword options; each Scenario is a public arity-0 function returning `%{attrs: ...}`. `Fablebook.Render.mode/1` resolves arity 0 + a `:component` subject to `:attrs_slots`, then `Fablebook.Render.Slots.build/1` turns `attrs` into assigns and calls the subject.
**When to use:** every driver Scenario.
**Example:**
```elixir
defmodule OperatorHost.Book.DriverApp do
  @moduledoc false

  use Fablebook.Story,
    subject: &OperatorHost.Components.StopScreen.stop/1,
    tier: :screen,
    section: "Driver app",
    state_classes: [
      :happy, :one, :empty, :loading, :error, :long, :intl,
      :many, :boundary, :failed, :bulk_selected, :bulk_done
    ],
    waiver: %{
      reason:
        "The pinned source's driver bulk case declares no bulk actions: a driver acts on one stop at a time and the console reassigns many. A driver bulk screen would invent product content.",
      states: [:bulk_selected, :bulk_done]
    }

  @source_commit "6189eb2f013496644ece948f287d69a6695c1156"
  @source_file "records/logistify/logistify-records.json"
  @source_url "https://github.com/szTheory/logistify-brand/blob/#{@source_commit}/#{@source_file}"

  @scenario title: "The next stop",
            desc: "Stop 7 of 12: address, instruction, Complete stop and Report a problem.",
            persona: "persona-driver",
            job: "job-driver",
            group: "Stop",
            state: [:happy, :one],
            tags: ["case-driver-next-stop"]
  def driver_next_stop do
    %{
      attrs: %{
        screen: :stop,
        state: :next_stop,
        scheme: "light",
        case_id: "case-driver-next-stop",
        citations: [citation("/cases/21"), citation("/copy/driver-next-label"), ...]
      }
    }
  end
end
```
The allowed Story options are `@story_option_keys [:subject, :tier, :controls, :waiver, :section, :state_classes]` and the allowed Scenario keys are `:title, :desc, :persona, :job, :twin, :state, :group, :tags, :waiver` — `[VERIFIED: lib/fablebook/story.ex:15,17-27]`. The closed state-class set is `@state_classes [:happy, :empty, :one, :many, :boundary, :loading, :error, :denied, :stale, :long, :intl, :huge, :failed, :bulk_selected, :bulk_done]` — `[VERIFIED: lib/fablebook/story.ex:29-45]`. Note `:denied`, `:stale` and `:huge` exist in the closed set but must **not** be listed in the Story's `state_classes`, or they become coverage gaps.

### Pattern 3: Scheme and identity on the root, matching the board
**What:** every root carries `class`, `data-state`, `data-scheme`, `data-case-id`, `data-source-ref` (the first citation pointer). The board does exactly this — `[VERIFIED: hosts/operator/storybook/dispatch_board.ex:20-26]`:
```heex
<div
  class="lx-board"
  data-state={@state}
  data-scheme={@scheme}
  data-case-id={@case_id}
  data-source-ref={citation_pointer(@citations)}
>
```
**When to use:** all three driver roots. The driver adds `data-screen` (the UI-SPEC's root) — the board has no equivalent because it is one screen.

### Pattern 4: Inert controls
**What:** every button is `<button type="button" ... tabindex="-1" aria-disabled="true">`. The board uses this for its state action and pager — `[VERIFIED: hosts/operator/storybook/dispatch_board.ex:79-81]`:
```heex
<button type="button" class="lx-state-action" tabindex="-1" aria-disabled="true">
  {@message.action}
</button>
```
The driver's primary keeps its enabled appearance (Ink ground, Paper text) and the secondary/reason buttons use the Control Edge border, per the UI-SPEC.

### Anti-Patterns to Avoid
- **Appending driver CSS after `.lx-board {`.** `board_css/0` is `String.split(File.read!(@app_css), ".lx-board {", parts: 2)` then `".lx-board {" <> board` — `[VERIFIED: hosts/operator/test/dispatch_board_test.exs:822-825]`. Everything after `.lx-board {` belongs to the board's assertions, including `refute css =~ ~r/#f0501e/i` (`dispatch_board_test.exs:354`) and `refute css =~ ~r/#ff6a3d/i`. Appending driver CSS there breaks both immediately.
- **Declaring `:denied`, `:stale` or `:huge` in the driver Story's `state_classes`.** `gaps = sort_states((applicable -- covered) -- waived)` — `[VERIFIED: lib/fablebook/catalog.ex:1211]` — so an undeclared-coverage class becomes a gap.
- **Rendering the word "completed" anywhere in a driver screen.** The `delivered` term's avoid list is `avoid: [completed, fulfilled]` — `[VERIFIED: hosts/operator/design/brand/glossary/delivered.md:7]` — and `canon_copy_test.exs` scans rendered text and accessible names against `retired_words = avoid -- exceptions`. `driver_completed` as a Scenario id/title is safe (titles are not in the canvas fragment); the visible `Delivered` status word is safe.
- **Trying to bundle a driver Scenario.** `OperatorHost.Bundle`'s sanitizer policy is `tags: ~w(div main article header p h1 dl dt dd section h2 span footer)` and `attributes: ~w(aria-label class data-screen role)` with `unlisted_attributes: :reject` — `[VERIFIED: hosts/operator/storybook/operator_bundle.ex:31-35]`. `Markup.admit/2` returns an error for a tag outside the list and for an attribute outside the list, so `button`, `data-state`, `data-case-id`, `aria-hidden`, `tabindex` etc. all fail sanitization. Driver scenarios are never bundled: the fixed selector is `dispatcher_recovery/failed_shipment` only.
- **Adding navigation code for the Driver app Section.** The sidebar's story list is a single `journey-navigation` section listing every story by title; the Story-section grouping lives in the Components tree via `entry_section/1` — `[VERIFIED: lib/fablebook/catalog_components.ex:184-187]`.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Story/scenario metadata, ids, discovery | A registry or explicit story list | `use Fablebook.Story` + `story_modules: :discover` (already in `OperatorHost.Book.__fablebook_book__/0`) | The compiler already validates one subject per Story, duplicate ids and presentational subject kind (`lib/mix/tasks/compile.fablebook.ex`). |
| Turning `attrs` into assigns and rendering | A custom render call | `Fablebook.Render.render(scenario, %{}, :canvas)` | `Render.mode/1` → `:attrs_slots` → `Slots.build/1` → subject call; this is the path the tests and the canvas use. |
| Per-section coverage, orphan personas, uncovered jobs | A bespoke coverage walk | `Fablebook.Catalog.coverage/2` | `section_coverage/1` already does `(applicable -- covered) -- waived`; the driver Story just has to declare the right classes and waiver. |
| Manifest generation | Hand-editing `index.json` / `components.json` | `cd hosts/operator && MIX_ENV=test mix fablebook.manifest` | The task writes both files from the compiled catalog (`hosts/operator/storybook/mix/tasks/fablebook.manifest.ex:31-36`) and `--check` verifies them. |
| Pairwise distinctness | A screenshot comparison | The existing identity-stripped SHA-256 hash | `strip_identity/1` removes `data-case-id`, `data-state`, `data-source-ref`, `data-screen`; hashing the remainder proves distinctness without a browser. |
| Copy linting | A hand-written word list | `canon_copy_test.exs`'s derived retired set (`term.avoid` minus `avoid_exceptions` plus voice `Not this:` phrases) | Phase 29 already built it; the driver scope test reuses `scan_scenarios/2`. |
| CSS literal conformance | A new parser | `css_declarations/3` / `css_declaration/3` and `declaration_blocks/1` helpers already in `dispatch_board_test.exs` and `canon_conformance_test.exs` | They already parse the exact shapes the driver CSS uses. |

**Key insight:** this phase is a data-and-markup transcription exercise over machinery that already exists. Every check the phase needs has a working analog in `dispatch_board_test.exs`, `canon_conformance_test.exs` or `canon_copy_test.exs`; the work is scoping those patterns to the `Driver app` section, not inventing new verification.

## Runtime State Inventory

Not applicable. Phase 30 is additive: no rename, no rebrand, no migration, no string replacement across the codebase. No stored data, live service config, OS-registered state, secret key or build artifact carries a name that changes. The only stateful artifacts are the two committed manifest fixture files and the compiled-ID string, which are regenerated (see Seam 4).

## Common Pitfalls

### Pitfall 1: Driver CSS appended after the board block
**What goes wrong:** `board_css/0` in `dispatch_board_test.exs:822-825` and `canon_conformance_test.exs:140-143`, plus `board_css/1` in `test/contract/canon_source_test.exs`, all take everything after the first `.lx-board {`. Driver rules placed after that block are parsed as board rules, so `refute css =~ ~r/#f0501e/i` (`dispatch_board_test.exs:354`) and the Signal-absence test (`canon_conformance_test.exs:120-128`) fail on the driver's `--lx-signal: #f0501e`.
**Why it happens:** CSS files are appended to by default; this one must be prepended relative to the board block.
**How to avoid:** insert the driver section between `app.css:266` (`}` closing the reduced-motion media query) and `app.css:268` (`.lx-board {`) — `[VERIFIED: hosts/operator/priv/static/assets/app.css:259-268]`:
```css
@media (prefers-reduced-motion: reduce) {
  *,
  *::before,
  *::after {
    scroll-behavior: auto !important;
    transition-duration: 0.01ms !important;
  }
}

.lx-board {
```
Add a driver test that asserts the byte offset of `.lx-driver` is less than the offset of `.lx-board {`.
**Warning signs:** `refute css =~ ~r/#f0501e/i` starts failing with no change to the board.

### Pitfall 2: The chrome CSS allowlists and the `.operator-preview {` split
**What goes wrong:** `operator_host_test.exs` reads `@app_css` and splits it at `.operator-preview {`, keeping only the prefix as `catalog_css`; it then asserts `Enum.all?(sizes, &(&1 in ["13px", "14px", "16px", "20px", "24px"]))` and `Enum.all?(weights, &(&1 in ["400", "600"]))` — `[VERIFIED: hosts/operator/test/operator_host_test.exs:304-305]`. It also rejects `2px`, `6px`, `10px` and non-4-multiple spacing in that prefix.
**Why it happens:** the driver needs `17px`, `2px` (lane radius), `160px`, `440px`, `640px` — none of which are in the chrome allowlist.
**How to avoid:** keep the driver section after `.operator-preview {` (line 135). It is: the insertion point at line 266 is inside the host-preview region, so the driver CSS never enters `catalog_css` or `mobile_css`. Do not move `.operator-preview` and do not put driver rules above line 135.
**Warning signs:** the chrome scale test fails on `17px`.

### Pitfall 3: `canon_conformance_test.exs` will not check the driver declaration block
**What goes wrong:** the "declaration-block conformance" test reads the whole `app.css` but `declaration_violations/3` calls `declaration_blocks/1`, whose regexes are `.lx-board \{([^{}]*)\}` and `.lx-board[data-scheme="dark"] \{([^{}]*)\}` — `[VERIFIED: hosts/operator/test/canon_conformance_test.exs:251-258]`. A `.lx-driver[data-scheme="light"]` block is invisible to it, so a non-canon hex in the driver block would pass.
**Why it happens:** the existing helper is board-specific by construction.
**How to avoid:** the driver test must validate the driver block itself against `catalog.canon.tokens` (every `--lx-*` literal is a canon color or dimension; `var()` aliases skipped). `--lx-signal: #f0501e` is legitimate: the canon's `color.signal.signal.light` is `#F0501E`, and `canon_literal?` compares downcased hexes.
**Warning signs:** a driver block with a seeded `#123456` passes the suite.

### Pitfall 4: The reload test's line-number pin
**What goes wrong:** `catalog_reload_test.exs` asserts a duplicate-subject diagnostic at `diagnostic.position == 35` for `operator_book.ex` — `[VERIFIED: hosts/operator/test/catalog_reload_test.exs:385-387]`. That is the `use Fablebook.Story,` line of `OperatorHost.Book.DispatcherRecovery`. Inserting a component declaration into `__fablebook_book__/0`'s `components` list (lines 11-24) shifts it.
**Why it happens:** the fixture pins an exact compiler diagnostic position.
**How to avoid:** update the pin to the new line and record the move in the `Recorded-Output-Change:` trailer — exactly the precedent Phase 28 set. Do not restructure `operator_book.ex` to dodge the shift.
**Warning signs:** `catalog_reload_test.exs` fails with `position == 42` (or similar) instead of 35.

### Pitfall 5: `stop_screen` declared ⇒ `components.json` changes
**What goes wrong:** declaring the Story's subject in the Book's `components` list adds a component row to the manifest, pinned with every attr's line number and doc status.
**Why it happens:** `Fablebook.Manifest` projects the compiled component contract.
**How to avoid:** regenerate both `hosts/operator/test/fixtures/manifest/index.json` and `components.json` with `cd hosts/operator && MIX_ENV=test mix fablebook.manifest`, and confirm `assert_manifest_current` is green (`hosts/operator/test/bundle_test.exs:520-524`).
**Warning signs:** `Manifest check failed` or a byte diff in the fixtures.

### Pitfall 6: The two driver-absence expectations
**What goes wrong:** `dispatch_board_test.exs` asserts `catalog.coverage.orphan_personas == ["persona-driver"]` and `catalog.coverage.uncovered_jobs == ["job-driver"]` — `[VERIFIED: hosts/operator/test/dispatch_board_test.exs:758-759]` — and `canon_test.exs` asserts the same two values in a test literally named "the driver prerequisite is reported as orphan and uncovered, not a build failure" — `[VERIFIED: hosts/operator/test/canon_test.exs:134-137]`.
**Why it happens:** until Phase 30 no Scenario cites the driver persona or job.
**How to avoid:** change both to `[]` and rename the `canon_test.exs` test to describe the new truth (the driver persona and job are now cited). These are host tests, not `test/contract/**`, so editing them in the implementation PR is allowed. Do not touch `catalog.coverage.citations.waived == 2` — those two waivers come from the `phase12_controls_demo` fixture Scenarios and do not change.
**Warning signs:** the assertions still expect the driver id after the Story lands.

### Pitfall 7: Foundations *does* change, narrowly
**What goes wrong:** the UI-SPEC's Driver Screen Contract says "Foundations gain no visual change", and CONTEXT says "the Foundations view render unchanged". Once the driver Scenarios cite `persona-driver` and `job-driver`, `Foundations.citation_map/1` (`lib/fablebook/catalog_components/foundations.ex:623-644`) finds ten citing Scenarios for each, so the two cards replace `No Scenario cites this persona yet.` / `No Scenario cites this job yet.` with a `Citing Scenarios` heading and ten links each.
**Why it happens:** LOGCANON-03 requires persona and job cards to link to the Scenarios that cite them; the driver citations are the first ones.
**How to avoid:** treat this as intended product behavior and record it. Keep the pinned Foundations counts unchanged and assert them: 12 glossary rows, 2 personas, 2 jobs, 8 contrast rows, 24 difference rows, 7 role rows, `Files checked` 5, `Provenance entries` 30 (`hosts/operator/test/catalog_ui_test.exs:788-809`). Do **not** append rows to `known-source-differences` — the 24-row assertion and its contract must stay untouched.
**Warning signs:** a plan task that tries to "keep Foundations identical" by not passing citations, which would contradict LOGCANON-03.

### Pitfall 8: The three wrong stop pointers
**What goes wrong:** the UI-SPEC's Citations paragraph says `driver_next_stop` cites `/stops/0`, `driver_many` cites `/stops/3` and `driver_boundary` cites `/stops/6`. The pinned records' `stops` array is `0 stp-0101, 1 stp-0102, 2 stp-0107, 3 stp-0108, 4 stp-0109, 5 stp-0212, 6 stp-0213, 7 stp-0214, 8 stp-0241`. So `/stops/0` is `stp-0101` (seq 1, null address), `/stops/3` is `stp-0108` (seq 8) and `/stops/6` is `stp-0213` (seq 13) — none is the stop each Scenario depicts.
**Why it happens:** the UI-SPEC was written from the case's `stopIds` rather than the array index.
**How to avoid:** cite `/stops/2` for `stp-0107` (next stop), `/stops/5` for `stp-0212` (many) and `/stops/8` for `stp-0241` (boundary). `/shipments/0` is `LGX-0417-DE` and is correct. `/display/status` exists and is correct.
**Warning signs:** a reviewer resolving a pointer to a different stop.

### Pitfall 9: The source scan does not cover the new component files
**What goes wrong:** `test/fablebook/storybook_value_lint_test.exs` globs `hosts/operator/storybook/*.ex` only — `[VERIFIED: test/fablebook/storybook_value_lint_test.exs:15]` — with patterns for `#hex`, `rgba?`, `hsla?`, `<n>px`, `<n>rem`. The new component modules live under `hosts/operator/lib/operator_host/components/` and are outside that glob.
**Why it happens:** Phase 29 wrote the lint for the board, whose component and Story share one file under `storybook/`.
**How to avoid:** `driver_app_test.exs` must scan the three component modules and the Story module itself for the same patterns plus `style=`, `phx-`, `JS.`. Prose in the Story may spell units with a space (`56 px`, `88 percent`) — the `px` pattern requires digits immediately followed by `px`, so a space defeats it.
**Warning signs:** a raw `17px` inside a driver component passes CI.

### Pitfall 10: `test/contract/style_attr_test.exs` does not cover host code either
**What goes wrong:** the contract test scans `Path.wildcard("lib/**/*.{ex,heex}")` from the repo root — root `lib/`, not `hosts/`. Driver components under `hosts/operator/lib/` are invisible to it, so "the contract must pass unchanged" is trivially true and proves nothing about the driver markup.
**Why it happens:** the contract is a library guard.
**How to avoid:** the driver test's own `refute fragment =~ ~r/\bstyle\s*=/` over every rendered driver fragment is the real guard (the board test does this at `dispatch_board_test.exs:387-402` and `:647-660`). Leave the contract test untouched (ADR 0021 spirit).
**Warning signs:** assuming green means covered.

### Pitfall 11: The `completed` avoid word
**What goes wrong:** a driver screen that renders "Stop completed" or "Completed" fails `canon_copy_test.exs`, because `delivered` avoids `completed`.
**Why it happens:** the source case is called `case-driver-stop-completed`, so the word is tempting in copy.
**How to avoid:** the visible copy is `Delivered` (status word) and the composed label `Stop 7 of 12`; the Scenario title "Stop completed" and the tag `case-driver-stop-completed` never render in the canvas fragment.
**Warning signs:** `retired wording` failure naming `completed`.

## Code Examples

Verified patterns from the existing codebase, which the driver should mirror.

### Story subject, tier, section, state classes, waiver
```elixir
use Fablebook.Story,
  subject: &OperatorHost.Components.DispatchBoard.board/1,
  tier: :screen,
  section: "Operator console",
  state_classes: [:happy, :empty, :loading, :error, :long, :intl, :many,
                  :boundary, :failed, :bulk_selected, :bulk_done, :one],
  waiver: %{
    reason:
      "The pinned source declares no one-row console case; the boundary case is the nearest single-row evidence and is already distinct.",
    states: [:one]
  }
```
Source: `hosts/operator/storybook/dispatch_board.ex:220-242`.

### Citation helper with the first pointer as the case
```elixir
defp citation(pointer) do
  %{
    path: @source_file,
    pointer: pointer,
    section: "Dispatch board — JSON Pointer #{pointer}",
    url: @source_url
  }
end
```
Source: `hosts/operator/storybook/dispatch_board.ex:531-538`.

### Board CSS extraction (the helper the driver must not break)
```elixir
defp board_css do
  [_before, board] = String.split(File.read!(@app_css), ".lx-board {", parts: 2)
  ".lx-board {" <> board
end
```
Source: `hosts/operator/test/dispatch_board_test.exs:822-825`; identical at `hosts/operator/test/canon_conformance_test.exs:140-143`.

### Identity-stripped pairwise hash
```elixir
hashes =
  Enum.map(scenarios, fn scenario ->
    assert {:ok, iodata} = Render.render(scenario, %{}, :canvas)
    markup = iodata |> IO.iodata_to_binary() |> strip_identity()
    key = scenario.story_id <> "/" <> scenario.id
    {key, Base.encode16(:crypto.hash(:sha256, markup), case: :lower)}
  end)

values = Enum.map(hashes, &elem(&1, 1))
assert length(Enum.uniq(values)) == length(values)
```
```elixir
defp strip_identity(markup) do
  Regex.replace(~r/\sdata-(?:case-id|state|source-ref|screen)="[^"]*"/, markup, "")
end
```
Source: `hosts/operator/test/dispatch_board_test.exs:736-745,794-796`.

### Coverage assertion shape
```elixir
assert catalog.coverage.citations.status == :ok
assert catalog.coverage.citations.waived == 2
assert catalog.coverage.orphan_personas == []
assert catalog.coverage.uncovered_jobs == []

assert [driver] =
         Enum.filter(catalog.coverage.sections, &(&1.section == "Driver app"))

assert driver.gaps == []
assert :bulk_selected in driver.waived
assert :bulk_done in driver.waived
```
Adapted from `hosts/operator/test/dispatch_board_test.exs:753-780`.

### CSS declaration reader (reuse, do not rewrite)
```elixir
defp css_declarations(css, selector, property) do
  rule_pattern = Regex.compile!("#{Regex.escape(selector)}[^{}]*\\{([^{}]*)\\}", "s")
  declaration_pattern =
    Regex.compile!("(?:^|[;\\n])\\s*#{Regex.escape(property)}\\s*:\\s*([^;]+);")
  Regex.scan(rule_pattern, css)
  |> Enum.flat_map(fn [_, declarations] ->
    Regex.scan(declaration_pattern, declarations, capture: :all_but_first) |> List.flatten()
  end)
  |> Enum.map(&String.trim/1)
end
```
Source: `hosts/operator/test/dispatch_board_test.exs:852-864`.

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Board-only Story with a board-specific `board_css/0` | Section-scoped Stories (`section:`) with per-section coverage | Phase 28 | The driver Story needs no new navigation or coverage code; only the section string and the Story's declared classes. |
| A board-only source lint over `hosts/operator/storybook/*.ex` | Same lint, plus the driver test's own component scan | Phase 29 | The lint's glob does not reach `hosts/operator/lib/`; the driver test must cover the components. |
| Foundations showing `No Scenario cites this persona yet.` for the driver | Foundations linking the ten citing driver Scenarios | Phase 30 | Intended LOGCANON-03 behavior; the 24-row difference table and every count stay unchanged. |

**Deprecated/outdated:** none introduced by this phase. The UI-SPEC's "Foundations gain no visual change" and "`Driver app` appears once" sentences are the two statements to reconcile (Open Questions Q1, Q2).

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | The UI-SPEC's `/stops/0`, `/stops/3`, `/stops/6` pointers are transcription errors and the intended pointers are `/stops/2`, `/stops/5`, `/stops/8`. | Pitfall 8, Source data | Citations resolve to the wrong stop; a reviewer reading the pointer finds a different address. Low functional risk, honesty risk (ADR 0010). |
| A2 | Declaring `stop_screen` in the Book's `components` list is intended, accepting the `operator_book.ex` line shift and a `components.json` change. | Pitfall 4, Pitfall 5, Open Q1 | If not intended, the manifest and the reload pin stay untouched and the Components tree gains no `Driver app` group. |
| A3 | The Foundations persona/job cards gaining `Citing Scenarios` lists is acceptable and is the only Foundations change. | Pitfall 7, Open Q2 | If the owner wanted Foundations byte-identical, the driver citations could not feed the cards, contradicting LOGCANON-03. |
| A4 | The driver components may compile into the host's production build (they live under `lib/`). | Project structure | If the owner wants them dev/test-only, they would have to move under `storybook/`, contradicting the locked location decision. |
| A5 | Driver scenarios are never bundled, so the strict `OperatorHost.Bundle` sanitizer policy stays as-is. | Anti-patterns | If someone later bundles a driver Scenario, the sanitizer rejects `button` and every `data-*` attribute. |
| A6 | The UI-SPEC's Scenario `desc` strings are authored situation text, not source copy, so slight paraphrase against the case descriptions is acceptable. | Source data | Low: `desc` is required metadata and is not rendered in the canvas. |

## Open Questions (RESOLVED)

1. **(RESOLVED)** **What is the declared component `id` for `stop_screen`, and does `Driver app` appear once or twice?** Resolution: `30-01` declares `id: "driver_app"`, `section: "Driver app"`, `tier: :screen`, so `component_label/1` equals the Section title, the heading is suppressed and `Driver app` appears once. No navigation code is added.
   - What we know: the UI-SPEC says "Only `stop_screen` is declared in the Book's `components` list" and that the section heading is suppressed "because the Story label equals the Section title (`component_section_heading?/2`), so `Driver app` appears once". The code suppresses the heading only when `String.downcase(section) != String.downcase(component_label(entry))` is false — `[VERIFIED: lib/fablebook/catalog_components.ex:160-164]` — and `component_label/1` strips a `_screen` suffix then humanizes — `[VERIFIED: lib/fablebook/catalog_components.ex:190-194]`. With `id: "stop_screen"` the label is `Stop`, so the heading **is** shown (`Driver app` h3 plus a `Stop` entry), and `Driver app` also appears as the Story title in the sidebar's Journeys list.
   - What's unclear: the UI-SPEC never states the component `id`.
   - Recommendation: declare `id: "driver_app"`, `section: "Driver app"`, `tier: :screen`, `subject: %{module: OperatorHost.Components.StopScreen, function: :stop, arity: 1}`. Then `component_label` is `Driver app`, the heading is suppressed, and the UI-SPEC's stated visual outcome holds. If the planner prefers id `stop_screen`, accept the h3 and drop any "appears once" assertion. Do not add navigation code either way.

2. **(RESOLVED)** **Does "Foundations renders unchanged" need to be narrowed in the plan?** Resolution: yes — `30-03` records the narrow change (the two driver cards gain ten citing links each; forty-four total with the dispatcher cards) as intended LOGCANON-03 behavior, and asserts the unchanged counts and the 24-row difference table.
   - What we know: the driver citations make the two cards render `Citing Scenarios` with ten links each. Every pinned count and the 24-row difference table are unaffected.
   - What's unclear: whether the owner meant "Foundations is out of scope" (true) or "Foundations output is byte-identical" (false).
   - Recommendation: record the narrow change in the plan and in the `Recorded-Output-Change:` trailer as intended LOGCANON-03 behavior, and assert the unchanged counts.

3. **(RESOLVED)** **Should `driver_app_test.exs` be added to `bin/verify_operator_host`?** Resolution: yes — `30-01` adds it to the second `mix test` list beside `dispatch_board_test.exs`, so the driver checks run in `core:3` and `floor:3`.
   - What we know: the script runs two explicit `mix test` invocations with file lists (`bin/verify_operator_host:7-8`), and `test/contract/ci_scripts_test.exs` pins only the dispatcher's command list, not the script's internal file list.
   - What's unclear: nothing material.
   - Recommendation: yes — add it to the second list beside `dispatch_board_test.exs`. Otherwise the new test only runs locally.

4. **(RESOLVED)** **How should the driver's 17/20/24 px type and 2/160/440/640 px geometry be verified?** Resolution: a driver-scoped allowlist test in `30-01` (type ∈ 16/17/20/24, weights ∈ 400/600, `min-height` ∈ 56/640, radius ∈ 2px or `var(--lx-radius-driver)`, lane square 12px) plus the `height: 160px` signature assertion in `30-02`; `canon_conformance_test.exs` is not extended and no tokens are added.
   - What we know: `canon_conformance_test.exs`'s rendered-value check uses the canon's typography sizes (`56/28/16/13/12`) and dimensions, so `17px` would be a violation there. The driver's values are the source's declared density, not canon tokens.
   - What's unclear: whether the owner wants a driver-specific allowlist test or a canon token addition.
   - Recommendation: a driver-scoped allowlist test (type ∈ 16/17/20/24, weights ∈ 400/600, `min-height` targets ∈ 56px, radius ∈ 8px, lane square 12px, signature 160px) asserted over the driver CSS only. Do not extend `canon_conformance_test.exs` and do not add tokens.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / Mix | All host work | ✓ | floor 1.18 lane and latest lane both run this suite in CI | — |
| `hosts/operator` deps | Compile and test | ✓ | resolved by `mix deps.get --check-locked` in `core:3`/`floor:3` | — |
| Pinned Logistify records | Source data transcription | ✓ | `.cache/brand_sources/logistify-brand/records/logistify/logistify-records.json` (v1.0, commit `6189eb2`) | `bin/fetch_brand_sources` re-fetches from the lock |
| `BRAND.md` driver sections | Copy and geometry authority | ✓ | `.cache/brand_sources/logistify-brand/BRAND.md:794-824` | — |
| Playwright / browsers | Not used in Phase 30 | ✓ | `phoenix_test_playwright == 0.19.0`, test-only | Phase 31 owns the browser proof; Phase 30 is `not-run` there |

**Missing dependencies with no fallback:** none.
**Missing dependencies with fallback:** none.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | ExUnit (root and `hosts/operator`); no browser runner in this phase |
| Config file | root `mix.exs`, `hosts/operator/mix.exs`, `hosts/operator/config/test.exs` |
| Quick run command | `cd hosts/operator && MIX_ENV=test mix test test/driver_app_test.exs --warnings-as-errors` |
| Full suite command | `bin/verify_operator_host` (host), `mix ci` (root), `bin/verify_canon --check-canon` (lint) |

### Phase Requirements → Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| SHOWCASE-04 | Ten Scenarios render through `StopScreen.stop/1` with the source copy, the 440 px column, 16/17/20/24 px type, 56 px targets, container queries | unit/structural | `cd hosts/operator && MIX_ENV=test mix test test/driver_app_test.exs --warnings-as-errors` | ❌ Wave 0 (new file) |
| SHOWCASE-04 | Driver CSS uses only canon role values; Signal only in the lane rule; zero Steel; no Secondary text; driver block before `.lx-board {` | structural (CSS parse) | same file | ❌ Wave 0 |
| SHOWCASE-05 | Every state class is a Scenario or the `bulk_selected`/`bulk_done` waiver; `gaps == []` | structural (catalog) | same file | ❌ Wave 0 |
| SHOWCASE-05 | The ten Scenarios render the source's declared copy and visibly distinct data | structural | same file | ❌ Wave 0 |
| SHOWCASE-06 | Every driver Scenario cites `persona-driver` and `job-driver`; first pointer `/cases/N` | structural | same file | ❌ Wave 0 |
| SHOWCASE-06 | No two driver Scenarios render identically (identity-stripped SHA-256) | structural | same file | ❌ Wave 0 |
| SHOWCASE-06 | `orphan_personas == []` and `uncovered_jobs == []` | structural | `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs test/canon_test.exs` | ✅ existing (expectations updated) |
| Copy | All ten Driver app Scenarios scan clean for retired wording and `thisNotThat` | structural | `cd hosts/operator && MIX_ENV=test mix test test/canon_copy_test.exs` | ✅ existing (new scope test) |
| Source lint | No raw hex/rgb/hsl/px/rem in the driver Story module | structural | `mix test test/fablebook/storybook_value_lint_test.exs` | ✅ existing (glob already covers the Story file) |
| Component lint | No raw hex/rgb/hsl/px/rem, `style=`, `phx-`, `JS.` in the three driver component modules | structural | `cd hosts/operator && MIX_ENV=test mix test test/driver_app_test.exs` | ❌ Wave 0 |
| Recorded outputs | Manifest fixtures current; compiled IDs match the pin; reload position pin current | structural | `cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check`; `bin/verify_operator_host_prod` | ✅ existing (fixtures + pins regenerated) |
| Existing board | Board's ten Scenarios and the two legacy recovery Scenarios render unchanged | structural | `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs test/canon_conformance_test.exs` | ✅ existing |
| Browser proof | Geometry, fonts ready, zero console/page errors in a real browser | e2e | Phase 31 `e2e` leg | **not-run in Phase 30** |

### Sampling Rate
- **Per task commit:** `bin/pre_push` (root format, warnings-as-errors compile, `credo --strict`, xref cycles, `bin/verify_canon --check-canon`, change-scoped tests) plus `cd hosts/operator && mix compile --warnings-as-errors` and the focused host test.
- **Per wave merge:** `cd hosts/operator && MIX_ENV=test mix test test/driver_app_test.exs test/dispatch_board_test.exs test/canon_conformance_test.exs test/canon_copy_test.exs test/canon_test.exs --warnings-as-errors` and `bin/verify_operator_host`.
- **Phase gate:** `mix ci`, `bin/verify_operator_host`, `bin/verify_canon --check-canon` green on the exact head; the browser leg is Phase 31 and stays `not-run`.

### Wave 0 Gaps
- [ ] `hosts/operator/test/driver_app_test.exs` — the structural, conformance, coverage, citation and pairwise-hash checks for SHOWCASE-04/05/06.
- [ ] A Driver app scope test inside `hosts/operator/test/canon_copy_test.exs` (existing file, additive test).
- [ ] `hosts/operator/lib/operator_host/components/` — the directory and three modules (implementation, not test infrastructure).
- [ ] No framework install is needed; `ExUnit` and every helper already exist.

## Security Domain

`security_enforcement` is enabled (`security_asvs_level: 1`). The driver screens are static presentational markup; the risk surface is small but real.

### Applicable ASVS Categories
| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | The catalog is a local dev-only surface (ADR 0027 keeps the HTTP adapter development-only). |
| V3 Session Management | no | No new session state; the host's existing session and CSRF token are unchanged. |
| V4 Access Control | no | No new route; the canvas route is generic per story/scenario. |
| V5 Input Validation | yes | All driver strings are literal Elixir data compiled into the module; no user input reaches the markup. HEEx auto-escapes every interpolation; never call `Phoenix.HTML.raw/1`. |
| V6 Cryptography | no | Nothing to hand-roll. |

### Known Threat Patterns for this stack
| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Stored XSS via a source-derived string rendered with `raw/1` | Tampering | Never call `Phoenix.HTML.raw/1`; HEEx escaping is the guard. The board test proves the pattern with a hostile shipment label (`dispatch_board_test.exs:404-417`); mirror it for a driver attribute if convenient. |
| CSP bypass through an inline style or script | Tampering | No `style=`, no `<style>`, no `phx-*`, no `JS.*`; the driver test refutes all four over every rendered fragment. The host CSP (`OperatorHost.SecurityHeaders`) stays in force. |
| Attribute injection into `data-*` values | Tampering | Values are literal atoms/strings from the Scenario, and HEEx escapes attribute values. |
| Retired or off-brand wording reaching users | (product risk, not STRIDE) | `canon_copy_test.exs` scans rendered text and accessible names. |
| Signal orange used as a status | (brand rule) | Only the lane's `[data-stop="next"]` rule may use `--lx-signal`; the driver test asserts zero Signal in markup outside the decorative lane square and zero Signal outside that one rule. |

## Sources

### Primary (HIGH confidence)
- `hosts/operator/storybook/dispatch_board.ex` — the component/Story template, `citation_pointer/1`, inert buttons, waiver shape, source commit/file/url constants.
- `hosts/operator/storybook/operator_book.ex` — the Book declaration, `components` list, `DispatcherRecovery` Story, `JourneyPreview.session/1`.
- `hosts/operator/test/dispatch_board_test.exs` — `board_css/0`, `strip_identity/1`, pairwise hash, coverage assertions, CSS readers, negative controls.
- `hosts/operator/test/canon_conformance_test.exs` — declaration-block and rendered-board conformance, `declaration_blocks/1`, Signal-absence.
- `hosts/operator/test/canon_test.exs` — canon assertions and the driver orphan/uncovered expectation.
- `hosts/operator/test/catalog_ui_test.exs` — Section grouping, Foundations counts and order, empty-state sentences.
- `hosts/operator/test/catalog_reload_test.exs` — the `position == 35` pin.
- `hosts/operator/test/operator_host_test.exs` — chrome CSS scale allowlist and the `.operator-preview {` split.
- `hosts/operator/test/bundle_test.exs`, `hosts/operator/test/generic_bundle_test.exs` — manifest currency, the fixed bundle selector, the two bundled Scenarios.
- `hosts/operator/storybook/operator_bundle.ex` — the strict sanitizer policy.
- `hosts/operator/test/canon_copy_test.exs` — retired-wording derivation, `scan_scenarios/2`, the `load` exception.
- `lib/fablebook/story.ex` — `@story_option_keys`, `@scenario_option_keys`, `@state_classes`, id derivation, waiver validation.
- `lib/fablebook/catalog.ex` — `coverage/2`, `section_coverage/1`, `citation_findings/3`, `build_components/3`.
- `lib/fablebook/catalog_components.ex` — `entry_section/1`, `component_section_heading?/2`, `component_label/1`.
- `lib/fablebook/catalog_components/foundations.ex` — `citation_map/1`, `citations/1`, the pinned section structure.
- `lib/fablebook/manifest.ex` — `render_evidence/1` (mode only), `project_story_scenarios/3`, source line projection.
- `lib/fablebook/render.ex` — `mode/1`, `render_data/3`, `Slots.build/1`.
- `lib/fablebook/rules.ex` — the four rule ids and `evaluate/3`.
- `lib/mix/tasks/compile.fablebook.ex` — subject classification, one-subject-per-Story, duplicate scenario ids.
- `hosts/operator/storybook/mix/tasks/fablebook.manifest.ex` — write/check target directory.
- `hosts/operator/priv/static/assets/app.css` — the reduced-motion block, `.lx-board {` at line 268, the 23 `--lx-*` roles.
- `bin/verify_operator_host`, `bin/verify_operator_host_prod`, `bin/verify_ci_hosts`, `bin/pre_push`, `.github/workflows/ci.yml`.
- `test/fablebook/storybook_value_lint_test.exs`, `test/contract/style_attr_test.exs`, `test/contract/canon_source_test.exs`, `test/contract/host_asset_consumption_test.exs`, `test/contract/ci_scripts_test.exs`.
- Pinned source: `.cache/brand_sources/logistify-brand/records/logistify/logistify-records.json` (cases 21-31, `copy`, `stops`, `shipments`, `display`, `flows` 0 and 1); `.cache/brand_sources/logistify-brand/BRAND.md:143-152,617-646,794-824`.
- Canon: `hosts/operator/design/brand/tokens/logistify.tokens.json` (Signal `#F0501E`, `dimension.row-height.driver-app` 56px, `dimension.radius.driver-app` 8px, `dimension.text-min.driver-app` 16px, typography 56/28/16/13/12), `hosts/operator/design/brand/glossary/*.md`, `hosts/operator/design/product/{personas,jobs,sections}/*.md`, `hosts/operator/design/product/waivers.json`.
- Project rules: `CLAUDE.md`, `.claude/CLAUDE.md`, `docs/adr/{0002,0003,0007,0012,0021,0024}.md`, `.planning/VERIFICATION.md`, `.planning/references/OWNER-UX-FEEDBACK.md`, `.planning/phases/29-*/29-PATTERNS.md`, `29-VERIFICATION.md`, `.planning/config.json`.

### Secondary (MEDIUM confidence)
- The UI-SPEC's own Scenario table, state-by-state contract and conformance contract — authoritative as the approved design contract, but three statements (stop pointers, Foundations unchanged, `Driver app` appears once) conflict with the code and records (Pitfalls 7, 8; Open Questions 1, 2).

### Tertiary (LOW confidence)
- None. No claim in this research rests on training knowledge alone.

## Source Data Reference (for the executor)

The pinned records are local and readable. Everything the UI-SPEC fixes is confirmed; the table below records what is verified, and the three corrections.

| Scenario | Case | `changing` | Declared copy | Data to render |
|----------|------|-----------|---------------|----------------|
| `driver_next_stop` | `/cases/21` `case-driver-next-stop` | `{listState: "loaded", currentStopSeq: 7}` | `driver-next-label`, `driver-next-address`, `driver-next-instruction`, `driver-complete`, `driver-report` | `stp-0107` = `/stops/2`: seq 7, address `Rue de la Gare 4, Lyon`, `handOverPallets: 3`, `shipmentIds: ["LGX-0417-DE"]`; `/shipments/0` = `LGX-0417-DE`, 412 kg, 6 pallets |
| `driver_completed` | `/cases/23` `case-driver-stop-completed` | `{listState: "loaded", currentStopSeq: 8}` | `copy: []`, `illustration: null`, `notDrawn` | Same stop 7 data; label composed as `Stop 7 of 12`; status word `Delivered` (flow 0 step 2 outcome) |
| `driver_empty` | `/cases/25` | `{listState: "empty"}` | `driver-empty-title`, `driver-empty-hint` | none |
| `driver_loading` | `/cases/26` | `{listState: "loading"}` | `driver-loading` | none |
| `driver_offline` | `/cases/27` | `{listState: "error"}`, `simulation.network: "offline"` | `driver-offline-title`, `driver-offline-hint`, `driver-offline-action` | none |
| `driver_long` | `/cases/28`, `language: "de"` | `{listState: "loaded"}` | `driver-de-1`, `driver-de-2`, `driver-de-action` | none |
| `driver_many` | `/cases/29`, actor `drv-05` | `{listState: "loaded", currentStopSeq: 12}` | `driver-many-label` | `stp-0212` = `/stops/5`: seq 12, address `Rue de la Gare 4, Lyon` |
| `driver_boundary` | `/cases/30`, actor `drv-05` | `{listState: "loaded", currentStopSeq: 41}` | `driver-boundary-label`, `driver-boundary-title`, `driver-boundary-hint` | `stp-0241` = `/stops/8`: seq 41, `address: null` |
| `driver_hand_over` | `/cases/22` | `{listState: "loaded", currentStopSeq: 7}` | `driver-sign-title`, `driver-sign-summary`, `driver-confirm`, `driver-back` | `stp-0107` |
| `driver_failed_stop` | `/cases/24` | `{listState: "loaded", currentStopSeq: 7}` | `driver-failed-title`, `driver-failed-1`..`4` | `stp-0107` |
| (waiver) | `/cases/31` `case-driver-bulk` | `{listState: "loaded"}` | `driver-bulk-title` = `One at a time.`, `driver-bulk-hint` = `Bulk actions are for dispatchers.` | never rendered |

All eleven driver cases declare `scheme: "light"`, `viewport: {name: "phone", width: 440, height: 956}`, and `now: "2026-11-10T14:20:00+01:00"`, `zone: "Europe/Berlin"`.

`BRAND.md` fixes the geometry and the state prose: "Large: 56 px targets, 17 px text and 20 px for the instruction, 8 px corners"; "the address in 24 px, the instruction in 20 px"; "Text is at least 16 px; contrast is at least 7:1 for body text, and the steel link color is used only for links"; "The upcoming stops follow as a lane with square stops, the next one carries the orange unit"; and per state, "skeleton rows in Hairline, no spinner for under a second, no pulsing", "Set it at 88 percent width, never shrink the size", "Four reasons, each one tap, then the dispatcher is told. No free text while driving."

One nuance worth recording: `BRAND.md`'s motion paragraph says the **finished** stop's square fills with Signal during the 200 ms transition while "the one orange unit moves to the next stop". At rest the orange unit is on the **next** stop, which is what the UI-SPEC encodes (done = Ink, next = Signal). Do not "fix" done to Signal. Phase 30 has no motion, so the transition is out of scope.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — no new dependency; every version read from `hosts/operator/mix.exs` this session.
- Architecture and seams: HIGH — every seam read in this session with line evidence; the board is an exact analog.
- Source data: HIGH — read from the pinned records and `BRAND.md` at commit `6189eb2`.
- Pitfalls: HIGH for the code-derived ones (CSS split, lint globs, position pin, ID pin, sanitizer policy, avoid word); MEDIUM for the three UI-SPEC conflicts, which need a planning decision rather than more evidence.
- Validation architecture: HIGH — every command named exists and runs in an existing lane.

**Research date:** 2026-12-22
**Valid until:** 2027-01-21 (30 days) — the seams are stable code, but the pinned source and the UI-SPEC decisions should be re-read if Phase 31 changes the Story shape.

# Phase 30: Driver app screens - Pattern Map

**Mapped:** 2026-12-22
**Files analyzed:** 14 (5 new, 9 modified)
**Analogs found:** 14 / 14 (every file has an exact or role-match analog).
**Patterns with no analog:** 6, listed under "No Analog Found".

Every analog below is git-tracked source. `git ls-files -- <path>` was checked for
`hosts/operator/storybook/*`, `hosts/operator/test/*`, `hosts/operator/priv/static/assets/app.css`,
`bin/verify_operator_host*`. No gitignored mirror path appears in this document.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `hosts/operator/lib/operator_host/components/stop_screen.ex` (new) | component | request-response (static render) | `hosts/operator/storybook/dispatch_board.ex` lines 1-215 (component half) | exact |
| `hosts/operator/lib/operator_host/components/hand_over.ex` (new) | component | request-response | same, lines 1-215 | role-match (no second component exists today) |
| `hosts/operator/lib/operator_host/components/failed_reason.ex` (new) | component | request-response | same, lines 1-215 | role-match |
| `hosts/operator/storybook/driver_app.ex` (new) | story (declaration + literal data) | transform (literal data → `%{attrs: ...}`) | `hosts/operator/storybook/dispatch_board.ex` lines 217-614 | exact |
| `hosts/operator/test/driver_app_test.exs` (new) | test | structural / transform | `hosts/operator/test/dispatch_board_test.exs` | exact |
| `hosts/operator/priv/static/assets/app.css` (modify) | config (stylesheet) | transform | its own `.lx-board` role + rule blocks, lines 268-783 | role-match |
| `hosts/operator/storybook/operator_book.ex` (modify) | config (Book declaration) | static data | its own `components` list, lines 11-24 | exact |
| `hosts/operator/test/dispatch_board_test.exs` (modify) | test | — | its own coverage test, lines 753-780 | exact |
| `hosts/operator/test/canon_test.exs` (modify) | test | — | its own driver expectation, lines 134-138 | exact |
| `hosts/operator/test/canon_copy_test.exs` (modify) | test | transform | its own scope scan, lines 66-88, 119-193 | exact |
| `hosts/operator/test/catalog_reload_test.exs` (modify) | test | — | its own position pin, lines 385-402 | exact |
| `hosts/operator/test/fixtures/manifest/index.json` + `components.json` (regenerate) | config (recorded output) | — | regenerate, never hand-edit | exact |
| `bin/verify_operator_host` (modify) | config (script) | — | its own test-file lists, lines 7-8 | exact |
| `bin/verify_operator_host_prod` (modify) | config (script) | — | its own compiled-ID pin, line 59 | exact |

**Not expected to change** (verified in this session, so the planner can treat them as
regression checks rather than edit targets):

- `hosts/operator/test/catalog_ui_test.exs` — the Section-grouping test (`:300-317`) asserts
  `<h3>Operator console</h3>` and refutes only `<h3>Board</h3>` / `<h3>Dispatcher</h3>`; it pins
  no operator-Book component count. The Foundations counts (`:788-809`) stay unchanged.
- `test/fablebook/storybook_value_lint_test.exs` — its glob `hosts/operator/storybook/*.ex`
  already reaches the new Story file; it never reaches the component directory (see Shared
  Patterns: component lint).
- `test/contract/style_attr_test.exs` — globs root `lib/**` only; it cannot see host code, so
  the driver test's own `style=` refusal is the real guard.
- `hosts/operator/storybook/operator_bundle.ex` — driver Scenarios are never bundled, so the
  sanitizer policy (`tags:`/`attributes:` allowlists, lines 32-34) stays as-is.

---

## Pattern Assignments

### `hosts/operator/lib/operator_host/components/stop_screen.ex` (component, static render)

**Analog:** `hosts/operator/storybook/dispatch_board.ex` — the only public presentational host
component in the repo. Copy its shape; the driver adds a `screen` dispatch.

**Module header and attr declarations** (lines 1-16):

```elixir
defmodule OperatorHost.Components.DispatchBoard do
  @moduledoc false

  use Phoenix.Component

  attr(:rows, :list, required: true)
  attr(:selected_ids, :list, required: true)
  attr(:scheme, :string, required: true)
  attr(:case_id, :string, required: true)
  attr(:citations, :list, required: true)
  attr(:state, :atom, default: :happy)
  attr(:message, :map, default: nil)
  attr(:skeleton_rows, :integer, default: 0)
```

Note `@moduledoc false` on every module: the host keeps `OperatorHost.Components.*` out of
public docs even though it compiles into the prod build.

**Root identity markup** (lines 20-26) — the driver copies this exactly and adds `data-screen`:

```heex
<div
  class="lx-board"
  data-state={@state}
  data-scheme={@scheme}
  data-case-id={@case_id}
  data-source-ref={citation_pointer(@citations)}
>
```

**First-citation pointer helper** (lines 195-196) — copy verbatim into every driver component
that renders a root:

```elixir
defp citation_pointer([%{pointer: pointer} | _rest]) when is_binary(pointer), do: pointer
defp citation_pointer(_citations), do: nil
```

**Inert control** (lines 79-81) — the only button form in the codebase:

```heex
<button type="button" class="lx-state-action" tabindex="-1" aria-disabled="true">
  {@message.action}
</button>
```

**Message block with an optional live role** (lines 74-84) — the driver's `offline` state maps
`role: "alert"` through the same shape; `empty` and `loading` pass no `role`:

```heex
<div :if={@message} class="lx-row lx-message-row" role="row">
  <span role="gridcell" aria-colspan="7">
    <div class="lx-state" role={@message[:role]}>
      <p class="lx-state-title">{@message.title}</p>
      <p class="lx-state-body">{@message.body}</p>
      <button type="button" class="lx-state-action" tabindex="-1" aria-disabled="true">
        {@message.action}
      </button>
    </div>
  </span>
</div>
```

**Language-tagged lines** (lines 121-125) — the driver's German lines use the same `lang`
attribute on each paragraph, and the board's long case proves it renders in source order:

```heex
<div :if={@note.kind == :long} class="lx-note-long">
  <p :for={line <- @note.lines} class="lx-note-line" lang={line.lang}>
    {line.text}
  </p>
</div>
```

**Skeleton loop** (lines 104-117 + helper 204-205) — static Hairline bars, `aria-hidden`, no
spinner. The driver's loading state reuses this idea with three bar heights:

```heex
<div :for={_ <- skeleton_slots(assigns)} class="lx-row lx-skeleton-row" role="row" aria-hidden="true">
  <span role="gridcell"><span class="lx-skeleton"></span></span>
  ...
</div>
```

```elixir
defp skeleton_slots(%{state: :loading, skeleton_rows: rows}) when rows > 0, do: 1..rows
defp skeleton_slots(_assigns), do: []
```

**Dispatch on an assign** (lines 198-214) — the board dispatches state to private helpers; the
driver's `screen` dispatch is the same idiom at the public boundary. Declare it as the first
clauses so `screen: :stop` falls through to the template:

```elixir
def stop(%{screen: :hand_over} = assigns), do: OperatorHost.Components.HandOver.hand_over(assigns)
def stop(%{screen: :failed} = assigns), do: OperatorHost.Components.FailedReason.failed_reason(assigns)
```

`Phoenix.Component` attr declarations are documentation/metadata only — passing the full assign
map through to the delegated component is safe and is how `Fablebook.Manifest` records each
component's contract.

**Delegation has no exact analog.** No host component delegates to another today. The nearest
precedent is the private-helper dispatch above (lines 198-214). Treat this as the one new
pattern in the phase and cover it with the `data-screen` assertion in the driver test.

---

### `hosts/operator/lib/operator_host/components/hand_over.ex` and `failed_reason.ex` (components, static render)

**Analog:** same file, lines 1-215.

Both are the same shape as `stop_screen.ex` minus the `screen` dispatch and the lane/status
parts. Copy:

- the module header + `use Phoenix.Component` + `@moduledoc false` (lines 1-4);
- the root identity markup with `data-screen="hand_over"` / `data-screen="failed"` (lines 20-26);
- `citation_pointer/1` (lines 195-196);
- the inert-button form for `Confirm delivery` / `Back` (lines 79-81) and for the four reason
  buttons — the driver reason buttons keep the Control Edge border rather than the board's
  dashed disabled style, which is a CSS change, not a markup change;
- `lang` on any German string (lines 121-125), though the hand-over and failed screens have none.

Do not add a second `.lx-driver` root wrapper or any nesting: each screen renders its own root
and `StopScreen.stop/1` returns the delegated component's output unchanged.

---

### `hosts/operator/storybook/driver_app.ex` (story, literal data)

**Analog:** `hosts/operator/storybook/dispatch_board.ex` lines 217-614. This is the exact
template — same file even contains both halves, so the split into `components/` and `storybook/`
is the only structural difference.

**Story declaration** (lines 220-242):

```elixir
use Fablebook.Story,
  subject: &OperatorHost.Components.DispatchBoard.board/1,
  tier: :screen,
  section: "Operator console",
  state_classes: [
    :happy, :empty, :loading, :error, :long, :intl, :many,
    :boundary, :failed, :bulk_selected, :bulk_done, :one
  ],
  waiver: %{
    reason:
      "The pinned source declares no one-row console case; the boundary case is the nearest single-row evidence and is already distinct.",
    states: [:one]
  }
```

Allowed keys are closed: `@story_option_keys [:subject, :tier, :controls, :waiver, :section,
:state_classes]` and `@scenario_option_keys [:title, :desc, :persona, :job, :twin, :state,
:group, :tags, :waiver]` (`lib/fablebook/story.ex:15,17-27`). The story id is derived from the
module's last segment (`DriverApp` → `driver_app`, `lib/fablebook/story.ex:101-105`); the
scenario id is the function name. No `id:` option exists.

The closed state-class set is `lib/fablebook/story.ex:29-45`. The driver declares exactly
`[:happy, :one, :empty, :loading, :error, :long, :intl, :many, :boundary, :failed,
:bulk_selected, :bulk_done]` — do **not** add `:denied`, `:stale` or `:huge`, because
`gaps = sort_states((applicable -- covered) -- waived)` (`lib/fablebook/catalog.ex:1211`) turns
an undeclared-coverage class into a gap.

**Source constants** (lines 244-246) — copy the three-module-attribute block verbatim; the
driver Story must pin the same commit so citations resolve:

```elixir
@source_commit "6189eb2f013496644ece948f287d69a6695c1156"
@source_file "records/logistify/logistify-records.json"
@source_url "https://github.com/szTheory/logistify-brand/blob/#{@source_commit}/#{@source_file}"
```

**Scenario: literal keyword metadata + arity-0 function returning `%{attrs: ...}`** (lines
248-273):

```elixir
@scenario title: "The dispatch board",
          desc: "Five shipments on one aligned board in light, two rows selected and the bulk bar raised.",
          persona: "persona-dispatcher",
          job: "job-dispatcher",
          group: "Board",
          state: :happy,
          tags: ["case-console-board"]
def dispatch_board do
  %{
    attrs: %{
      rows: rows(),
      selected_ids: ["LGX-0417-DE", "LGX-0421-DE"],
      scheme: "light",
      case_id: "case-console-board",
      citations: [
        %{path: @source_file, pointer: "/cases/0",
          section: "Dispatch board — JSON Pointer /cases/0", url: @source_url}
      ]
    }
  }
end
```

The first Scenario uses an inline citation literal (lines 263-270) and every later one uses the
`citation/1` helper. The driver can use `citation/1` throughout — the first pointer is simply
the first list element.

**Citation helper** (lines 531-538) — copy verbatim, changing only the section prefix:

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

Driver form: `section: "Driver app — JSON Pointer #{pointer}"`.

**State Scenario with a message and citations** (lines 282-303) — the driver's `driver_empty` /
`driver_offline` are the same shape (`state:`, `message:`, `citations:`), and `driver_loading`
mirrors `board_loading` (312-325) with `skeletons:` in place of `skeleton_rows:`.

**Private literal-data builders** (lines 540-613) — the driver's stop data belongs in private
functions, not in the `@scenario` blocks. Copy the shape:

```elixir
defp rows do
  [failed_row(), in_transit_dijon_row(), delayed_row(), delivered_row(), in_transit_strasbourg_row()]
end

defp failed_row do
  %{status: "Failed", status_class: "lx-chip-failed", id: "LGX-0417-DE", ...}
end
```

Driver equivalent: one `next_stop_data/0` (or per-state maps) built from `/stops/2`,
`/stops/5`, `/stops/8` and `/shipments/0`. The pinned records were re-read this session:
`/stops/2` is `stp-0107` (`seq` 7, `address` `Rue de la Gare 4, Lyon`, `handOverPallets` 3,
`shipmentIds` `["LGX-0417-DE"]`), `/stops/5` is `stp-0212` (`seq` 12), `/stops/8` is `stp-0241`
(`seq` 41, `address` null). This confirms the RESEARCH Pitfall 8 correction; the UI-SPEC's
`/stops/0`, `/stops/3`, `/stops/6` would resolve to `stp-0101`, `stp-0108`, `stp-0213`.

All 29 `driver-*` copy keys exist in the pinned records and were verified verbatim this
session (`driver-next-label` → `Next stop 7 of 12`, `driver-de-2` → `Rückfrage beim
Disponenten offen. Bitte anrufen.`, etc.). The eleven driver cases are `/cases/21`–`/cases/31`;
`/cases/31` (`case-driver-bulk`, copy `driver-bulk-title`/`driver-bulk-hint`) is the waiver's
evidence and is never rendered.

---

### `hosts/operator/test/driver_app_test.exs` (test, structural)

**Analog:** `hosts/operator/test/dispatch_board_test.exs`. Every helper the driver test needs
already exists there; copy them rather than inventing new ones.

**Header and module attributes** (lines 1-19):

```elixir
defmodule OperatorHost.DispatchBoardTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  alias Fablebook.{Catalog, Render}

  @endpoint OperatorHost.Endpoint
  @root "/admin/dev/fablebook"
  @board_scenario "/admin/dev/fablebook/canvas/operator/dispatch_board/dispatch_board"
  @source_file "records/logistify/logistify-records.json"
  @source_commit "6189eb2f013496644ece948f287d69a6695c1156"
  @source_url "https://github.com/szTheory/logistify-brand/blob/#{@source_commit}/#{@source_file}"
  @board_source Path.expand("../storybook/dispatch_board.ex", __DIR__)
  @app_css Path.expand("../priv/static/assets/app.css", __DIR__)
  @fonts_dir Path.expand("../priv/static/assets/fonts/logistify", __DIR__)
```

Driver form: `@driver_scenario "/admin/dev/fablebook/canvas/operator/driver_app/driver_next_stop"`,
`@driver_story Path.expand("../storybook/driver_app.ex", __DIR__)` plus
`@components_dir Path.expand("../lib/operator_host/components", __DIR__)`.

**Render helpers** (lines 812-820) — the driver test renders each Scenario by function name:

```elixir
defp render_scenario(id) do
  attrs = apply(OperatorHost.Book.DispatchBoard, String.to_atom(id), []).attrs
  render_component(&OperatorHost.Components.DispatchBoard.board/1, attrs)
end

defp render_board do
  attrs = OperatorHost.Book.DispatchBoard.dispatch_board().attrs
  render_component(&OperatorHost.Components.DispatchBoard.board/1, attrs)
end
```

`String.to_atom/1` here is test-only over a literal list, which is why it does not violate the
no-atoms-from-input rule (ADR 0004).

**CSS extraction — the ordering constraint** (lines 822-825):

```elixir
defp board_css do
  [_before, board] = String.split(File.read!(@app_css), ".lx-board {", parts: 2)
  ".lx-board {" <> board
end
```

Three files use this or an identical copy (`canon_conformance_test.exs:140-143`,
`test/contract/canon_source_test.exs`). It takes **everything after** the first `.lx-board {`,
so the driver CSS block must be inserted before that selector. The driver test should assert
the ordering directly:

```elixir
css = File.read!(@app_css)
{driver_offset, _} = :binary.match(css, ".lx-driver")
{board_offset, _} = :binary.match(css, ".lx-board {")
assert driver_offset < board_offset
```

**Identity-stripped pairwise hash** (lines 725-751 and 794-796) — copy both halves; scope the
`for` comprehension to `story.section == "Driver app"` and drop the `length(scenarios) == 12`
assertion in favour of `== 10`:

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

The regex already strips `data-screen`, which the board does not emit — that clause was written
for this phase, so no change is needed.

**Coverage assertions** (lines 753-780) — the driver test asserts its own Section and leaves
the cross-section facts to `dispatch_board_test.exs` / `canon_test.exs`:

```elixir
assert [driver] = Enum.filter(catalog.coverage.sections, &(&1.section == "Driver app"))
assert driver.gaps == []
assert :bulk_selected in driver.waived
assert :bulk_done in driver.waived

for scenario <- driver_scenarios do
  citations = MapSet.new(scenario.citations, &{&1.kind, &1.id})
  assert MapSet.member?(citations, {:persona, "persona-driver"}), scenario.id
  assert MapSet.member?(citations, {:job, "job-driver"}), scenario.id
end
```

**CSS declaration readers** (lines 798-810, 852-868) — reuse `css_declarations/3` and
`css_declaration/3` unchanged; they already parse the shapes the driver rules use:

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

defp css_declaration(css, selector, property), do: css_declarations(css, selector, property) |> List.first()
```

`state_declaration/3` (lines 798-810) is the same reader with `Enum.find`-style single capture;
either is fine for driver assertions.

**Contrast helpers** (lines 870-908) — `css_hex_color/1`, `contrast_ratio/2` and
`relative_luminance/1` are copy-paste-ready if the driver test asserts the 7:1 Ink-on-Panel and
Delivered-chip pairs. They are self-contained (no deps).

**Negative source lint** (lines 387-402) — the driver test must cover the three component
modules, which the repo-level lint cannot see:

```elixir
for text <- [source, fragment] do
  refute text =~ ~r/\bstyle\s*=/
  refute text =~ ~r/\bphx-[a-z]/
  refute text =~ ~r/#f0501e/i
  refute text =~ ~r/#ff6a3d/i
  refute text =~ ~r/\bJS\./
end

refute source =~ ~r/#[0-9a-fA-F]{6}\b/
refute source =~ "raw("
```

Extend the loop to `Enum.map([stop_screen, hand_over, failed_reason, driver_story], &File.read!/1)`
and apply `refute source =~ ~r/\b\d+(?:\.\d+)?(?:px|rem)\b/` as well, because
`test/fablebook/storybook_value_lint_test.exs:15` only globs `hosts/operator/storybook/*.ex`.

**Escaping guard** (lines 404-417) — mirror the hostile-label test with a driver string field
(e.g. `address`) to prove HEEx escaping, and never call `Phoenix.HTML.raw/1`.

**Per-state negative assertions** (lines 419-431) — the driver's `next_stop` Scenario should
refute the empty/loading/offline copy, `lx-skeleton`, `aria-busy`, `role="alert"` and
`role="status"` exactly as the happy board does.

**Driver-only CSS checks (no analog — write these fresh):**

- `declaration_blocks/1` (lines 827-834) is board-specific: its regexes are
  `\.lx-board \{…\}` and `\.lx-board\[data-scheme="dark"\] \{…\}`. The driver block is
  `.lx-driver[data-scheme="light"]`, so the driver test needs its own regex. Without it a
  non-canon hex in the driver block passes (`canon_conformance_test.exs:240-258` has the same
  blind spot).
- Type/target allowlist scoped to the driver rules: `font-size ∈ {16px, 17px, 20px, 24px}`,
  `font-weight ∈ {400, 600}`, `min-height ∈ {56px, 640px}`, `border-radius ∈ {2px, 8px}`,
  lane square `12px`, signature `160px`. Do not extend `canon_conformance_test.exs`, whose
  rendered-value check uses the canon's `56/28/16/13/12` sizes.
- Zero Steel: `refute driver_css =~ "--lx-steel"` (Steel is links-only and the driver has no
  links) and `refute fragment =~ "lx-steel"`.
- Zero `--lx-secondary` used as a `color` in driver rules.
- Signal only in the lane's next rule: count `--lx-signal` occurrences in the driver block and
  assert the rule is `.lx-driver-stop[data-stop="next"]`; `refute fragment =~ "#f0501e"`.

---

### `hosts/operator/priv/static/assets/app.css` (stylesheet)

**Analog:** its own board section, lines 259-783.

**Insertion point** — between the reduced-motion block's closing brace and `.lx-board {`
(lines 259-268). The blank line at 267 is where the driver section begins:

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

Two hard constraints on the location:

1. **After `.operator-preview {` (line 135).** `operator_host_test.exs:287-305` splits `app.css`
   at `.operator-preview {` and keeps only the prefix as `catalog_css`, then asserts
   `font-size ∈ {13,14,16,20,24}px`, `font-weight ∈ {400,600}`, and 4-multiple spacing with no
   `2px`/`6px`/`10px`. The driver's `17px`, `2px`, `160px`, `440px`, `640px` would fail all of
   those. Line 267 is inside the host-preview region, so the driver stays out of `catalog_css`
   and out of `mobile_css` (the `@media (max-width: 767px)` block at 248-257).
2. **Before `.lx-board {` (line 268).** See the `board_css/0` split above.

**Role declaration block** (lines 268-304) — the driver copies the light values it needs into
its own block and adds `--lx-signal`:

```css
.lx-board {
  --lx-paper: #f4f6f8;
  --lx-panel: #ffffff;
  --lx-ink: #1b222c;
  --lx-secondary: #566170;
  --lx-steel: #2d4f7c;
  --lx-focus: var(--lx-steel);
  --lx-hairline: #c9d1da;
  --lx-control-edge: #7c8795;
  --lx-status-delivered-text: #1a6f49;
  --lx-status-delivered-chip: #dcefe5;
  --lx-space-1: 4px;
  --lx-space-2: 8px;
  --lx-space-3: 12px;
  --lx-space-4: 16px;
  --lx-radius-console: 4px;

  container: lx-board / inline-size;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border: 1px solid var(--lx-hairline);
  border-radius: var(--lx-radius-console);
  background: var(--lx-paper);
  color: var(--lx-ink);
  font-family: "Archivo", system-ui, sans-serif;
  font-size: 13px;
  line-height: 1.4;
}
```

The driver's `.lx-driver[data-scheme="light"]` block declares the same shared roles (so a drift
test can compare them to the board's light block), the four space values, and
`--lx-signal: #f0501e` — the only new role in the phase. `--lx-radius-console` is 4px and does
not match the driver's 8px corner; declare a driver-local `--lx-radius-driver: 8px` inside the
driver block rather than changing the board role.

**Container query** (lines 750-783) — the board uses `@container lx-board` at two widths and
refutes `@media` (`dispatch_board_test.exs:328-345`). The driver uses one query at 360px:

```css
@container lx-board (width < 560px) {
  .lx-rail {
    display: none;
  }

  .lx-note-row {
    grid-template-columns: minmax(0, 1fr);
  }
}
```

**Status chip pair** (lines 517-546) — the driver's `Delivered` chip reuses the exact role
names, so a drift test can assert the pair is unchanged:

```css
.lx-chip {
  display: inline-block;
  padding: var(--lx-space-1) var(--lx-space-2);
  border-radius: var(--lx-radius-console);
  font-size: 13px;
  font-weight: 600;
  line-height: 18px;
  letter-spacing: 0;
  white-space: nowrap;
}

.lx-chip-delivered {
  color: var(--lx-status-delivered-text);
  background: var(--lx-status-delivered-chip);
}
```

**Skeleton bar** (lines 644-649) — the driver's loading bars are the same treatment with three
heights (24/20/56px):

```css
.lx-skeleton {
  display: block;
  height: 10px;
  border-radius: 2px;
  background: var(--lx-hairline);
}
```

**Inert secondary action** (lines 621-637) — the board's disabled variant is dashed + Secondary
text; the driver deliberately does **not** copy that (UI-SPEC: inert buttons keep their enabled
appearance, Ink text, Control Edge border). Copy only the geometry:

```css
.lx-state-action {
  align-self: flex-start;
  padding: var(--lx-space-1) var(--lx-space-3);
  border: 1px solid var(--lx-control-edge);
  border-radius: var(--lx-radius-console);
  background: transparent;
  color: var(--lx-ink);
  font-family: inherit;
  font-size: 13px;
  font-weight: 600;
}
```

---

### `hosts/operator/storybook/operator_book.ex` (Book declaration)

**Analog:** its own `components` list, lines 11-24.

```elixir
components: [
  %{
    id: "dispatch_board",
    subject: %{module: OperatorHost.Components.DispatchBoard, function: :board, arity: 1},
    tier: :screen,
    section: "Board"
  },
  %{
    id: "dispatcher_screen",
    subject: %{module: Fablebook.Render, function: :operator_content, arity: 1},
    tier: :screen,
    section: "Dispatcher"
  }
],
```

Add exactly one entry. Per RESEARCH Open Question 1 and the UI-SPEC's "`Driver app` appears
once", use:

```elixir
%{
  id: "driver_app",
  subject: %{module: OperatorHost.Components.StopScreen, function: :stop, arity: 1},
  tier: :screen,
  section: "Driver app"
}
```

Why the id matters: `entry_section/1` prefers the citing Story's section
(`lib/fablebook/catalog_components.ex:184-187`), and `component_section_heading?/2` suppresses
the h3 only when the section equals `component_label/1`, which strips a `_screen` suffix then
humanizes (`:160-164`, `:190-194`). With `id: "driver_app"` the label is `Driver app`, so the
heading is suppressed. With `id: "stop_screen"` the label is `Stop` and an `<h3>Driver app</h3>`
appears — acceptable, but then drop any "appears once" assertion.

**Consequences that must be planned as recorded-output changes:**

- The `components` list grows by the six-line entry shown above, shifting `use Fablebook.Story,` in
  `OperatorHost.Book.DispatcherRecovery` (currently line 35). See the reload-pin assignment.
- `hosts/operator/test/fixtures/manifest/components.json` gains a component row.
- `OperatorHost.Components.StopScreen` compiles into the **prod** build because
  `elixirc_paths(:prod)` is `["lib"]` (`hosts/operator/mix.exs:32-38`). The prod boundary probe
  forbids only `OperatorHost.Book*`, `OperatorHost.BookReload`, `Mix.Tasks.Fablebook.Bundle`
  and `OperatorHost.Bundle` — `OperatorHost.Components.*` is allowed, so this is intended.

---

### `hosts/operator/test/dispatch_board_test.exs` (test, two expectations)

**Analog:** its own coverage test, lines 753-780.

Change exactly two values and nothing else in that test:

```elixir
assert catalog.coverage.citations.status == :ok
assert catalog.coverage.citations.waived == 2
assert catalog.coverage.orphan_personas == []      # was ["persona-driver"]
assert catalog.coverage.uncovered_jobs == []       # was ["job-driver"]
```

Do not touch `citations.waived == 2` — those waivers come from the `phase12_controls_demo`
fixture Scenarios. Do not touch `operator.gaps == []` or `:one in operator.waived`.

This is a host test, not `test/contract/**`, so editing it in the implementation PR is allowed
(ADR 0021 applies to contract tests only).

---

### `hosts/operator/test/canon_test.exs` (test, one expectation + rename)

**Analog:** lines 134-138.

```elixir
test "the driver prerequisite is reported as orphan and uncovered, not a build failure" do
  assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
  assert catalog.coverage.orphan_personas == ["persona-driver"]
  assert catalog.coverage.uncovered_jobs == ["job-driver"]
end
```

Both values become `[]`, and the test name must describe the new truth (the driver persona and
job are now cited). Leaving the old name would state something false (ADR 0010).

---

### `hosts/operator/test/canon_copy_test.exs` (test, one new scope test)

**Analog:** its own scope scan, lines 66-88, plus the helpers at 119-193.

The existing test asserts `length(scenarios) == 12` and that every scenario's `story_id` is in
`["dispatch_board", "dispatcher_recovery"]`. Add a **separate** test for the Driver app scope
rather than widening that one, so the operator assertion keeps its meaning:

```elixir
defp operator_scenarios(catalog) do
  for story <- catalog.stories,
      story.section == @operator_section,
      scenario <- story.scenarios,
      do: scenario
end
```

Driver form: `story.section == "Driver app"`, `assert length(scenarios) == 10`, then
`assert {checked, []} = scan_scenarios(scenarios, forbidden_terms(catalog))`.

The scan machinery is copy-paste-ready and needs no change:

```elixir
defp scan_scenarios(scenarios, forbidden) do
  rendered = Enum.map(scenarios, fn scenario -> {scenario.id, scenario_strings(scenario)} end)
  checked = rendered |> Enum.map(fn {_id, strings} -> length(strings) end) |> Enum.sum()
  {checked, find_violations(rendered, forbidden)}
end

defp scenario_strings(scenario) do
  {:ok, iodata} = Render.render(scenario, %{}, :canvas)
  markup = IO.iodata_to_binary(iodata)
  {:ok, tokens} = Fablebook.HTML.Tokenizer.tokenize(markup)

  tokens
  |> Enum.flat_map(&token_strings/1)
  |> Enum.reject(&(String.trim(&1) == ""))
  |> Enum.map(&normalize/1)
end
```

`@accessible_names ~w(aria-label title placeholder alt value)` (line 7) means the scan already
covers accessible names on driver markup.

**Copy risk:** `delivered`'s avoid list is `[completed, fulfilled]`, and the source case id is
`case-driver-stop-completed`. The word `completed` must never render. The Scenario id
`driver_completed`, its title `Stop completed` and the tag `case-driver-stop-completed` are safe
because titles and tags are not in the canvas fragment. The visible status word is `Delivered`.

---

### `hosts/operator/test/catalog_reload_test.exs` (test, one position pin)

**Analog:** lines 385-402.

The fixture pins a duplicate-subject diagnostic at `diagnostic.position == 35` for
`operator_book.ex`, and the same number appears twice in the sorted tuple list:

```elixir
assert Enum.any?(owner_diagnostics, fn diagnostic ->
         diagnostic.file =~ "operator_book.ex" and diagnostic.position == 35
       end)
```

```elixir
{
  "storybook/operator_book.ex",
  35,
  "Story OperatorHost.Book.DispatcherRecovery claims component subject ..."
}
```

Adding the six-line component entry to `__fablebook_book__/0`'s `components` list shifts
`use Fablebook.Story,` down. Update both occurrences to the new line and record the move in the
`Recorded-Output-Change:` trailer. Do not restructure `operator_book.ex` to dodge the shift
(Phase 28's precedent).

---

### `hosts/operator/test/fixtures/manifest/index.json` and `components.json` (recorded output)

**Analog:** the fixtures themselves — never hand-edited.

Regenerate with the existing task:

```bash
cd hosts/operator && MIX_ENV=test mix fablebook.manifest
```

`bundle_test.exs:521` calls `Fablebook.Testing.assert_manifest_current/2`, which fails on a
byte diff. `index.json` records each Story's `source.file` + `source.line` and each Scenario's
source line; `components.json` records every `attr`'s name, type, required flag, options and
**line number** — so the `StopScreen` attr order is part of the recorded output.

---

### `bin/verify_operator_host` (script)

**Analog:** its own test-file lists, lines 7-8.

```bash
env MIX_ENV=test mix test test/{bundle,operator_host,controls_security,generic_bundle,canon}_test.exs --warnings-as-errors
env MIX_ENV=test mix test test/{catalog_ui_test,catalog_reload_test,canon_conformance_test,canon_copy_test,controls_copy_test,scenario_fixture_test,dispatch_board_test}.exs --warnings-as-errors
```

Add `driver_app_test` to the second list. `test/contract/ci_scripts_test.exs:77,87` pins only the
`"+ bin/verify_operator_host"` command line, not the script's internal file list, so this edit
does not touch a contract test.

---

### `bin/verify_operator_host_prod` (script)

**Analog:** its own compiled-ID pin, line 59.

The script compares the dev and test ID lists and then pins the exact expected string:

```
dispatch_board/dispatch_board,...,dispatch_board/board_bulk_done,dispatcher_recovery/failed_shipment,dispatcher_recovery/bulk_reassignment,scenario_controls/primary,scenario_empty_controls/primary
```

Stories are sorted by module name string (`lib/fablebook/catalog.ex:310`,
`Enum.sort_by(modules, &Atom.to_string/1)`), so `OperatorHost.Book.DriverApp` sorts after
`DispatchBoard`/`DispatcherRecovery` and before the scenario-controls stories. The ten driver
IDs (`driver_app/driver_next_stop` … `driver_app/driver_failed_stop`, in Scenario declaration
order) insert between `dispatcher_recovery/bulk_reassignment` and
`scenario_controls/primary`. Regenerate the expected string from the probe's own output rather
than typing it by hand.

---

## Shared Patterns

### Attribute map → assigns (do not hand-roll)

**Source:** `lib/fablebook/render/slots.ex:10-23`, `lib/fablebook/render.ex:62-76`.
**Apply to:** every driver Scenario.

```elixir
def build(data) when is_map(data) and not is_struct(data) do
  attrs = Map.get(data, :attrs, %{})
  slots = Map.get(data, :slots, %{})

  with true <- Enum.all?(Map.keys(data), &(&1 in [:attrs, :slots])),
       true <- is_map(attrs) and not is_struct(attrs),
       ...
```

`Fablebook.Render.mode/1` resolves arity-0 + a `:component` subject to `:attrs_slots`; the
driver never calls the component directly except from the test. A Scenario map may contain only
`:attrs` and `:slots` keys at the top level.

### Identity root and `data-*` contract

**Source:** `hosts/operator/storybook/dispatch_board.ex:20-26`.
**Apply to:** all three driver components.

`class`, `data-state`, `data-scheme`, `data-case-id`, `data-source-ref` on every root; the
driver adds `data-screen`. `data-source-ref` is always the first citation's `pointer` via
`citation_pointer/1`.

### Inert controls

**Source:** `hosts/operator/storybook/dispatch_board.ex:79-81`.
**Apply to:** every driver button (primary, secondary, four reasons).

`type="button"`, `tabindex="-1"`, `aria-disabled="true"`, no `phx-*`, no `JS.*`. The driver
keeps the enabled appearance (Ink ground for primary, Control Edge border for secondary and
reasons) — a CSS difference from the board's dashed disabled treatment.

### HEEx escaping is the only XSS guard

**Source:** `hosts/operator/test/dispatch_board_test.exs:404-417`.
**Apply to:** all driver string attrs.

Never call `Phoenix.HTML.raw/1`; assert with a hostile label in the driver test. All driver
strings are literal Elixir data compiled into the module, so no user input reaches the markup.

### Citations

**Source:** `hosts/operator/storybook/dispatch_board.ex:531-538`.
**Apply to:** every driver Scenario.

Shape `%{path, pointer, section, url}`; `path` is `@source_file`, `url` is `@source_url`,
`section` is `"Driver app — JSON Pointer #{pointer}"`. Persona and job citations come from the
`persona:`/`job:` Scenario options, not from the citation list; the first list element must be
the `/cases/N` pointer.

### Waiver

**Source:** `hosts/operator/storybook/dispatch_board.ex:238-242`.
**Apply to:** the driver Story.

`%{reason: "...", states: [:bulk_selected, :bulk_done]}` — a Story-scoped waiver, counted by
`Fablebook.Catalog.section_coverage/1`. The driver's reason states the source's no-bulk rule and
that a driver bulk screen would invent product content.

### Recorded outputs change together

**Source:** Phase 28 precedent; `bin/verify_operator_host_prod`, manifest fixtures,
`catalog_reload_test.exs`.
**Apply to:** the whole phase.

One `Recorded-Output-Change:` trailer covers: the manifest fixtures, the `operator_book.ex`
position pin, the compiled-ID pin, and the narrow Foundations change (see below). Run
`cd hosts/operator && MIX_ENV=test mix fablebook.manifest` before asserting the suite.

### Foundations changes narrowly, and that is intended

**Source:** `lib/fablebook/catalog_components/foundations.ex:623-644` (`citation_map/1`,
`citations_by/2`).
**Apply to:** planning, not implementation.

Once the ten driver Scenarios cite `persona-driver` and `job-driver`, both cards replace
`No Scenario cites this persona yet.` / `No Scenario cites this job yet.` with a
`Citing Scenarios` heading and ten links. `catalog_ui_test.exs:788-809` already asserts
`Citing Scenarios` and pins the counts that must **not** move: 12 glossary rows, 2 personas,
2 jobs, 8 contrast rows, **24 difference rows**, 7 role rows, `Files checked` 5,
`Provenance entries` 30. Do not append rows to `known-source-differences`.

### Component lint (new scope, no existing coverage)

**Source:** `test/fablebook/storybook_value_lint_test.exs:15` (glob), patterns at lines 6-12.
**Apply to:** the three component modules.

The glob is `hosts/operator/storybook/*.ex`, so it covers the new Story but not
`hosts/operator/lib/operator_host/components/*.ex`. The driver test must scan the components for
`#hex`, `rgba?`, `hsla?`, `<n>px`, `<n>rem`, `style=`, `phx-` and `JS.`. Prose in the Story may
spell units with a space (`56 px`, `88 percent`) because the `px` pattern requires digits
immediately followed by `px`.

---

## No Analog Found

| File / pattern | Role | Data Flow | Reason | Fallback |
|----------------|------|-----------|--------|----------|
| `StopScreen.stop/1` delegating to `HandOver.hand_over/1` and `FailedReason.failed_reason/1` | component | request-response | No host component delegates to another today; the only precedent is private-helper dispatch (`dispatch_board.ex:198-214`) | Copy the module/attr/root shape from `dispatch_board.ex:1-26` and add the `screen` clauses; assert `data-screen` per Scenario |
| `.lx-driver-stop` lane squares (12×12px, done=Ink / next=Signal / upcoming=Hairline, `aria-hidden`) | config (stylesheet) | — | No lane or multi-state indicator exists; nearest is `.lx-check` (14px square, 3px radius) at `app.css:478-483` and `.lx-skeleton` at `644-649` | Use the UI-SPEC geometry; assert square count per state and Signal only in `[data-stop="next"]` |
| 440 px phone column (`max-width: 440px`, `min-height: 640px`, bare, no device outline) | config (stylesheet) | — | No phone-width surface exists; the board fills its container | Use `container: lx-driver / inline-size` exactly as `app.css:293` does for the board, plus one `@container lx-driver (width < 360px)` query |
| Driver-scoped CSS conformance (driver block + type/target allowlist) | test | structural | `canon_conformance_test.exs:240-258` and `dispatch_board_test.exs:827-834` are board-selector-specific by construction | Write the regexes fresh against `.lx-driver[data-scheme="light"]`; reuse `css_declarations/3` and `declaration_blocks` shape |
| Component-module source lint | test | structural | The repo lint globs `storybook/*.ex` only (`storybook_value_lint_test.exs:15`) | Extend the driver test's own scan to the three component files |
| Fictional-name notice footer | component | — | The board carries `<footer class="illustrative-notice" role="contentinfo">` (`dispatch_board.ex:187-190`) and asserts it (`dispatch_board_test.exs:202-218`); the UI-SPEC's phone column has no footer, and `operator_host_test.exs:908-929` requires the footer only for `dispatcher_recovery` canvases | Follow the UI-SPEC: no footer on the driver screens. Record it as a deliberate difference so a reviewer does not read the omission as drift |

---

## Metadata

**Analog search scope:** `hosts/operator/lib/`, `hosts/operator/storybook/`,
`hosts/operator/test/`, `hosts/operator/priv/static/assets/`, `bin/`, `lib/fablebook/`,
`test/fablebook/`, `test/contract/`.
**Files scanned:** 21 source/test files plus 2 manifest fixtures and the pinned Logistify records
(`.cache/brand_sources/logistify-brand/records/logistify/logistify-records.json`, read-only).
**Pattern extraction date:** 2026-12-22.

**Three UI-SPEC statements reconciled here (carry them into the plan):**

1. **Stop pointers** — cite `/stops/2` (`stp-0107`), `/stops/5` (`stp-0212`), `/stops/8`
   (`stp-0241`), not the UI-SPEC's `/stops/0`, `/stops/3`, `/stops/6`. Verified against the
   pinned records this session.
2. **Foundations is not byte-identical** — the two cards gain `Citing Scenarios` lists; the
   pinned counts and the 24-row difference table are unchanged.
3. **Component id** — declare `id: "driver_app"` so the `Driver app` section heading is
   suppressed; `id: "stop_screen"` would render `<h3>Driver app</h3>`.

# Phase 11: Render Seam, Rules and Generated Tests — Pattern Map

**Mapped:** 2026-12-03  
**Files analyzed:** 16 planned file areas  
**Analogs found:** 14 / 16 (two have no direct analog)

## File Classification

The phase research proposes the core module and test paths below. The independent fixture and committed Manifest output locations are intentionally left to the planner because the research does not lock their exact filenames.

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `lib/fablebook/render.ex` (modify) | utility | transform | `lib/fablebook/render.ex` | exact contract; incomplete subject coverage |
| `lib/fablebook/render/slots.ex` (modify) | utility | transform | `lib/fablebook/render/slots.ex` | exact |
| `lib/fablebook/book_live.ex` (modify) | controller / LiveView | request-response | `lib/fablebook/book_live.ex` | exact |
| `lib/fablebook/testing.ex` (new) | utility / test helper | batch, request-response | `lib/fablebook/catalog.ex`; `hosts/operator/test/catalog_ui_test.exs` | role-match |
| `lib/fablebook/rules.ex` (new) | utility | transform | `lib/fablebook/story.ex`; `lib/fablebook/error.ex` | partial |
| `lib/fablebook/manifest.ex` (new) | utility | transform, file-I/O | `hosts/operator/storybook/operator_bundle.ex`; `hosts/operator/storybook/mix/tasks/fablebook.bundle.ex` | role-match |
| `test/fablebook/render_test.exs` (new) | test | transform | `test/fablebook/story_test.exs` | role-match |
| `test/fablebook/testing_test.exs` (new) | test | batch | `test/fablebook/catalog_test.exs` | role-match |
| `test/fablebook/rules_test.exs` (new) | test | transform | `test/fablebook/story_test.exs` | role-match |
| `test/fablebook/manifest_test.exs` (new) | test | file-I/O | `hosts/operator/test/bundle_test.exs` | role-match |
| `hosts/operator/storybook/phase11_fixture.ex` (suggested new fixture area) | component, Book/Story model | transform | `hosts/operator/storybook/phase10_subject_matrix.ex`; inline fixtures in `hosts/operator/test/catalog_ui_test.exs` | role-match |
| `hosts/operator/test/phase11_fixture_test.exs` (suggested new test area) | test | request-response | `hosts/operator/test/catalog_ui_test.exs` | role-match |
| `hosts/operator/test/catalog_ui_test.exs` (modify) | test | request-response | `hosts/operator/test/catalog_ui_test.exs` | exact |
| `hosts/operator/test/bundle_test.exs` (modify) | test | file-I/O, transform | `hosts/operator/test/bundle_test.exs` | exact |
| Independent test-only Phoenix endpoint (new; path not set) | endpoint / config | request-response | `hosts/operator/lib/operator_host.ex` (`OperatorHost.Endpoint`) | no independent fixture analog |
| ADR 0009 committed local `index.json` and `components.json` outputs (directory not set) | generated artifact | file-I/O | none | none |

Every source analog named here was verified with `git ls-files`; no ignored runtime mirror paths are used.

## Pattern Assignments

### `lib/fablebook/render.ex`, `lib/fablebook/render/slots.ex`, and `lib/fablebook/book_live.ex`

**Role/data flow:** shared rendering utility and safe input normalization (transform); host Canvas LiveView (request-response).

**Analog:** these are the existing boundaries being completed. `Fablebook.Render.render/3` is the public contract; `BookLive` currently owns generic function-component dispatch.

**Imports and public contract** (`lib/fablebook/render.ex`, lines 4–8, 10, 20–35):

```elixir
use Phoenix.Component

alias Fablebook.ComponentInfo
alias Fablebook.Error
alias Phoenix.HTML.Safe

@type purpose :: :canvas | :bundle
@spec render(map(), map(), purpose()) :: {:ok, iodata()} | {:error, Error.t()}
def render(scenario, globals, purpose) do
  ...
  {:ok, Safe.to_iodata(markup)}
rescue
  _ -> {:error, error(:render_failed, "Scenario rendering failed")}
end
```

Preserve the `render/3` tuple and typed errors while moving reusable Scenario subject dispatch behind it. Do not make the digest a replacement for the result tuple.

**Existing arity dispatch** (`lib/fablebook/book_live.ex`, lines 946–979):

```elixir
defp render_scenario_content(%{arity: 1}, _result),
  do: invalid_scenario()

defp render_scenario_content(
       %{arity: 0, subject: %{kind: :component, module: module, function: function, arity: 1}},
       data
     ) do
  with {:ok, assigns} <- Slots.build(data),
       %Rendered{} = template <- apply(module, function, [assigns]) do
    {:ok, template}
  else
    {:error, %Error{} = error} -> {:error, error}
    _ -> invalid_scenario()
  end
end

defp render_scenario_content(_entry, _scenario),
  do:
    {:error,
     Error.new(:unsupported_subject, "This subject is not supported by the Canvas renderer")}
```

This is the current split to consolidate: arity-1 is rejected here, while arity-0 component data is rendered in the host. Keep the `:unsupported_subject` result explicit; it is not an empty successful render.

**Slot envelope and validation** (`lib/fablebook/render/slots.ex`, lines 7–25, 111–129):

```elixir
@reserved_assigns [:__changed__, :__given__, :__slot__, :inner_block]

def build(data) when is_map(data) and not is_struct(data) do
  attrs = Map.get(data, :attrs, %{})
  slots = Map.get(data, :slots, %{})

  with true <- Enum.all?(Map.keys(data), &(&1 in [:attrs, :slots])),
       true <- is_map(attrs) and not is_struct(attrs),
       true <- is_map(slots) and not is_struct(slots),
       true <- valid_attrs?(attrs),
       {:ok, normalized_slots} <- normalize_slots(slots) do
    {:ok, Map.merge(attrs, normalized_slots)}
  else
    _ -> invalid_scenario()
  end
end
```

Keep the plain `attrs`/`slots` envelope and reject malformed or undeclared inputs at the earliest validation boundary. Existing slot values use Phoenix `Rendered` values/functions, not HEEx text conversion or runtime evaluation.

### `lib/fablebook/testing.ex` and `test/fablebook/testing_test.exs`

**Role/data flow:** test helper that enumerates compiled declarations (batch) and exposes isolated mounting (request-response); tests cover catalog-derived cases (batch).

**Analog:** `lib/fablebook/catalog.ex`, with test conventions from `test/fablebook/catalog_test.exs`.

**Compiled Scenario identity** (`lib/fablebook/catalog.ex`, lines 12–23, 51–66, 720–757):

```elixir
@type scenario :: %{
  id: String.t(), function: atom(), arity: 0 | 1, module: module(),
  subject: map(), tier: atom(), story_id: String.t(), title: String.t(),
  description: String.t(), group: String.t() | nil
}

@spec build(module()) :: {:ok, catalog()} | {:error, Error.t()}
def build(book_module) when is_atom(book_module),
  do: safe_build(book_module, &component_metadata/1)
```

The builder creates each entry with the compiled function/module and stable Story/Scenario IDs, and checks that the function is exported at its declared arity (`catalog.ex:720–757`). Use this Catalog rather than discovering Scenarios from filenames or rebuilding a second identity scheme. Current tests build and resolve against that same compiled Book (`test/fablebook/catalog_test.exs:8–28`).

**Fixture convention for both Scenario forms** (`test/fablebook/story_test.exs`, lines 67–111):

```elixir
use Fablebook.Story, subject: &CanvasSubject.render/1, tier: :primitive

@scenario desc: "Empty attrs and absent slots are valid."
def show, do: %{attrs: %{}, slots: %{}}

@scenario desc: "An arity-one Scenario returns a HEEx template."
def composed(assigns), do: ~H"<main>Template Ω &lt;safe&gt;</main>"
```

The test helper should enumerate these compiled declarations into discoverable ExUnit cases. There is no existing per-Scenario generated-test macro/module to copy, so keep one fixed generator and assert each discovered test retains the Catalog identity.

### Independent Phoenix fixture and `mount_scenario/2`

**Role/data flow:** test-only function component, Book/Story declarations, endpoint (request-response), and isolated LiveView test.

**Analog:** `hosts/operator/test/catalog_ui_test.exs` lines 1–54 defines test components plus a separate test Book and Story fixtures; lines 524–540 mount the test LiveView twice:

```elixir
session = %{"book" => OperatorHost.CatalogUIFallbackBook}

{:ok, first_view, initial_html} =
  build_conn()
  |> live_isolated(OperatorHost.CatalogUIFallbackLive, session: session)

{:ok, second_view, second_html} =
  build_conn()
  |> live_isolated(OperatorHost.CatalogUIFallbackLive, session: session)
```

Use `Phoenix.LiveViewTest.live_isolated/3` for the helper proof and exercise the two Scenario forms in an independent fixture. The host test endpoint currently exists in `hosts/operator/lib/operator_host.ex:267–297`; it installs the operator router and is not an independent fixture endpoint to reuse as the proof. No current test defines its own Phoenix endpoint, so keep any new endpoint test-only and minimal.

### `lib/fablebook/rules.ex` and `test/fablebook/rules_test.exs`

**Role/data flow:** deterministic policy evaluation over compiled declarations and evidence (transform); tests cover strict/Draft/Waiver policy (transform).

**Analog:** `lib/fablebook/story.ex` provides named declaration validators and compile-time source attribution; `lib/fablebook/error.ex` is the closed typed error vocabulary. There is no runtime rule registry or rule-specific Waiver implementation.

**Declaration validation shape** (`lib/fablebook/story.ex`, lines 319–340, 419–424):

```elixir
defp validate_scenario_text!(metadata, env) do
  desc = Keyword.get(metadata, :desc)
  unless nonempty_string?(desc),
    do: compile_error!(env, desc, "add a nonempty desc describing the Scenario's situation")
end

defp compile_error!(env, value, correction) do
  raise CompileError,
    file: env.file,
    line: env.line,
    description: "invalid Fablebook Story declaration value #{inspect(value)}; #{correction}"
end
```

This is a good shape for small explicit validators and source-bearing findings, but Phase 11 findings must remain a runtime rules result with stable rule ID, severity, Story/Scenario target and evidence state. Existing `Story` Waiver only stores a Story-scoped reason (`story.ex:271–280`); it does not satisfy the new exact rule-and-target scope. Do not copy its coarse applicability.

**Typed failures** (`lib/fablebook/error.ex`, lines 9–29, 61–70):

```elixir
# The closed list includes these relevant typed outcomes:
# :unsupported_subject, :broken_citation, :evidence_missing, :manifest_drift

def new(type, message, details \\ %{})
def new(type, message, details) when type in @types and is_binary(message) and is_map(details),
  do: %__MODULE__{type: type, message: message, details: details}
```

Keep crashes, unsupported rendering and absent evidence in typed non-passing outcomes; do not turn exceptions or missing evidence into Draft warnings or Waivers.

### `lib/fablebook/manifest.ex`, Manifest tests, and fixed Bundle regression

**Role/data flow:** pure Catalog-to-JSON projection (transform), local artifact comparison/write (file-I/O), and regression tests (file-I/O).

**Analog:** `hosts/operator/storybook/operator_bundle.ex` and `hosts/operator/test/bundle_test.exs`. The Bundle is fixed to one Scenario, so reuse its serialization and test hygiene, not its fixed selector or domain-specific projection.

**Canonical JSON and digest** (`hosts/operator/storybook/operator_bundle.ex`, lines 129–161, 843–858):

```elixir
{:ok, %{markdown: markdown, json: stable_json(bundle), data: bundle}}

defp stable_json(value) do
  encoded =
    :json.encode(value, fn
      map, encode when is_map(map) ->
        map |> Enum.sort_by(fn {key, _value} -> key end) |> :json.encode_key_value_list(encode)
      other, encode -> :json.encode_value(other, encode)
    end)

  IO.iodata_to_binary(encoded) <> "\n"
end

defp digest(markup), do: :crypto.hash(:sha256, markup) |> Base.encode16(case: :lower)
```

ADR 0009 requires stdlib `JSON`, recursive key ordering, relative source provenance and no timestamps/absolute paths. Bundle's serializer sorts map keys but the Manifest must additionally sort projected unordered collections and demonstrate byte identity after input permutation.

**Determinism and Bundle identity checks** (`hosts/operator/test/bundle_test.exs`, lines 79–117, 153–175):

```elixir
invoke_bundle(first_output)
invoke_bundle(second_output)
assert first_markdown == second_markdown
assert first_json == second_json
assert bundle["checks"]["browser"] == "not-run"

assert bundle["ids"] == %{
  "book" => "operator", "story" => "dispatcher_recovery",
  "scenario" => "failed_shipment"
}
assert Enum.all?(bundle["citations"], &(&1["path"] == "records/logistify/logistify-records.json"))
```

The fixed regression should compare Catalog/Manifest/test identity by Scenario ID and relative source provenance, then compare content after the existing sanitization. Preserve `browser: "not-run"` for Bundle evidence. Bundle test output helpers allocate under `_build` and clean with `on_exit` (`bundle_test.exs:473–478`); follow the same cleanup discipline for generated files.

**Citation failure boundary** (`hosts/operator/storybook/operator_bundle.ex`, lines 270–301; `hosts/operator/test/bundle_test.exs`, lines 315–352):

```elixir
with true <- is_list(citations),
     {:ok, pointers} <- citation_pointers(citations),
     true <- pointers == @pointers,
     {:ok, excerpts} <- decode_excerpts(source.excerpts, @pointers) do
  ...
else
  _ -> error(:broken_citation, "Scenario citations do not match the pinned source")
end
```

Tests inject invalid and duplicate source evidence and assert `:broken_citation` before an artifact is built. This is a partial analog only: it reads a pinned operator source and is not a general authoritative-fixture citation resolver. The new test-only citation source must exercise the actual resolver through an independent fixture.

### Dispatcher and Journey continuity

**Analog:** existing `hosts/operator/test/catalog_ui_test.exs` and `hosts/operator/test/operator_host_test.exs`.

`catalog_ui_test.exs:599–637` verifies the Dispatcher Screen route, both selectable Scenarios, selected-state marker and iframe URL. `operator_host_test.exs:486–504` asserts five Journey steps, two rendered frames, and three `Screen preview not available.` gaps. Preserve these as separate host regressions; the independent fixture must not replace them.

## Shared Patterns

### Compiled identity and safe dispatch

**Source:** `lib/fablebook/catalog.ex:12–23, 245–261`.  
Resolve against the compiled Catalog's exact string IDs and stored module/function references. Never turn request strings into atoms or rediscover identity from source paths.

### Typed failures and evidence status

**Source:** `lib/fablebook/error.ex:9–29, 61–70`; `hosts/operator/storybook/operator_bundle.ex:163–165`.  
Keep errors as explicit typed results. Do not treat a rescued error, unsupported subject, absent citation record, or `not-run` browser check as passing evidence.

### Test fixture cleanup

**Source:** `test/fablebook/story_test.exs:287–291`; `hosts/operator/test/bundle_test.exs:473–478`.  
Allocate temporary output under task/test-owned paths and register `on_exit` cleanup immediately.

### Canvas stays on the host pipeline

**Source:** `lib/fablebook/book_live.ex:937–979`; `docs/adr/0003-iframe-canvas-through-host-pipeline.md`.  
Share the detached content renderer, while keeping routing, LiveView layout and iframe behavior in the Operator host.

## No Analog Found

| File/area | Role | Data Flow | Reason |
|---|---|---|---|
| Independent test-only Phoenix endpoint | endpoint / config | request-response | Existing `OperatorHost.Endpoint` installs the production host router; no independent test endpoint is defined in tracked tests. |
| Committed ADR 0009 Manifest output pair | generated artifact | file-I/O | No current Fablebook Manifest files or generic Catalog projection exist. Planner chooses a local path while preserving the two ADR shapes. |
| Per-Scenario discoverable generated ExUnit cases | test utility | batch | Existing tests use fixed fixture modules and loops inside a test; none dynamically creates one named ExUnit case per resolved Catalog entry. |
| Generic strict/Draft rule registry and exact rule-target Waivers | utility | transform | `Story` has compile-time checks and a Story-wide reason only; no runtime rule findings or scoped Waiver matcher exist. |

## Metadata

**Analog search scope:** `lib/fablebook/`, `test/fablebook/`, `test/support/fablebook/`, `hosts/operator/storybook/`, `hosts/operator/test/`, `hosts/operator/lib/`, and ADR 0009.  
**Pattern extraction date:** 2026-12-03

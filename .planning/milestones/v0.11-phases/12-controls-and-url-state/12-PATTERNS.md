# Phase 12: Controls and URL State - Pattern Map

**Mapped:** 2026-12-04
**Files analyzed:** 9 implementation, test, and guard targets
**Analogs found:** 7 / 9; the Muex floor target and a new security contract guard have no exact current analog.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `lib/fablebook/controls/cast.ex` | utility / service | transform, request-response | `lib/fablebook/component_info.ex` | role-match |
| `lib/fablebook/url_state.ex` | utility / codec | transform, request-response | `lib/fablebook/book_live.ex` | role-match |
| `lib/fablebook/book_live.ex` | LiveView controller | request-response, event-driven | Existing `handle_params/3` and `handle_event/3` | exact |
| `lib/fablebook/render.ex` | renderer | transform | `Render.prepare/2` and `render_prepared/1` | exact integration seam; modification is optional |
| `test/fablebook/controls/cast_test.exs` | test | transform | `test/fablebook/component_info_test.exs` | role-match |
| `test/fablebook/url_state_test.exs` | test | transform | `test/fablebook/catalog_test.exs` and `hosts/operator/test/catalog_ui_test.exs` | role-match |
| `hosts/operator/test/catalog_ui_test.exs` | integration test | request-response, event-driven | Existing LiveView tests in the same file | exact |
| `test/contract/controls_security_test.exs` (if a new guard is required) | contract test | static analysis / mutation-proven | `test/contract/banned_calls_test.exs` | role-match; add a new guard rather than modifying an existing guard with implementation |
| `test/mutation_floor.exs` | test configuration | batch | None; the file is absent although ADR 0014 names it | no analog |

The test filenames above are concrete planning candidates from the research and current test layout; the planner may place equivalent tests in an existing focused file. All existing analog paths below are tracked source (`git ls-files` checked). `test/mutation_floor.exs` does not exist yet, and no Muex dependency is present in `mix.lock`; resolve the approved ADR 0014/0018 setup before assigning its exact task.

## Pattern Assignments

### `lib/fablebook/controls/cast.ex` (utility, transform/request-response)

**Analog:** `lib/fablebook/component_info.ex` plus `lib/fablebook/error.ex`.

`ComponentInfo` validates trusted declaration metadata before returning a normalized structure. Keep the same two-step shape: validate exact fields and bounds, then return a normalized trusted value or a typed error. In particular, compare untrusted control-name strings to `Atom.to_string/1` of compiled declaration names; never convert request text to an atom.

```elixir
defp normalize_control(%{name: name, label: label, type: :select, values: values} = control) do
  if valid_control?(name, label, values, control) do
    normalize_valid_control(name, label, values)
  else
    :error
  end
end
```

Source: `lib/fablebook/component_info.ex:221-229`. The existing normalization enforces a fixed select shape, bounded label and values, unique values and unique names (`:196-245`). Use this as a validation-style analog, not as permission to reuse reflection-failure controls as the Scenario editor.

The closed typed-error constructor already includes `:cast_failed` and `:state_too_large`:

```elixir
def new(type, message, details \\ %{})

def new(type, message, details)
    when type in @types and is_binary(message) and is_map(details) do
  %__MODULE__{type: type, message: message, details: details}
end
```

Source: `lib/fablebook/error.ex:57-66`; the allowlist is `:9-29`. Return these existing error types rather than introducing ad-hoc strings or atoms from input. `Story` also shows the compile-time literal-metadata boundary (`lib/fablebook/story.ex:144-156,255-269`); runtime Cast should consume only resolved compiled declarations.

### `lib/fablebook/url_state.ex` (utility, transform/request-response)

**Analog:** `lib/fablebook/book_live.ex` route and canonical URI helpers.

`BookLive` currently parses the URI and checks exact path/query equality, using only fixed string keys and `URI.encode_www_form/1` for identifiers:

```elixir
defp canonical_journey_uri?(uri, info, story, scenario_id) do
  parsed = URI.parse(uri)

  expected_query =
    if is_binary(scenario_id), do: "scenario=#{URI.encode_www_form(scenario_id)}", else: nil

  parsed.path === journey_path(info, story) and parsed.query === expected_query
end
```

Source: `lib/fablebook/book_live.ex:882-889`; existing `URI.parse/1` and canonical checks are at `:853-898`. Factor the new fixed-key query codec into a pure module. Preserve binary request keys, exact selected Scenario identity, bounded input, duplicate/unknown-key rejection, and all-or-nothing decode. Keep canonical route path checks in the route adapter.

### `lib/fablebook/book_live.ex` (LiveView controller, request-response/event-driven)

**Analog:** the existing callback and route-assignment flow in the same module.

The real boundary is `handle_params/3`, which stores the params and URI before selecting a route:

```elixir
def handle_params(params, uri, socket) do
  socket = assign(socket, current_params: params, current_uri: uri)

  {:noreply, assign_current_route(socket, params, uri)}
end
```

Source: `lib/fablebook/book_live.ex:29-34`. Decode URL state here, then pass only validated state to the existing selected Scenario and Canvas assignment path (`:546-556,697-720`). The renderer is currently called through `prepare_canvas/1` with the selected compiled entry (`:913-918`).

The existing event is intentionally narrow and validates a string-selected compiled control and option index before changing in-memory assigns:

```elixir
control when not is_nil(control) <-
  Enum.find(controls, &(Atom.to_string(&1.name) === control_name)),
{index, ""} when index >= 0 <- Integer.parse(option),
true <- Integer.to_string(index) === option,
true <- index < length(control.values),
value when not is_nil(value) <- Enum.at(control.values, index) do
```

Source: `lib/fablebook/book_live.ex:75-80`. Preserve the compiled-name lookup and full-consumption parse style. Add a distinct Scenario control path; do not broaden `catalog_component_preview`, which is explicitly limited to reflection-failure fallback previews (`:66-95`).

`Fablebook.Catalog` is the trusted metadata producer: `build_scenario/5` derives ids from compiled function names and projects literal metadata into a map (`lib/fablebook/catalog.ex:776-805`); `build_story/2` carries compiled controls and scenario entries (`:719-746`). Keep request-selected IDs as binaries resolved against these entries.

### `lib/fablebook/render.ex` (renderer, transform; optional modification)

**Analog:** the existing prepared render boundary itself.

```elixir
def prepare(entry, globals) when is_map(entry) do
  with :ok <- validate_globals(globals) do
    prepare_mode(mode(entry), entry, globals)
  end
end

def prepare(_entry, _globals),
  do: {:error, error(:invalid_scenario, "Scenario entry is invalid")}
```

Source: `lib/fablebook/render.ex:92-112`. `render_prepared/1` revalidates the prepared entry and turns render exceptions into closed `%Fablebook.Error{}` values (`:124-139`). Keep the shared host Canvas/render path; feed it only validated typed overrides and compiled presets. Do not generate request-driven markup or compile templates.

### `test/fablebook/controls/cast_test.exs` (unit/property tests)

**Analog:** `test/fablebook/component_info_test.exs`.

The current tests use table-driven invalid declarations and assert one stable typed failure:

```elixir
for invalid <- [
      %{controls: [%{name: :tone, label: " ", type: :select, values: ["A"]}]},
      %{controls: [%{name: :tone, label: "Tone", type: :select, values: ["A", "A"]}]}
    ] do
  assert {:error, :invalid_fallback} =
           ComponentInfo.resolve(Components, :panel, %{key => invalid}, reader)
end
```

Source: `test/fablebook/component_info_test.exs:237-265`. For Cast, cover full-input numeric parsing, declared-choice identity, limits, unknown names and malformed values; add StreamData properties for round-trip and arbitrary input as the validation plan requires. Keep setup helpers and fixtures local to the focused test module.

### `test/fablebook/url_state_test.exs` (unit/property tests)

**Analogs:** `test/fablebook/catalog_test.exs` and `hosts/operator/test/catalog_ui_test.exs`.

Use pure codec tests for fixed-key round-trip, byte limits, duplicates, malformed payloads and atomic rejection. The catalog unit tests call `Fablebook.BookLive.handle_params/3` directly for the real callback assignment boundary (`test/fablebook/catalog_test.exs:53-74`); retain that seam coverage in addition to pure properties.

### `hosts/operator/test/catalog_ui_test.exs` (host integration)

**Analog:** the existing LiveView interaction tests in the same file.

The host suite imports `Phoenix.LiveViewTest` and exercises a real change event against one live process while confirming another remains unchanged:

```elixir
updated_html =
  first_view
  |> element(~s{form[phx-change="catalog_component_preview"][phx-value-component="status_badge"]})
  |> render_change(%{"_target" => ["option"], "option" => "1"})
```

Source: `hosts/operator/test/catalog_ui_test.exs:542-552`. Also use its real navigation assertions (`:646-656`) and callback helper (`:729-739`). For Phase 12, invoke the actual `handle_params/3` and Scenario control events; assert Canvas/URL state, invalid-draft retention, escaping, clipboard feedback and history behavior at the host boundary. `hosts/operator/test/catalog_reload_test.exs:36-42,76-86` shows the standard connected LiveView setup with `live/1`.

`test/fablebook/render_test.exs:176-185` is the escaping assertion pattern: assert escaped user text is present and the raw element is absent. Keep arbitrary URL/control strings out of `raw` HEEx.

### `test/contract/controls_security_test.exs` (only if adding a security guard)

**Analog:** `test/contract/banned_calls_test.exs` and `test/planning/contract_rule_test.exs`.

The existing contract suite exercises the custom Credo ban check and forbidden eval/atom APIs (`test/contract/banned_calls_test.exs:1-44`). The phase requires mutation-proven security behavior. Prefer a new contract test file if new guard assertions are needed; `test/planning/contract_rule_test.exs:8-43` enforces that a modified `test/contract/**` path cannot ship in the same change set as `lib/**`, while an added guard file (`A`) is allowed. Never modify an existing guard in the implementation PR it protects.

### `test/mutation_floor.exs` (Muex floor; no current analog)

ADR 0014 specifies this floor file and Phase 12 requires committed floors for Cast and URLState, but this checkout has no floor file and `mix.lock` contains no Muex entry. There is no source excerpt to copy. Follow ADR 0014/0018's exact-pin, test-only dependency and monotonic-floor rules; keep the floor focused on `Fablebook.Controls.Cast` and `Fablebook.URLState`.

## Shared Patterns

### Trust boundary and errors

**Sources:** `lib/fablebook/component_info.ex:196-245`, `lib/fablebook/error.ex:9-29,57-66`, `docs/adr/0004-no-eval-no-new-atoms.md`.

- Treat params and event values as binaries; resolve names only against compiled declaration metadata.
- Validate exact shapes, full numeric input, size limits and declared choices before producing typed values.
- Use `Fablebook.Error.new/2` with the closed `:cast_failed` and `:state_too_large` types.
- Decode URL overrides into temporary state and commit only when the entire set succeeds.
- Keep invalid form draft text separate from accepted values used for Canvas, URL and copied source.

### Canvas and HEEx

**Sources:** `lib/fablebook/book_live.ex:697-720,913-930`, `lib/fablebook/render.ex:92-139`, `test/fablebook/render_test.exs:176-185`.

Keep `BookLive` as the only UI adapter, preserve the selected compiled Scenario and shared Canvas rendering path, and render request text through escaped HEEx interpolation. The `catalog_component_preview` fallback is a separate, failure-only surface; do not reuse it as the Scenario override event.

### Contract test separation

**Source:** `docs/adr/0021-delivery-rules.md` and `test/planning/contract_rule_test.exs:8-43`.

An existing `test/contract/**` file cannot be modified in the same PR as `lib/**` or `.github/**`; an added guard file is allowed. Preserve that rule when planning Credo-ban mutation proofs. Muex floors are ordinary phase tests/configuration, not a reason to edit an existing contract guard.

## No Analog Found

| File | Role | Data Flow | Reason |
|------|------|-----------|--------|
| `test/mutation_floor.exs` | test configuration | batch | ADR 0014 names it, but the file and Muex lock entry are absent from this checkout. |
| `test/contract/controls_security_test.exs` (if needed) | contract test | static analysis / mutation-proven | No phase-specific control/URL guard exists; add a new file if needed to preserve ADR 0021 separation. |

## Metadata

**Analog search scope:** `lib/fablebook/`, `test/fablebook/`, `test/contract/`, `test/planning/`, `hosts/operator/test/`, `docs/adr/`.
**Tracked-source verification:** every existing analog named above was confirmed by `git ls-files`.
**Files scanned:** 15 relevant tracked source and test files; no source was modified and no tests were run.

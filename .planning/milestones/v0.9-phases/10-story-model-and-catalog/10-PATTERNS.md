# Phase 10: Story Model and Catalog - Pattern Map

**Mapped:** 2026-12-01  
**Files analyzed:** 13 proposed or implied implementation/test files  
**Analogs found:** 10 / 13 (including partial role matches)

The test paths below are proposed splits for the coverage called for in `10-RESEARCH.md`; combine them if the plan keeps the work in fewer suites. Every existing source analog named here was verified with `git ls-files` and is tracked.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `lib/fablebook/story.ex` | model / compile-time macro | transform | `lib/fablebook/story.ex` | exact |
| `lib/fablebook/catalog.ex` | service / domain model | transform, request-response | `lib/fablebook/catalog.ex` | exact |
| `lib/fablebook/component_info.ex` | adapter / utility | transform | `lib/fablebook/render.ex` (`operator_contract/0`) | partial |
| `lib/fablebook/book_live.ex` | LiveView controller / component | request-response, event-driven refresh | `lib/fablebook/book_live.ex` | exact for navigation; no reload-notification analog |
| `lib/fablebook/telemetry.ex` | utility / service | event-driven | none in source | none |
| `hosts/operator/storybook/operator_book.ex` | model / fixture declaration | transform | same file | exact |
| `hosts/operator/lib/operator_host.ex` | route / host integration | request-response, event-driven refresh | same file | role-match; reload signal absent |
| `hosts/operator/test/operator_host_test.exs` | test / integration | request-response | same file | exact |
| `test/fablebook/story_test.exs` | test / compile-time contract | transform | `test/contract/mount_literal_ast_test.exs` | partial |
| `test/fablebook/catalog_test.exs` | test / domain contract | transform, request-response | `hosts/operator/test/operator_host_test.exs` | partial |
| `test/fablebook/component_info_test.exs` | test / compatibility contract | transform | `hosts/operator/test/bundle_test.exs` | partial |
| `test/fablebook/catalog_performance_test.exs` | test / performance contract | batch, transform | none in current test tree | none |
| `test/fablebook/telemetry_test.exs` | test / event contract | event-driven | none in current test tree | none |

## Pattern Assignments

### `lib/fablebook/story.ex` (model / compile-time macro, transform)

**Analog:** `lib/fablebook/story.ex`

The macro is deliberately small: register the accumulating attribute and compile callbacks in `__using__/1`, record annotated functions in `__on_definition__/6`, then emit one metadata function in `__before_compile__/1`.

**Imports and declaration hook** (lines 10-15):

```elixir
defmacro __using__(_opts) do
  quote do
    Module.register_attribute(__MODULE__, :fablebook_scenarios, accumulate: true)
    @on_definition {Fablebook.Story, :__on_definition__}
    @before_compile Fablebook.Story
  end
end
```

**Metadata capture** (lines 18-34):

```elixir
def __on_definition__(env, _kind, name, args, _guards, _body) do
  case Module.get_attribute(env.module, :scenario) do
    metadata when is_list(metadata) ->
      scenario = %{
        id: Atom.to_string(name),
        function: name,
        arity: length(args),
        metadata: Map.new(metadata)
      }

      Module.put_attribute(env.module, :fablebook_scenarios, scenario)
      Module.delete_attribute(env.module, :scenario)
```

**Emission** (lines 38-55): the before-compile hook reverses accumulated declarations and emits `__fablebook_story__/0` with `Macro.escape/1`. Extend this metadata boundary for subject, tier, group, and the approved declaration checks. Keep authored Scenario functions as compiled references; declaration failures should be caller-located `CompileError`s, following the compile-time diagnostic style tested in `test/contract/mount_literal_ast_test.exs:72-88`.

**Validation boundary:** ADR 0002 requires arity-zero data or arity-one `~H`, captured functions for rich slots, and compile-time citation-shape checks only. Do not add citation existence/canon enforcement here.

---

### `lib/fablebook/catalog.ex` (service / domain model, transform and request-response)

**Analog:** `lib/fablebook/catalog.ex`

**Build/error shape** (lines 24-41):

```elixir
@spec build(module()) ::
        {:ok, catalog()} | {:error, :invalid_book | :invalid_story | :duplicate_id}
def build(book_module) when is_atom(book_module) do
  with true <- Code.ensure_loaded?(book_module),
       true <- function_exported?(book_module, :__fablebook_book__, 0),
       {:ok, book} <- normalize_book(book_module.__fablebook_book__(), book_module),
       {:ok, stories} <- build_stories(book.story_modules, book_module),
       :ok <- ensure_unique_ids(stories) do
    {:ok, %{book: book, stories: stories}}
  else
    false -> {:error, :invalid_book}
    {:error, reason} -> {:error, reason}
    _ -> {:error, :invalid_book}
  end
end
```

**Exact route identity** (lines 43-50):

```elixir
def resolve(%{book: %{id: book_id}, stories: stories}, book_id, story_id, scenario_id)
    when is_binary(book_id) and is_binary(story_id) and is_binary(scenario_id) do
  Enum.find_value(stories, :error, &matching_story(&1, story_id, scenario_id))
end

def resolve(_catalog, _book_id, _story_id, _scenario_id), do: :error
```

Retain exact string lookup, compiled module/function references, deterministic normalization, and closed error tuples. Do not derive atoms from route input. **Do not copy the two `Code.ensure_loaded?/1` calls** at lines 28 and 92: `PERF-01` explicitly requires zero `Code` calls during Catalog build. Preserve the on-demand, pure build; no ETS, `:persistent_term`, registry process, watcher, or cache.

**Normalization and duplicate checks:** lines 66-95 constrain Book Story modules to the Book namespace and require the compiled Story callback; lines 137-173 validate callable functions and reject duplicate identities. Extend those validators rather than adding an evaluation path.

---

### `lib/fablebook/component_info.ex` (adapter / utility, transform)

**Closest partial analog:** `lib/fablebook/render.ex`, `operator_contract/0`.

`ComponentInfo` is a new seam; the existing code has one current reader of Phoenix component reflection but it is embedded in Render. Use that code as the input/output shape reference, then keep `__components__/0` access in the dedicated adapter only.

**Reflection and normalized contract shape** (`lib/fablebook/render.ex`, lines 38-55):

```elixir
def operator_contract do
  case __components__() do
    %{operator_content: %{attrs: attrs, slots: slots}} when attrs != [] or slots != [] ->
      %{
        "status" => "present",
        "declaration" => %{
          "component" => "Fablebook.Render.operator_content/1",
          "doc" => @operator_content_doc,
          "attrs" => Enum.map(attrs, &contract_attr/1),
          "slots" => Enum.map(slots, &contract_slot/1)
        }
      }

    _ ->
      %{"status" => "missing", "declaration" => :null}
  end
end
```

The existing bundle contract test (`hosts/operator/test/bundle_test.exs:31-68`) compares this public contract with both the generated artifact and raw Phoenix metadata. Reuse that contract-test shape for floor/latest/canary lanes and injected reflection failure. Normalize attrs/slots before exposing them; ADR 0008 says Phoenix reflection is undocumented and its ordering is not declaration order. On reflection failure, return a safe degraded result and let the Book-owned explicit fallback drive controls only for that component. Normal Unstoried rows remain read-only; use no invented values.

---

### `lib/fablebook/book_live.ex` (LiveView controller / component, request-response and refresh)

**Analog:** `lib/fablebook/book_live.ex`

**Route action dispatch** (lines 7-31):

```elixir
def mount(_params, %{"book" => book}, socket) when is_atom(book) do
  {:ok, assign_defaults(socket, book)}
end

@impl Phoenix.LiveView
def handle_params(params, uri, socket) do
  case socket.assigns.live_action do
    :catalog -> {:noreply, assign_catalog(params, uri, socket)}
    :book -> {:noreply, assign_book(params, uri, socket)}
    :journey -> {:noreply, assign_journey(params, uri, socket)}
    :canvas -> {:noreply, assign_canvas(params, uri, socket)}
    _ -> {:noreply, unavailable_socket(socket)}
  end
end
```

**Existing navigation structure** (lines 53-90) uses nested lists and `Phoenix.Component.link` patches, stable paths, and `aria-current="page"`. Add Components alongside the existing Journey tree and render Tier, Section, and Scenario-group names as headings; keep individual Scenario links and IDs unchanged. The existing Journey navigation and overview are implemented through line 100 onward.

**On-demand rebuild and Canvas route** (`assign_catalog/3`, lines 241-257; Canvas resolution, lines 298-322): the LiveView builds through `Fablebook.Catalog.build/1` and resolves a route against exact compiled IDs. Continue to route Canvas output through `Fablebook.Render.render/3` (`book_live.ex:463-467`). Invalid/stale selections use `unavailable_socket/1` and the existing safe state (`book_live.ex:324-350,451-460`); preserve URL and recovery guidance.

**Reload gap:** no `handle_info/2` or reload notification exists in this LiveView today. `handle_params/3` rebuilds after route navigation, which does not meet D-04 for an already-open session. Find a signal in the existing host reload path before choosing an integration. Do not introduce a watcher, cache process, or dependency to create one.

---

### `lib/fablebook/telemetry.ex` (utility / service, event-driven)

**Analog:** none in current source. The domain requirements and ADR 0016 define the contract, but `rg` found no `Fablebook.Telemetry` implementation in `lib/`.

**Contract guidance:** `docs/adr/0016-telemetry-and-errors.md:8-14` specifies `Fablebook.Telemetry.span/3`, an exact event catalogue, metadata restricted to ids/kinds/counts/enums, no attached handlers, and quiet logger metadata. `docs/domain/DOMAIN-MODEL.md:6-40` contains the event names and allowed metadata. For this phase, implement only events required by Story/Catalog behavior; do not expand into deferred render/control/canon events. Follow the existing core's emit-only boundary and add no telemetry-metrics dependency or process.

---

### `hosts/operator/storybook/operator_book.ex` (Book fixture, transform)

**Analog:** `hosts/operator/storybook/operator_book.ex`

**Book metadata shape** (lines 4-13):

```elixir
def __fablebook_book__ do
  %{
    id: "operator",
    title: "Logistify operator console",
    description:
      "A short dispatcher recovery flow from a fictional demo brand. The name is not cleared for real-world use.",
    path: "/admin/dev/fablebook",
    story_modules: [OperatorHost.Book.DispatcherRecovery]
  }
end
```

The same file shows the established compiled Story declaration and scenario annotation at lines 17-27. Extend this fixture with explicit component inventory / Sections and Story subject/tier metadata. It is the Book-owned source for any failure-only fallback declaration; candidate labels, control types, and values must be authored here. Keep Scenarios as plain functions and retain their current compiled data so bundle output remains stable.

---

### `hosts/operator/lib/operator_host.ex` (host route integration, request-response)

**Analog:** same file, lines 137-155 and `hosts/operator/mix.exs:30-51`.

```elixir
if Application.compile_env(:operator_host, :dev_routes, false) do
  scope "/admin/dev" do
    pipe_through :browser
    import Fablebook.Router
    fablebook "/fablebook", OperatorHost.Book
  end

  scope "/admin/dev/fablebook" do
    pipe_through :browser
    live_session :operator_book, session: %{"book" => OperatorHost.Book} do
      live "/book/:book_id", Fablebook.BookLive, :book
      live "/book/:book_id/journey/:story_id", Fablebook.BookLive, :journey
      live "/canvas/:book_id/:story_id/:scenario_id", Fablebook.BookLive, :canvas
    end
  end
end
```

`hosts/operator/mix.exs:30-39` compiles `storybook/` in dev/test and only `lib/` in production; `lib/fablebook/router.ex:26-55` also rejects a production mount. Preserve both boundaries and current routes. The operator app already starts `Phoenix.PubSub` (`operator_host.ex:191-208`), but no existing code-reload notification to open BookLive sessions appears in the inspected host. This file is a possible integration point only if the existing reload mechanism requires a host-side hook; do not add a new supervised process.

---

### `hosts/operator/test/operator_host_test.exs` (integration test, request-response)

**Analog:** same file.

**Navigation and Canvas assertions** (lines 91-114):

```elixir
conn = get(build_conn(), @root)
body = html_response(conn, 200)

assert body =~ "Books"
assert body =~ "Dispatcher recovery"
assert body =~ "A failed shipment"
assert body =~ "aria-current=\"page\""
assert body =~ "aria-label=\"Breadcrumb\""
assert body =~ "href=\"#{@root}/book/operator/journey/dispatcher_recovery?scenario=failed_shipment\""
assert body =~ "src=\"#{@scenario}\""
```

**Exact ID rejection** (lines 601-637) exercises `Catalog.build/1` and rejects case changes or percent-encoded aliases. Add component hierarchy, grouped headings, empty/failure states, and stale-selection/reload assertions beside these tests. Preserve current Book/Journey/Scenario routes and existing Canvas response checks.

---

### `test/fablebook/story_test.exs` (new compile-time contract tests)

**Closest analog:** `test/contract/mount_literal_ast_test.exs`, lines 28-88.

The test constructs accepted and rejected ASTs, captures `CompileError`, and verifies file, line, and actionable description. Reuse that shape for malformed `use Fablebook.Story` options, missing subject/tier, invalid scenario arity/data, duplicate subject/story, and citation-shape failures. Keep test declarations compiled in fixtures and assert generated `__fablebook_story__/0` metadata rather than evaluating source text.

---

### `test/fablebook/catalog_test.exs` (new Catalog contract tests)

**Closest analog:** `hosts/operator/test/operator_host_test.exs`, lines 601-637 and 639 onward.

Reuse fixed compiled Book/Story fixture modules, `Catalog.build/1`, and exact string route assertions. Cover stable module/function identity independent of Scenario group, component-to-Story uniqueness, declared Tier/Section ordering, Unstoried candidate precedence (`default` → `examples` → `values`), and no invented values. Add reload add/delete coverage only through the supported existing host reload signal. Existing Catalog lines 28 and 92 invoke `Code.ensure_loaded?/1`; the performance acceptance requires replacing that behavior before writing a “zero Code calls” test.

---

### `test/fablebook/component_info_test.exs` (new adapter contract tests)

**Closest analog:** `hosts/operator/test/bundle_test.exs`, lines 31-68.

Assert a normalized contract shape, order, and failure result from compiled components. The `bundle_test` pattern compares normalized output with both generated artifact output and raw Phoenix metadata. The new contract must run on supported floor/latest plus LiveView canary and inject a reflection failure; verify explicit fallback/no-fallback states without exposing controls on normal Unstoried rows.

---

### `test/fablebook/catalog_performance_test.exs` (new performance test)

**Analog:** none in current test tree. `docs/adr/0015-performance-gates.md:8-14` is the concrete acceptance contract.

Use fixed compiled fixture modules for 500 and 5,000 Scenarios; preserve the measured gate (5,000 ≤ 1.5s, `t(5000)/t(500) < 15` using median of five) and explicitly trace that Catalog build makes zero `Code` calls. Keep measurements deterministic and separate incidental module-loading setup from the measured build.

---

### `test/fablebook/telemetry_test.exs` (new telemetry contract test)

**Analog:** none in current test tree. Follow `docs/adr/0016-telemetry-and-errors.md:8-14` and `docs/domain/DOMAIN-MODEL.md:6-40`.

Verify every listed phase event is emitted, no other event is emitted, and metadata excludes attr values, assigns, params, rendered markup, paths, and authored user data. Tests may attach a temporary handler; library runtime code must not attach handlers.

## Shared Patterns

### Pure compiled metadata and exact IDs

**Sources:** `lib/fablebook/story.ex:10-55`, `lib/fablebook/catalog.ex:24-64`, ADR 0004 and ADR 0008. Build from compiled declarations and fixed module/function references. Resolve routes by exact strings; never call `String.to_atom/1`, derive modules from route input, or evaluate authored source.

### Closed failures and safe UI states

**Sources:** `lib/fablebook/catalog.ex:24-41`, `lib/fablebook/book_live.ex:324-350,451-460`, `lib/fablebook/error.ex:1-8`. Keep declaration failures as actionable `CompileError`s, Catalog failures as closed `{:error, reason}` tuples, and stale route failures in the existing unavailable state. Do not render a fabricated Scenario or redirect a stale stable URL.

### Development/test-only operator host

**Sources:** `hosts/operator/mix.exs:30-39`, `hosts/operator/lib/operator_host.ex:137-155`, `lib/fablebook/router.ex:26-55`, `bin/verify_operator_host_prod`. Compile `storybook/` in dev/test only and keep the guarded mount absent in production. The existing route setup is the integration point; Phase 10 must not widen it.

### Canvas, fixed bundle, and stable routes

**Sources:** `lib/fablebook/book_live.ex:298-322,411-449,463-467`, `lib/fablebook/render.ex:19-35`, `hosts/operator/test/bundle_test.exs:79-116,455-467`, `hosts/operator/test/operator_host_test.exs:91-114`. Keep Canvas and bundle on shared `Fablebook.Render.render/3` and retain the current route strings. Existing integration tests already verify bundle determinism, sanitized renderer parity, and navigation; reuse them as regression gates rather than changing the renderer for catalog UI work.

### No new stateful infrastructure

**Sources:** context D-04, ADR 0008, and PERF-01. Keep Catalog on-demand and pure. Add no cache, watcher, global process, ETS table, `:persistent_term`, or dependency. The open LiveView reload behavior has no current source analog; the plan must identify an existing host reload signal and prove it reaches `BookLive` before implementation work is split.

## No Analog Found

| File / behavior | Reason | Planner guidance |
|-----------------|--------|------------------|
| `lib/fablebook/telemetry.ex` | ADR/domain contract is explicit, but there is no implementation under `lib/`. | Implement only events in this phase's scope; preserve emit-only behavior and metadata allowlist. |
| `test/fablebook/catalog_performance_test.exs` | No current tagged Catalog performance test exists. | Use ADR 0015 thresholds and traced zero-`Code` calls. |
| `test/fablebook/telemetry_test.exs` | No current telemetry catalogue test exists. | Add exact listed/emitted parity and metadata privacy assertions. |
| Connected LiveView refresh after host reload | `BookLive.handle_params/3` rebuilds on route handling, but the inspected host has no reload notification path to an already-open session. | Resolve against the existing host reload mechanism; stop if the only solution requires a new watcher/cache/dependency. |

## Metadata

**Analog search scope:** `lib/fablebook/`, `hosts/operator/{lib,storybook,test,config}`, `test/contract/`, and the phase CONTEXT/RESEARCH integration lists.  
**Files scanned:** 13 existing source/test analogs, plus the two phase inputs and relevant ADR/domain contracts.  
**Pattern extraction date:** 2026-12-01

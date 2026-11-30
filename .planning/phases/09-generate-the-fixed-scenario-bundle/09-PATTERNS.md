# Phase 9: Generate the fixed Scenario bundle - Pattern Map

**Mapped:** 2026-11-30
**Files analyzed:** 8 new or modified source/test artifacts
**Analogs found:** 6 / 8

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| lib/fablebook/render.ex | component / renderer | transform | lib/fablebook/book_live.ex:457-499 | exact presentation behavior |
| lib/fablebook/book_live.ex | component / LiveView adapter | request-response | same file:194-205, 292-313 | exact |
| lib/fablebook/bundle.ex | utility / serializer | transform, batch, file-I/O | none | no analog |
| hosts/operator/lib/mix/tasks/fablebook.bundle.ex | utility / Mix command | request-response, file-I/O | hosts/operator/mix.exs:30-38; bin/verify_operator_host_prod:64-84 | partial boundary only; no task analog |
| hosts/operator/storybook/operator_book.ex | model / fixed Scenario declaration | transform | same file:24-49 | role-match; no Contract declaration |
| hosts/operator/test/bundle_test.exs | test | request-response, file-I/O | hosts/operator/test/operator_host_test.exs:136-155, 520-633 | role-match |
| hosts/operator/test/fixtures/bundles/failed_shipment.md (proposed golden location) | test fixture | batch / expected artifact | test/contract/prod_guard_message_test.exs:14-24 | exact snapshot pattern |
| bin/verify_operator_host_prod | test / production-boundary verifier | batch | same file:64-84 | exact |

The task path above is the location suggested by RESEARCH.md. Its production placement needs resolution: the current host compiles all of lib/ in prod, while the locked phase boundary excludes the bundle entry point from prod. Put the task in a source path compiled only for dev/test, or otherwise prove that its Mix task module is absent in prod. Do not rely on a runtime MIX_ENV check alone to establish compile-time exclusion.

The golden filename is not fixed upstream; use a stable tracked fixture path under the operator host test tree. The Bundle and task modules have no current implementation analogs in the tracked source.

## Pattern Assignments

### lib/fablebook/render.ex (component / renderer, transform)

**Analog:** lib/fablebook/book_live.ex

The existing Canvas presentation lives in one private HEEx function. Extract its presentation body into the shared render seam and keep the Canvas wrapper and host behavior at the call site.

**LiveView import and Canvas call site** (lib/fablebook/book_live.ex:1-3, 194-205):

~~~elixir
use Phoenix.LiveView
~~~

~~~heex
    <div :if={@live_action == :canvas} class="canvas-document" data-canvas-document>
      <div
        :if={@scenario_result}
        id="canvas-screen"
        phx-hook="FablebookCanvas"
        data-screen={@scenario_id}
      >
        <%= if match?(%Phoenix.LiveView.Rendered{}, @scenario_result) do %>
          {@scenario_result}
        <% else %>
          <.scenario_content scenario={@scenario_result} />
        <% end %>
      </div>
    </div>
~~~

**Core presentation pattern** (lib/fablebook/book_live.ex:457-499):

~~~elixir
defp scenario_content(assigns) do
  ~H"""
  <div class="operator-preview" data-screen={@scenario.id}>
    <main>
      <article class="operator-content">
        <header class="preview-header">
          <p class="preview-brand">Logistify — dispatcher console</p>
          <h1>{@scenario.title}</h1>
          <p class="status-word">{@scenario.status}</p>
        </header>

        <p :if={@scenario.summary} class="preview-summary">{@scenario.summary}</p>
        <dl class="record-facts">
          <div :for={fact <- @scenario.facts}>
            <dt>{fact.label}</dt>
            <dd>{fact.value}</dd>
          </div>
        </dl>
        <p :if={@scenario.facts == []} class="empty-scenario">
          No source-backed details are available for this screen.
        </p>
        <section
          :if={@scenario.action != []}
          class="illustrative-actions"
          aria-label="Illustrative actions"
        >
          <h2>Illustrative actions</h2>
          <span :for={action <- @scenario.action} class="illustrative-action">
            Illustrative: {action}
          </span>
        </section>
      </article>
    </main>
    <footer class="illustrative-notice" role="contentinfo">
      Illustrative records and actions · no live dispatch or external changes.
    </footer>
  </div>
  """
end
~~~

Reuse the markup and its conditional/empty-state behavior through Fablebook.Render.render/3 for both consumers. Keep the Canvas document wrapper, hook, iframe, navigation, and host shell outside the pure presentation seam. The current function returns HEEx directly and has no local error branch; use ADR 0022's declared seam return contract when extracting it.

### lib/fablebook/book_live.ex (component / LiveView adapter, request-response)

**Analog:** the existing Canvas path in the same file

**Identity resolution and failure handling** (lib/fablebook/book_live.ex:292-313):

~~~elixir
with {:ok, catalog} <- Fablebook.Catalog.build(socket.assigns.book_module),
     {:ok, info} <- Fablebook.Catalog.resolve_book(catalog, book_id),
     {:ok, entry} <- Fablebook.Catalog.resolve(catalog, book_id, story_id, scenario_id),
     true <- canonical_canvas_uri?(uri, info, entry) do
  assign(socket,
    catalog: catalog,
    book_info: info,
    stories: catalog.stories,
    scenarios: scenario_entries(catalog),
    scenario_result: invoke_scenario(entry),
    scenario_id: entry.id,
    unavailable: false,
    page_title: "#{entry.title} — #{info.title}"
  )
else
  _ -> unavailable_socket(socket)
end
~~~

**Trusted invocation** (lib/fablebook/book_live.ex:395-401):

~~~elixir
defp invoke_scenario(%{module: module, function: function, arity: 0}) do
  apply(module, function, [])
end

defp invoke_scenario(%{module: module, function: function, arity: 1}) do
  apply(module, function, [%{}])
end
~~~

The Mix task should mirror the Catalog resolution boundary, but with the locked fixed IDs. The Catalog's module/function references come from the compiled Book; do not translate command arguments into atoms or modules. Its exact string API is implemented in lib/fablebook/catalog.ex:43-50.

### lib/fablebook/bundle.ex (utility / serializer, transform and file-I/O)

**Analog:** none found.

No tracked module currently constructs a context bundle, writes deterministic Markdown/JSON artifacts, or validates canonical output containment. Treat this as a new explicit projection: approved Scenario fields, source-manifest citations, declared Contract status, sanitized renderer output, and not-run browser checks. Do not serialize the whole Canvas assigns or host connection/session state. Use the accepted ADR 0010 schema and deterministic ordering; keep path validation before output side effects per D-07.

Fablebook.Catalog is the trusted identity boundary, not a serialization precedent. There is no implementation of Fablebook.Bundle in the tracked core library despite the domain model naming that bounded context.

### hosts/operator/lib/mix/tasks/fablebook.bundle.ex (utility / Mix command, request-response and file-I/O)

**Analog:** no local Mix task found. The closest boundary examples are hosts/operator/mix.exs and bin/verify_operator_host_prod.

**Existing source-path boundary** (hosts/operator/mix.exs:30-38):

~~~elixir
defp elixirc_paths(:prod) do
  if System.get_env("FABLEBOOK_OPERATOR_UNGUARDED") == "1" do
    ["lib", "unguarded"]
  else
    ["lib"]
  end
end

defp elixirc_paths(_env), do: ["lib", "storybook"]
~~~

**Existing production control** (bin/verify_operator_host_prod:64-70):

~~~sh
production_probe='routes = Phoenix.Router.routes(OperatorHost.Router); true = Enum.any?(routes, &(&1.path == "/" and &1.verb == :get and &1.plug == OperatorHost.Home)); false = Enum.any?(routes, &String.starts_with?(&1.path, "/admin/dev/fablebook")); host_beams = Path.wildcard(Path.join(Mix.Project.compile_path(), "*.beam")); host_modules = Enum.map(host_beams, fn beam -> {:ok, {module, [_ | _]}} = :beam_lib.chunks(String.to_charlist(beam), [:compile_info]); module end); false = Enum.any?(host_modules, fn module -> name = Atom.to_string(module); name == "Elixir.OperatorHost.Book" or String.starts_with?(name, "Elixir.OperatorHost.Book.") end); false = Code.ensure_loaded?(OperatorHost.Book); false = OperatorHost.Endpoint.config(:server); false = Code.ensure_loaded?(Bandit.PhoenixAdapter); false = Code.ensure_loaded?(HPAX); false = Code.ensure_loaded?(ThousandIsland); IO.write("production boundary passed")'

run_mix prod clean >/dev/null
run_mix prod compile --warnings-as-errors >/dev/null
production_output="$(cd -- "$host_dir" && FABLEBOOK_OPERATOR_SECRET_KEY_BASE="$(openssl rand -hex 64)" FABLEBOOK_OPERATOR_SERVER=1 MIX_ENV=prod mix run -e "$production_probe")"
[[ "$production_output" == *"production boundary passed"* ]] ||
  fail "the host production build retained Book code, routes, or adapter packages"
~~~

The current prod source path always includes lib/, so the suggested lib/mix/tasks location would compile the new entrypoint into prod unless the implementation changes the placement or compile boundary. Extend the existing production probe to assert the bundle task cannot be loaded if it is meant to be absent, and retain the reachable-mount negative control at lines 72-84. Keep the --out argument required and resolve relative paths from the task's current working directory.

### hosts/operator/storybook/operator_book.ex (model / fixed Scenario declaration, transform)

**Analog:** the selected compiled Scenario in the same file

**Scenario value and citations** (hosts/operator/storybook/operator_book.ex:20-49, 80-82):

~~~elixir
@source_commit "6189eb2f013496644ece948f287d69a6695c1156"
@source_file "records/logistify/logistify-records.json"
@source_url "https://github.com/szTheory/logistify-brand/blob/#{@source_commit}/#{@source_file}"

@scenario title: "A failed shipment",
          desc: "A failed driver stop reaches the dispatcher, who sees the shipment as Failed.",
          state: :failed
def failed_shipment do
  %{
    id: "failed_shipment",
    title: "A failed shipment",
    status: "Failed",
    summary: "Nobody was at the dock.",
    facts: [
      %{label: "Shipment", value: "LGX-0417-DE"},
      %{label: "Route", value: "Hamburg to Lyon"},
      %{label: "Driver before reassignment", value: "M. Keller"},
      %{label: "Failure reported", value: "2026-11-10 14:20 +01:00"}
    ],
    action: ["Reassign", "Try again"],
    citations: [
      citation("/flows/1", "Dispatcher recovery flow"),
      citation("/cases/9", "A failed shipment"),
      citation("/shipments/0", "LGX-0417-DE"),
      citation("/drivers/0", "M. Keller"),
      citation("/events/2", "Failure event"),
      citation("/copy/console-failed-note", "Failure message"),
      citation("/copy/console-failed-reassign", "Reassign action"),
      citation("/copy/console-failed-retry", "Try again action")
    ]
  }
end

defp citation(pointer, section) do
  %{path: @source_file, section: "#{section} — JSON Pointer #{pointer}", url: @source_url}
end
~~~

The current Fablebook.Story macro accepts but ignores _opts (lib/fablebook/story.ex:10-15) and records only Scenario id, function, arity, and metadata (lines 18-27). The selected map has no declared component Contract. Pattern-match only the fixed data/citation declaration here; first locate an existing declared Contract elsewhere. If none exists, plan a minimal explicit declaration, and keep missing evidence visible. Never derive a Contract from rendered HTML.

### hosts/operator/test/bundle_test.exs (test, request-response and file-I/O)

**Analog:** hosts/operator/test/operator_host_test.exs

**Canvas integration assertions** (hosts/operator/test/operator_host_test.exs:136-155):

~~~elixir
test "the fixed Scenario resolves through the actual host Canvas" do
  conn = get(build_conn(), @scenario)
  body = html_response(conn, 200)

  assert body =~ "data-canvas-document"
  assert body =~ "data-screen=\"failed_shipment\""
  assert body =~ "LGX-0417-DE"
  assert body =~ "Hamburg to Lyon"
  assert body =~ "Nobody was at the dock."
  assert body =~ "Illustrative records and actions · no live dispatch or external changes."
  refute body =~ "records/logistify/logistify-records.json"
  refute body =~ "JSON Pointer"
  refute body =~ "https://github.com/szTheory/logistify-brand/blob/#{@commit}/"
end
~~~

**Source citation and display checks** (hosts/operator/test/operator_host_test.exs:520-560, 563-583):

~~~elixir
manifest = @source_manifest |> File.read!() |> Jason.decode!()
records = @source_records |> File.read!() |> Jason.decode!()

manifest_pointers =
  manifest["sources"]
  |> Enum.find(&(&1["path"] == "records/logistify/logistify-records.json"))
  |> Map.fetch!("excerpts")
  |> Map.new(&{&1["citation"], &1})

{:ok, catalog} = Fablebook.Catalog.build(OperatorHost.Book)

scenarios =
  for(story <- catalog.stories, scenario <- story.scenarios, do: scenario)
  |> Map.new(&{&1.id, &1})
~~~

~~~elixir
for {scenario_id, expected} <- @source_expectations do
  scenario_entry = Map.fetch!(scenarios, scenario_id)
  scenario = apply(scenario_entry.module, scenario_entry.function, [])
  body = get(build_conn(), scenario_path(scenario_id)) |> html_response(200)

  assert scenario_entry.title == expected.title
  assert scenario_entry.description == expected.description
  assert scenario.title == expected.title
  assert scenario.status == expected.status
  assert body =~ expected.title
  refute body =~ "records/logistify/logistify-records.json"
~~~

~~~elixir
for pointer <- expected.pointers do
  excerpt = Map.fetch!(manifest_pointers, "pointer: #{pointer}")
  source_value = resolve_pointer(records, pointer)
  assert source_value != :missing

  excerpt_value = excerpt |> Map.fetch!("base64") |> Base.decode64!() |> Jason.decode!()
  assert excerpt_value == source_value
end
~~~

The existing suite checks Canvas host behavior, fact fidelity, source excerpts, and exact string IDs. Add bundle-specific tests in a focused host file: only the selected identity, missing-evidence representation, sanitized shared-render bytes, stable files/digest, redaction canaries, and allowed/escaping output paths. Reuse the fixed source fixture rather than importing additional source assets.

### hosts/operator/test/fixtures/bundles/failed_shipment.md (test fixture, expected artifact)

**Analog:** test/contract/prod_guard_message_test.exs

**Snapshot comparison pattern** (test/contract/prod_guard_message_test.exs:4-5, 14-24):

~~~elixir
@snapshot Path.expand("../snapshots/prod_guard_message.txt", __DIR__)

test "the prod CompileError text matches its snapshot and the README heading" do
  description = prod_description()
  snapshot = File.read!(@snapshot)

  assert description == snapshot, """
  The prod guard message differs from #{Path.relative_to_cwd(@snapshot)}.

  Actual:
  #{description}
  Snapshot:
  #{snapshot}
  """
end
~~~

Keep the bundle text golden as a reviewed text fixture and compare the exact deterministic Markdown bytes. Use only approved fixed Scenario/source fixture values; mark browser checks not-run.

### bin/verify_operator_host_prod (test / production-boundary verifier, batch)

**Analog:** the existing verifier in the same file

The current verifier builds dev/test and prod separately, verifies that compiled Book modules and routes are absent in prod, then tests that an unguarded reachable mount fails. Preserve that control and extend the prod probe to cover the new entry point when the implementation claims it is excluded.

**Reachable-mount negative control** (bin/verify_operator_host_prod:72-76, 80-83):

~~~sh
run_mix prod clean >/dev/null
set +e
negative_output="$(cd -- "$host_dir" && FABLEBOOK_OPERATOR_UNGUARDED=1 MIX_ENV=prod mix compile --warnings-as-errors 2>&1)"
negative_status=$?
set -e
~~~

~~~sh
[[ "$negative_status" -ne 0 ]] || fail "the reachable production mount unexpectedly compiled"
[[ "$canonical_count" == "1" ]] || fail "expected one canonical production error, found $canonical_count"
[[ "$negative_output" == *"Application.compile_env(:operator_host, :dev_routes)"* ]] ||
  fail "the reachable production mount emitted the wrong diagnostic"
~~~

## Shared Patterns

### Scenario selection

**Source:** lib/fablebook/catalog.ex:43-50; hosts/operator/test/operator_host_test.exs:597-633

~~~elixir
def resolve(%{book: %{id: book_id}, stories: stories}, book_id, story_id, scenario_id)
    when is_binary(book_id) and is_binary(story_id) and is_binary(scenario_id) do
  Enum.find_value(stories, :error, &matching_story(&1, story_id, scenario_id))
end

def resolve(_catalog, _book_id, _story_id, _scenario_id), do: :error
~~~

Apply exact string matching to the fixed Book/Story/Scenario IDs. The existing test asserts a case-changed Book ID, Story ID, escaped Scenario ID, and empty ID fail closed. Do not add dynamic module/function dispatch from CLI values.

### Canvas presentation and host behavior

**Source:** lib/fablebook/book_live.ex:194-205, 457-499

Share only the presentational markup with the bundle. Preserve the iframe, LiveView hook, document wrapper, navigation, root layout, and host security headers on the Canvas path. Existing host tests assert citations stay out of hosted Canvas output while approved content remains visible.

### Source evidence

**Source:** hosts/operator/storybook/operator_book.ex:20-22, 40-49, 80-82; hosts/operator/test/operator_host_test.exs:563-593

Carry the pinned repository/revision and repository-relative source path with each citation. Tests resolve each JSON Pointer against the pinned record and compare it to the verified manifest excerpt. Do not cite Scenario facts without a corresponding supported claim or turn missing source fields into values.

### Development/test and production boundary

**Source:** hosts/operator/mix.exs:30-38; bin/verify_operator_host_prod:64-84

The operator Book compiles through the host's dev/test-only storybook source path. Preserve the clean production build and reachable-mount rejection; add a specific negative assertion for the bundle entry point. Do not put a new task under always-compiled lib/ without resolving this boundary.

### Deterministic text golden

**Source:** test/contract/prod_guard_message_test.exs:14-24

Resolve a fixture relative to __DIR__, read it as bytes, and compare the generated text exactly. Keep volatile values and host-local paths out of the golden and both output artifacts.

## No Analog Found

| File | Role | Data Flow | Reason |
|------|------|-----------|--------|
| lib/fablebook/bundle.ex | utility / serializer | transform, batch, file-I/O | No tracked bundle serializer or canonical output writer exists. |
| hosts/operator/lib/mix/tasks/fablebook.bundle.ex | utility / Mix command | request-response, file-I/O | No tracked project Mix task implementation exists; only host compile-path and script verification controls are analogs. |

There is also no current declared Contract in the inspected Story macro or selected Scenario. Keep the Contract source investigation bounded and explicit before deciding whether operator_book.ex needs a declaration change.

## Metadata

**Analog search scope:** lib/fablebook, hosts/operator/lib, hosts/operator/storybook, hosts/operator/test, bin, and targeted root test snapshot files.
**Tracked-source gate:** all named source/test analogs were verified with git ls-files; no ignored capability mirror was used.
**Pattern extraction date:** 2026-11-30

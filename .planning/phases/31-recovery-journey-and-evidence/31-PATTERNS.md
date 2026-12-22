# Phase 31: Recovery Journey and evidence - Pattern Map

**Mapped:** 2026-12-22
**Files analyzed:** 26 entries (5 new, 21 modified)
**Analogs found:** 25 / 26

Every analog path below was verified with `git ls-files -- <path>` in this checkout (tracked source, not a build or capability mirror).

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `hosts/operator/test/journey_catalog_test.exs` (new) | test | integration (LiveView render) | `hosts/operator/test/catalog_ui_test.exs` | exact |
| `hosts/operator/test/journey_action_test.exs` (new) | test | transform (render fragment → DOM query) | `hosts/operator/test/canon_copy_test.exs` | exact |
| `31-UAT.md` (new, phase review record) | config (planning artifact) | — | `.planning/VERIFICATION.md` | partial |
| `lib/fablebook/canon/entry.ex` | model | transform (frontmatter → struct) | itself | exact |
| `lib/fablebook/catalog.ex` | service | batch (canon × stories → catalog) | `build_coverage/2` in same file | exact |
| `lib/fablebook/book_live.ex` | controller (LiveView) | request-response | `assign_journey/3` in same file | exact |
| `hosts/operator/storybook/operator_book.ex` | config (Book + session provider) | request-response | itself | exact |
| `hosts/operator/lib/operator_host.ex` | route | request-response | same `live_session` block | exact |
| `hosts/vanilla/lib/vanilla_web/router.ex` | route | request-response | same file | exact |
| `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex` | middleware | request-response | itself (delete) | exact |
| `hosts/operator/design/product/journeys/dispatcher-recovery.md` | config (canon entry) | file-I/O | itself + fixture twin | exact |
| `test/fixtures/canon/product/journeys/dispatcher-recovery.md` | config (fixture) | file-I/O | operator journey entry | exact |
| `test/support/fablebook/canon_fixtures.ex` | config (fixture Book) | — | itself | exact |
| `assets/css/fablebook.css` + `priv/static/fablebook.css` | config (style) | transform | `.journey-*`, `.foundations-status` | exact |
| `hosts/operator/test/operator_browser_test.exs` | test | event-driven (browser) | itself | exact |
| `hosts/operator/test/fixtures/manifest/index.json` | config (generated output) | file-I/O | itself (regenerate) | exact |
| `bin/verify_operator_host` | config (script) | batch | itself | exact |
| `hosts/operator/test/canon_test.exs` | test | integration | itself | exact |
| `hosts/operator/test/catalog_ui_test.exs` | test | integration | itself | exact |
| `hosts/operator/test/operator_host_test.exs` | test | integration | itself | exact |
| `hosts/operator/test/catalog_reload_test.exs` | test | integration | itself | exact |
| `hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs` | test | event-driven | itself | exact |
| `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs` | test | event-driven | itself | exact |
| `hosts/vanilla/test/fixtures/long_names_canon/**` (new) | config (test canon fixture) | file-I/O | `hosts/operator/design/**` + `test/fixtures/canon/**` | exact |
| `hosts/vanilla/test/vanilla_web/long_names_canon_test.exs` (new) | test | integration (canon build + router) | `test/fablebook/canon/catalog_integration_test.exs` | exact |
| `test/fablebook/catalog_test.exs` | test | unit | itself + fixture Book modules | exact |
| `test/fablebook/canon/catalog_integration_test.exs` | test | integration | itself | exact |
| `hosts/operator/storybook/driver_app.ex` | config (stale comment) | — | itself | exact |

---

## Pattern Assignments

### `lib/fablebook/canon/entry.ex` (model, transform)

**Analog:** itself. The change is one additive field; no new pattern.

**Struct and enforced keys** (lines 10-11):
```elixir
@enforce_keys [:id, :kind, :status, :owner, :reviewed, :file, :data, :body]
defstruct [:id, :kind, :status, :owner, :reviewed, :layer, :file, :data, :body]
```

**`from_frontmatter/2` already receives `key_lines` and discards it** (lines 32-52). Add `key_lines` to `@type t`, add it to the struct (not `@enforce_keys`; a default of `%{}` keeps every existing construction site valid), and assign it in the `{:ok, %__MODULE__{...}}` block.

**Error helper to keep reusing** (lines 176-185):
```elixir
defp error(file, key_lines, key, value, fix) do
  {:error,
   Error.new(:canon_invalid, @message, %{
     file: file,
     line: Map.get(key_lines, key, 1),
     key: key,
     value: value,
     fix: fix
   })}
end
```

`key_lines` is what turns `line: 1` into a real line for the journey-shape errors the UI-SPEC requires ("file, line, key, value and fix"). No other module needs changing for this.

---

### `lib/fablebook/catalog.ex` (service, batch)

**Analog:** `build_coverage/2` in the same file — "resolve canon against stories, halt on the first error".

**Catalog map type to extend** (lines 88-95):
```elixir
@type catalog :: %{
        book: map(),
        pages: [page()],
        stories: [story()],
        components: [component()],
        canon: Canon.t() | nil,
        coverage: coverage()
      }
```
Add `journeys: [journey()]` and one `@type journey`. The catalog is a plain map, so there is no `@enforce_keys` to update; no test pins `Map.keys(catalog)`.

**Build pipeline to insert into** (lines 155-178):
```elixir
defp build_raw(book_module, reader) do
  with {:ok, declaration} <- book_declaration(book_module),
       {:ok, book} <- normalize_book(declaration, book_module),
       {:ok, canon} <- load_canon(book.canon),
       {:ok, modules} <- story_modules(book, book_module),
       {:ok, stories} <- build_stories(modules, book),
       :ok <- ensure_unique_ids(stories),
       {:ok, coverage} <- build_coverage(stories, canon),
       {:ok, components} <- build_components(book.components, stories, reader) do
    {:ok,
     %{
       book: book,
       pages: book.pages,
       stories: stories,
       components: components,
       canon: canon,
       coverage: coverage
     }}
  else
    false -> {:error, :invalid_attrs}
    {:error, reason} -> {:error, reason}
    _ -> {:error, :invalid_attrs}
  end
end
```
Insert `{:ok, journeys} <- resolve_journeys(canon, stories)` after `build_coverage` (it needs both `canon` and `stories`) and add `journeys: journeys` to the returned map.

**Fail-closed template to copy** (lines 1019-1028):
```elixir
defp build_coverage(stories, %Canon{} = canon) do
  personas = canon_entries(canon, "persona")
  jobs = canon_entries(canon, "job")
  {findings, _waived} = citation_findings(stories, personas, jobs)

  case Enum.find(findings, &(&1.status == :error)) do
    nil -> {:ok, coverage(stories, canon)}
    %{error: %Error{} = error} -> {:error, error}
  end
end
```
Use the same two-clause shape: `defp resolve_journeys(nil, _stories), do: {:ok, []}` then the `%Canon{}` clause that reduces and halts on the first `{:error, %Error{}}`.

**Error construction to copy** (lines 1142-1154):
```elixir
defp coverage_error(story, scenario, %{kind: kind, id: id}, _issue) do
  {file, line} = scenario_source(scenario)

  Error.new(:broken_citation, "A Scenario cites a record absent from the Book canon", %{
    kind: kind,
    id: id,
    story_id: story.id,
    scenario_id: scenario.id,
    file: file,
    line: line,
    fix: "Add the #{kind} to the Book canon or cite an existing id"
  })
end
```
Both `:canon_invalid` and `:broken_citation` already exist in `Fablebook.Error`'s closed `@types` (lines 9-29), so no error-type change is needed.

---

### `lib/fablebook/book_live.ex` (controller, request-response)

**Analog:** the shipped `:journey` action in the same file. Five edits, each a copy of an existing clause.

**Session mount — the line to delete** (line 18):
```elixir
|> assign(:journey_previews, Map.get(session, "journey_previews", %{}))
```
Leave `book`, `asset_base`, `csp_nonce_assign_key` and `csp_nonce` (lines 12-22) untouched.

**Sidebar Journeys group to switch from Stories to canon Journeys** (lines 543-586). The shipped block iterates `@stories`, nests `.scenario-groups`, and hides children with `!@journey_previews[story.id]` (line 562). The replacement is childless, driven by `catalog.journeys`, and keeps the existing classes so the current-page cue keeps working:
```elixir
<section class="journey-navigation" aria-labelledby="journeys-heading">
  <h2 id="journeys-heading" class="catalog-collection-heading">
    <.link patch={journeys_path(@book_info)} aria-current={if @book_view == "journeys", do: "page"}>
      Journeys
    </.link>
  </h2>
  <ul class="journey-list"> ... </ul>
</section>
```
Keep `id="journeys-heading"` and the `.journey-link` class: `catalog_ui_test.exs:280` asserts `index(body, ~s(id="journeys-heading")) < index(body, ">Screens</h2>")`, and `assets/css/fablebook.css:337-365` styles the cue on `.journey-link[aria-current="page"]`.

**Overview collection to switch** (lines 630-653). Keep `id="book-overview-journeys-heading"` and `class="book-overview-journeys"` or update the regex extraction at `operator_host_test.exs:169-170` in the same plan. The `@journey_previews` conditionals at lines 638/641 go away with the map.

**Story-route Journey view to simplify** (lines 670-726). The `.journey-view` shell, breadcrumb and `h1` stay; the `:if={@journey_previews[...]}` branches at 687-703 collapse to the "Available states" section, and `journey_steps/1` (lines 1074-1122) is deleted with its only caller.

**New action clause** — copy the dispatch shape at lines 1197-1208:
```elixir
defp assign_current_route(socket, params, uri) do
  socket = assign(socket, :selected_screen, nil)

  case socket.assigns.live_action do
    :screen -> assign_screen(params, uri, socket)
    :catalog -> assign_catalog(params, uri, socket)
    :book -> assign_book(params, uri, socket)
    :journey -> assign_journey(params, uri, socket)
    :canvas -> assign_canvas(params, uri, socket)
    _ -> unavailable_socket(socket)
  end
end
```
Add `:journey_detail -> assign_journey_detail(params, uri, socket)`.

**Resolver `with` chain to copy** (lines 1311-1323):
```elixir
defp assign_journey(%{"book_id" => book_id, "story_id" => story_id} = params, uri, socket) do
  with %{book: _book} = catalog when not is_nil(catalog) <- socket.assigns.catalog,
       {:ok, info} <- Fablebook.Catalog.resolve_book(catalog, book_id),
       story when not is_nil(story) <- Enum.find(catalog.stories, &(&1.id === story_id)),
       scenario_id = Map.get(params, "scenario"),
       true <- canonical_journey_uri?(uri, info, story, scenario_id) do
    assign_journey_selection(socket, catalog, info, story, scenario_id)
  else
    _ -> unavailable_socket(socket)
  end
end
```
The detail version looks the journey up in `catalog.journeys` by `journey_id` and calls `canonical_journey_detail_uri?/3`.

**Path helpers** (lines 1528-1542):
```elixir
defp book_path(info), do: "#{info.path}/book/#{info.id}"
defp journeys_path(info), do: "#{book_path(info)}?view=journeys"
defp journey_path(info, story), do: "#{book_path(info)}/journey/#{URI.encode_www_form(story.id)}"
```
Add `defp journey_detail_path(info, journey), do: "#{book_path(info)}/journeys/#{URI.encode_www_form(journey.id)}"`.

**Canonical query check** (lines 1595-1602 and 1614-1616):
```elixir
defp canonical_journey_uri?(uri, info, story, scenario_id) do
  parsed = URI.parse(uri)
  expected_query = if is_binary(scenario_id), do: "scenario=#{URI.encode_www_form(scenario_id)}", else: nil
  parsed.path === journey_path(info, story) and canonical_query?(parsed.query, expected_query)
end

defp canonical_query?(query, expected), do: URLState.without_state?(query, expected)
```
The detail route passes `nil` as `expected_query`, exactly like `canonical_canvas_uri?/3` (lines 1604-1607).

**Delete with the map:** `journey_previews` defaults at line 1133, the `assign_journey_entry` branch at 1335-1343, and `journey_steps/1` at 1074-1122.

---

### `lib/fablebook/catalog_components/foundations.ex` (component, transform — READ-ONLY analog)

**Read-only:** this file is not modified by Phase 31. It is read for its assign-then-render shape and `status_badge/1` so the Journey status badge matches the shipped Foundations badge; the Journey chrome lives in `book_live.ex` and `fablebook.css`.

**Analog:** itself. Reuse the assign-then-render shape and the status badge; do not extend `CatalogComponents.tier_groups/1` (it groups components by tier, a different domain).

**Assign block + proposal note** (lines 44-73):
```elixir
attr :catalog, :map, required: true
attr :canon, :map, required: true
attr :scenario_path, :any, required: true

def foundations(assigns) do
  canon = assigns.canon
  ...
  assigns =
    assigns
    |> assign(:proposal_note?, proposal_note?(canon))
    ...
```
```elixir
<p :if={@proposal_note?} class="foundations-proposal-note">
  Entries marked proposal or assumed await a person's confirmation.
</p>
```

**Status badge** (lines 393-399):
```elixir
attr :status, :string, required: true

defp status_badge(assigns) do
  ~H"""
  <span class="foundations-status" data-status={@status}>{@status}</span>
  """
end
```
The UI-SPEC aliases `.foundations-status` as `.journey-status`; either reuse the class or copy the markup with a `journey-status` class (the CSS at `assets/css/fablebook.css:992-1011` is the geometry to copy).

---

### `hosts/operator/storybook/operator_book.ex` (config, request-response)

**Analog:** itself. Two edits: the title on line 7 and the session module at 119-162.

**Title** (line 7) — change `"Logistify operator console"` to `"Logistify"`. Keep the line count identical: `hosts/operator/test/fixtures/manifest/index.json` records `source: {file, line}` for every Story and Scenario, and `catalog_reload_test.exs` asserts a diagnostic position (Pitfall 3).

**Session provider to replace** (lines 119-162):
```elixir
defmodule OperatorHost.Book.JourneyPreview do
  @moduledoc false

  @doc false
  def session(conn) do
    %{
      "book" => OperatorHost.Book,
      "journey_previews" => %{ ... },
      "asset_base" => "/admin/dev/fablebook/assets",
      "csp_nonce_assign_key" => :csp_nonce,
      "csp_nonce" => conn.assigns[:csp_nonce]
    }
  end
end
```
Drop the `"journey_previews"` key and rename the module (e.g. `OperatorHost.Book.Session`), because the name would otherwise lie. Update the reference at `hosts/operator/lib/operator_host.ex:147` in the same commit.

---

### `hosts/operator/lib/operator_host.ex` (route, request-response)

**Analog:** the same `live_session` block, lines 140-159.

```elixir
if Application.compile_env(:operator_host, :dev_routes, false) do
  scope "/admin/dev" do
    pipe_through(:browser)

    get("/fablebook/assets/css-:digest", Fablebook.Assets, :css, as: :fablebook_asset_css)
    get("/fablebook/assets/js-:digest", Fablebook.Assets, :js, as: :fablebook_asset_js)

    live_session :operator_book, session: {OperatorHost.Book.JourneyPreview, :session, []} do
      live("/fablebook", Fablebook.BookLive, :catalog)
      live("/fablebook/book", Fablebook.BookLive, :unavailable)
      live("/fablebook/book/:book_id", Fablebook.BookLive, :book)
      live("/fablebook/book/:book_id/journey/:story_id", Fablebook.BookLive, :journey)
      live("/fablebook/book/:book_id/screen/:component_id", Fablebook.BookLive, :screen)
      live("/fablebook/book/*rest", Fablebook.BookLive, :unavailable)
      ...
```
Add `live("/fablebook/book/:book_id/journeys/:journey_id", Fablebook.BookLive, :journey_detail)` **before** the `*rest` fallback (line 153), inside the existing `live_session`. The library macro (`lib/fablebook/router.ex:73-108`) does not own Book routes, so the host declares them.

---

### `hosts/vanilla/lib/vanilla_web/router.ex` (route, request-response)

**Analog:** same file, lines 30-38 and 69-80.

**Pipeline — remove the preview plug** (line 33 and the `LongNamesRouter` copy at line 12):
```elixir
pipeline :browser do
  plug :accepts, ["html"]
  plug :fetch_session
  plug VanillaWeb.Plugs.E2eJourneyPreview
  plug :fetch_live_flash
  ...
```
**Route block** (lines 74-80):
```elixir
live_session :vanilla_workbench, session: {VanillaWeb.Book.JourneyPreview, :session, []} do
  live "/fablebook/book", Fablebook.BookLive, :unavailable
  live "/fablebook/book/:book_id", Fablebook.BookLive, :book
  live "/fablebook/book/:book_id/journey/:story_id", Fablebook.BookLive, :journey
  live "/fablebook/book/:book_id/screen/:component_id", Fablebook.BookLive, :screen
  live "/fablebook/book/*rest", Fablebook.BookLive, :unavailable
end
```
Add the `journeys/:journey_id` line before `*rest` and point the session module at the renamed provider.

---

### `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex` (middleware, delete)

**Analog:** itself, lines 1-52. Delete both modules (`VanillaWeb.Plugs.E2eJourneyPreview` and `VanillaWeb.Book.JourneyPreview`). The plug is the only writer of the session key:

```elixir
def call(conn, _opts) do
  if System.get_env("FABLEBOOK_E2E") == "1" do
    put_session(conn, "journey_previews", %{ "header" => %{ ... } })
  else
    conn
  end
end
```
Its `header` preview with the two deliberately long step titles is the vanilla long-title regression (Pitfall 1). Removing it is a behavior change, not a cleanup.

---

### `hosts/operator/design/product/journeys/dispatcher-recovery.md` (config, file-I/O)

**Analog:** itself, lines 1-18. The shipped entry has five titles but only two scenario references and no `provenance`:

```yaml
kind: journey
id: dispatcher-recovery
status: proposal
owner: "Fablebook"
reviewed: "2026-12-20"
job: "job-dispatcher"
steps:
  - title: "Report a problem at the stop"
  - title: "Tell dispatch the stop failed"
  - title: "Find the failed shipment"
    scenario: "dispatcher_recovery/failed_shipment"
  - title: "Reassign the selected shipments"
  - title: "Check the reassignment result"
    scenario: "dispatcher_recovery/bulk_reassignment"
---
A driver reports a failed stop so the dispatcher can reassign the shipment.
```
Add `provenance: ["persona-driver"]`, a story-qualified `scenario:` and a `description:` on every step, and an `action:` on steps 1-4. The frontmatter subset already parses a depth-2 block list of maps plus an inline list of scalars (`lib/fablebook/canon/frontmatter.ex:6-9,278-304`), so no grammar change is needed. Reference format is `"<story_id>/<scenario_id>"`.

---

### `test/fixtures/canon/product/journeys/dispatcher-recovery.md` (config, fixture)

**Analog:** the operator entry above; this file is byte-for-byte its old shape and will now fail the build (Pitfall 5). Either shrink it to a reference that resolves against one new fixture Story, or delete it and drop the assertion at `test/fablebook/canon/catalog_integration_test.exs:18`. `Canon.load/1` requires `scheme.json`, `provenance.json` and `color.contrast-pairs`, so a minimal fixture is not a two-file affair.

---

### `hosts/operator/test/journey_catalog_test.exs` (test, integration)

**Analog:** `hosts/operator/test/catalog_ui_test.exs` — the shipped structural LiveView test for the same surfaces.

**Module preamble and pinned routes** (lines 255-265):
```elixir
alias Fablebook.{Catalog, CatalogComponents}

@patch_guard_ms 30_000
@endpoint OperatorHost.Endpoint
@root "/admin/dev/fablebook"
@book_path "/admin/dev/fablebook/book/operator"
```
**Sidebar order assertion to mirror** (lines 267-298):
```elixir
test "the real operator Book leads with Journeys and keeps the first Scenario and Canvas" do
  body = get(build_conn(), @root) |> html_response(200)
  ...
  assert index(body, ~s(id="journeys-heading")) < index(body, ">Screens</h2>")
```
**Journey render/patch pattern to replace** (lines 600-646):
```elixir
{:ok, view, html} = build_conn() |> get(@root) |> live()
journey_path = "#{@book_path}/journey/dispatcher_recovery"
render_patch(view, journey_path)
journey_html = render(view)
assert journey_html =~ ~s(id="journey-step-1")
```
This is the test that must move (unchanged expectations) into the new file as the test-only PR, then be repointed at `/journeys/dispatcher-recovery` in the implementation PR. The `.journey-step-gap` assertions at lines 621-639 are the ones that retire.

**Component-render helper for the listing card** (lines 1030-1037):
```elixir
defp render_foundations(catalog, canon \\ nil) do
  render_component(&CatalogComponents.Foundations.foundations/1,
    catalog: catalog,
    canon: canon || catalog.canon,
    info: catalog.book,
    scenario_path: fn entry -> "/scenario/#{entry.id}" end
  )
end
```

---

### `hosts/operator/test/journey_action_test.exs` (test, transform)

**Analog:** `hosts/operator/test/canon_copy_test.exs` — the proven action-to-screen seam.

**Setup** (lines 9-12):
```elixir
setup_all do
  assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
  %{catalog: catalog}
end
```
**Render + tokenize** (lines 211-228):
```elixir
defp scenario_strings(scenario) do
  {:ok, iodata} = Render.render(scenario, %{}, :canvas)
  markup = IO.iodata_to_binary(iodata)
  {:ok, tokens} = Fablebook.HTML.Tokenizer.tokenize(markup)

  tokens
  |> Enum.flat_map(&token_strings/1)
  |> Enum.reject(&(String.trim(&1) == ""))
  |> Enum.map(&normalize/1)
end

defp token_strings({:open, _name, attrs, _self_closing?}) do
  for {name, value} <- attrs, name in @accessible_names, is_binary(value), do: value
end
```
`@accessible_names` is `~w(aria-label title placeholder alt value)` (line 7). For this check, prefer `LazyHTML` over hand-walking tokens (RESEARCH Pattern 3): `LazyHTML.from_fragment/1`, query `button, a, [role="button"]`, compare `LazyHTML.text/1` trimmed to the canon action. Include a **negative control** — a bogus label must not match — so the check cannot pass vacuously (the shipped suite uses the same discipline at `canon_copy_test.exs:90-96`).

---

### `hosts/operator/test/operator_browser_test.exs` (test, event-driven)

**Analog:** itself. Extend, do not restructure.

**Module preamble** (lines 11-22):
```elixir
@moduletag browser: :chromium

@book_path "/admin/dev/fablebook/book/operator"
@foundations "#{@book_path}?view=foundations"
@board "#{@book_path}/journey/dispatch_board?scenario=dispatch_board"

@css_hash Fablebook.Assets.current_hash(:css)
```
**Geometry read pattern** (lines 205-241): `js(conn, "() => {...}")` returning computed `height`/`width`/`fontSize`, then exact assertions (`"44px"`, `"156px"`, `"32px"`, `"13px"`).

**Fonts-ready pattern** (lines 181-203):
```elixir
assert js(conn, "() => document.fonts.ready.then(() => document.fonts.status)") == "loaded"
...
return doc.fonts.ready.then(() => ({
  status: doc.fonts.status,
  archivo: doc.fonts.check('13px Archivo'),
  mono: doc.fonts.check('13px "Red Hat Mono"')
}))
```
**Helper to generalize** (lines 247-281):
```elixir
defp wait_for_canvas(conn, selector) do
  wait_for_function(
    conn,
    """
    () => {
      const frame = document.querySelector("iframe#book-canvas")
      return !!(frame && frame.contentDocument && frame.contentDocument.querySelector("#{selector}"))
    }
    """,
    "the canvas iframe never loaded #{selector}"
  )
end

defp wait_for_function(conn, expression, description) do
  PhoenixTest.Playwright.unwrap(conn, fn %{frame_id: frame_id} ->
    case PlaywrightEx.Frame.wait_for_function(frame_id,
           expression: expression,
           is_function: true,
           timeout: 15_000
         ) do
      {:ok, _} -> :ok
      {:error, error} -> flunk("#{description}: #{inspect(error)}")
    end
  end)
end
```
`wait_for_canvas/2` is hard-wired to `iframe#book-canvas`; the Journey detail renders five `iframe.journey-step-frame` with no id. Add a frame-selector parameter, and `scrollIntoView()` each lazy frame inside the `wait_for_function` before reading `contentDocument` (Pitfall 2). No `Process.sleep`, no `setTimeout`, no screenshot diff (UI-SPEC).

**Error collection** (lines 19-22 and 243-245): `Agent.update(OperatorHost.E2e.Errors, fn _ -> [] end)` in `setup`, `assert Agent.get(..., & &1) == []` at the end. Collection starts before navigation; reuse as-is.

---

### `hosts/operator/test/canon_test.exs` (test, integration)

**Analog:** itself. The journey assertion to rewrite is lines 140-154:
```elixir
test "the journey has five steps and two scenario references", %{canon: canon} do
  journey = Enum.find(canon.entries, &(&1.kind == "journey" and &1.id == "dispatcher-recovery"))
  assert is_list(journey.data["steps"])
  assert length(journey.data["steps"]) == 5

  scenarios =
    journey.data["steps"]
    |> Enum.map(& &1["scenario"])
    |> Enum.reject(&is_nil/1)

  assert scenarios == [
           "dispatcher_recovery/failed_shipment",
           "dispatcher_recovery/bulk_reassignment"
         ]
end
```
Change to five references, plus `provenance == ["persona-driver"]`, `title`, `job`. The `setup_all` at lines 54-57 is the catalog-build pattern to reuse.

---

### `hosts/operator/test/operator_host_test.exs` (test, integration)

**Analog:** itself. Two pinned assertions change with the rename:
- line 98: `~r{<a[^>]*id="catalog-book-title"[^>]*>\s*Logistify operator console\s*</a>}`
- line 133: `assert body =~ "<h1>Logistify operator console</h1>"`

And the listing extraction (lines 163-177):
```elixir
[collection] =
  Regex.run(~r{<ul class="book-overview-journeys">(.*?)</ul>}s, body, capture: :all_but_first)

assert collection =~ ~s(href="#{@book_path}/journey/dispatcher_recovery")
```
If the listing markup changes class, update this regex in the same plan (Pitfall 8); if it keeps `book-overview-journeys`, only the href and card anatomy change.

---

### `assets/css/fablebook.css` + `priv/static/fablebook.css` (config, transform)

**Analog:** the shipped journey chrome in the same file. Additive `journey-*` selectors only; no new spacing token and no new type size.

**Sidebar cue** (lines 332-365):
```css
.journey-list {
  gap: 4px;
  margin: 4px 0 0 8px;
}

.journey-link {
  font-weight: 600;
}

.journey-link[aria-current="page"] {
  position: relative;
  border-color: #17181c;
  background: #f6f4ef;
  font-weight: 600;
}

.journey-link[aria-current="page"]::before {
  position: absolute;
  top: 8px;
  bottom: 8px;
  left: -8px;
  width: 4px;
  background: #17181c;
  clip-path: polygon(0 0, 100% 0, 100% 100%, 50% 78%, 0 100%);
  content: "";
}
```
**Step list and frame** (lines 554-614):
```css
.journey-steps { max-width: 960px; }

.journey-step-index { margin: 0 0 24px; padding-left: 24px; }
.journey-step-index a { display: inline-flex; min-height: 44px; align-items: center; overflow-wrap: anywhere; }

.journey-step-list { display: grid; gap: 24px; margin: 0; padding: 0; list-style: none; }
.journey-step-list > li { min-width: 0; padding-top: 16px; border-top: 1px solid #d9d6ce; scroll-margin-top: 16px; }
.journey-step-list h3 { width: fit-content; margin: 0 0 4px; font-size: 16px; font-weight: 600; }
.journey-step-list p { max-width: 65ch; margin: 0 0 8px; overflow-wrap: anywhere; }
.journey-step-frame { display: block; width: 100%; min-height: 680px; border: 1px solid #d9d6ce; background: #fff; }
```
**Status badge geometry** (lines 992-1011): `.foundations-status` — `4px 8px` padding, 1px border, 4px radius, 13px/600; `[data-status="confirmed"]` ink border, `[data-status="proposal"]` dashed. Copy for `.journey-status`.

After editing `assets/css/fablebook.css`, rebuild the shipped copy with `bin/build_chrome_assets` or `AssetDriftTest` fails. Do not add a `style=` attribute or a `<style>` block (`test/contract/style_attr_test.exs`).

---

### `bin/verify_operator_host` (config, batch)

**Analog:** itself, lines 5-8. It enumerates files rather than globbing, so a new test file is invisible to CI unless added (Pitfall 6):
```bash
env MIX_ENV=test mix test test/{bundle,operator_host,controls_security,generic_bundle,canon}_test.exs --warnings-as-errors
env MIX_ENV=test mix test test/{catalog_ui_test,catalog_reload_test,canon_conformance_test,canon_copy_test,controls_copy_test,scenario_fixture_test,dispatch_board_test,driver_app_test}.exs --warnings-as-errors
```
Add `journey_catalog_test` and `journey_action_test` to the second list. `test/contract/ci_scripts_test.exs:47-52` only counts dispatched commands, so the list change is safe.

---

### `hosts/operator/test/fixtures/manifest/index.json` (config, generated)

**Analog:** itself — regenerate, never hand-edit. It embeds `"title":"Logistify operator console"` and a `source: {file, line}` for every Story and Scenario. Run `MIX_ENV=test mix fablebook.manifest` (`hosts/operator/storybook/mix/tasks/fablebook.manifest.ex:8-24`) under a `Recorded-Output-Change:` trailer. Change the title on its existing line and delete the session module at the end of the file so line numbers above it do not shift.

---

### `test/fablebook/catalog_test.exs` (test, unit)

**Analog:** itself. The inline fixture-Book pattern (lines 241-284) is how to build the resolver cases without touching the shared canon fixture:
```elixir
defmodule Fablebook.CatalogTest.MetadataBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "metadata_fixture",
      title: "Metadata fixture",
      description: "Compiled Story metadata fixture.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.CatalogTest.MetadataBook.AuthoredStory]
    }
  end
end

defmodule Fablebook.CatalogTest.MetadataBook.AuthoredStory do
  @moduledoc false

  use Fablebook.Story,
    subject: &MetadataSubject.render/1,
    tier: :screen,
    ...
```
Add cases for: a missing Scenario (`:broken_citation` naming journey, step, reference), zero steps (`:canon_invalid`), missing `job` and missing/non-persona `provenance`. Assert on `%Error{type: ..., details: %{journey_id: ..., file: _, line: _, fix: _}}` — the same detail-key style the canon integration test uses at lines 57-62.

---

### `test/fablebook/canon/catalog_integration_test.exs` (test, integration)

**Analog:** itself. Line 18 asserts the fixture journey exists:
```elixir
assert entry?(canon.entries, "journey", "dispatcher-recovery")
```
Keep this assertion if the fixture journey gains resolvable steps; otherwise remove it with the fixture file (Pitfall 5). The test at line 10 (`Catalog.build(CanonFixtures.Book)`) is the one that will start failing once unresolved steps are an error, because the fixture Book declares `story_modules: []`.

---

### `hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs` (test, event-driven)

**Analog:** itself. Lines 16 and 110-125 are the long-title regression that `journey_previews` removal deletes:
```elixir
@journey "/dev/fablebook/book/vanilla/journey/header?scenario=title_only"
...
conn = conn |> visit(@journey) |> assert_has("#journey-step-1 h3")

step = js(conn, """
() => {
  const el = document.querySelector("#journey-step-1 h3")
  const style = getComputedStyle(el)
  return { text: el.textContent, scrollWidth: el.scrollWidth, clientWidth: el.clientWidth,
           whiteSpace: style.whiteSpace, innerWidth: window.innerWidth,
           documentScrollWidth: document.documentElement.scrollWidth }
}
""")
assert step["text"] =~ "deliberately long enough to wrap"
```
Two options, decided deliberately (Open Question 1): give `VanillaWeb.LongNamesBook` a minimal canon whose single journey carries the two long titles and repoint this test at `/journeys/{journey_id}`, or move the regression to a LiveView-level operator test and record the change. `host_consumption_browser_test.exs:16,51-53,185-192` asserts `#journey-steps[data-selected-step='journey-step-1']` and the hook focus, which is the same removal.

---

### `hosts/operator/storybook/driver_app.ex` (config, stale comment)

**Analog:** itself, lines 40-41:
```
15. The Book title stays `Logistify operator console` while the Book now contains a Driver app
    Section; renaming it would ripple through the sidebar, Foundations copy and pinned tests.
```
This becomes false with the rename. Update it in the rename plan; it is documentation, not a guard (Pitfall 9).

---

## Shared Patterns

### Fail-closed canon errors
**Source:** `lib/fablebook/catalog.ex:1019-1028, 1142-1154`; `lib/fablebook/canon/entry.ex:176-185`
**Apply to:** `resolve_journeys/2`, every journey-shape check, and the new resolver tests

Every failure returns `{:error, %Fablebook.Error{}}` with `file`, `line`, `key`, `value`, `fix`. Reuse `:canon_invalid` and `:broken_citation` — both already in `lib/fablebook/error.ex:9-29`. Never `String.to_atom/1` on canon input (ADR 0004).

### Canonical query gating
**Source:** `lib/fablebook/book_live.ex:1590-1616`
**Apply to:** the new `:journey_detail` action

Every catalog route checks its canonical shape before assigning; a non-canonical URI goes to `unavailable_socket/1`. The detail route passes `nil` as the expected query.

### LiveView route action dispatch
**Source:** `lib/fablebook/book_live.ex:1197-1208`
**Apply to:** the new action clause

One `case socket.assigns.live_action`; each clause is a private `assign_*` returning the socket. Unknown actions fall to `unavailable_socket/1`.

### Chrome CSS conventions
**Source:** `assets/css/fablebook.css:332-365, 554-614, 992-1011`
**Apply to:** every new `journey-*` selector

Hairline `#d9d6ce`, ink `#17181c`, muted `#37393f`, tint `#f6f4ef`; 44px minimum target; `overflow-wrap: anywhere` on wrapping text; `2px solid #17181c` focus ring with `4px` offset; no Signal hex. After editing, rebuild `priv/static/fablebook.css` with `bin/build_chrome_assets`.

### Structural render assertions
**Source:** `hosts/operator/test/canon_copy_test.exs:211-228`; `hosts/operator/test/catalog_ui_test.exs:600-646`
**Apply to:** the two new test files

Render through `Fablebook.Render.render(scenario, %{}, :canvas)`, then assert on the markup. Prefer `LazyHTML` for DOM queries and always include a negative control. No screenshot diff.

### Browser waits
**Source:** `hosts/operator/test/operator_browser_test.exs:247-281`
**Apply to:** the Journey detail browser proofs

`PhoenixTest.Playwright.unwrap/2` + `PlaywrightEx.Frame.wait_for_function/2` with a 15s timeout; `PlaywrightEx.Frame.evaluate/2` for reads. Never `Process.sleep` or `setTimeout`.

### Generated artifacts
**Source:** `hosts/operator/test/fixtures/manifest/index.json`; `priv/static/fablebook.css`
**Apply to:** the rename and the CSS additions

Regenerate through the task (`MIX_ENV=test mix fablebook.manifest`) and `bin/build_chrome_assets`; never hand-edit. Both are recorded-output changes.

---

## No Analog Found

| File | Role | Data Flow | Reason |
|------|------|-----------|--------|
| `31-UAT.md` (phase review record) | config (planning artifact) | — | No prior phase record in this checkout matches the requested shape; follow `.planning/VERIFICATION.md:17-31` (`judgment`/`authority` classes, `why_human` naming the automated check already attempted, `not-run` never `pass`) and `.planning/references/OWNER-UX-FEEDBACK.md:45-58` for the five-question pass. |

## Metadata

**Analog search scope:** `lib/fablebook/`, `hosts/operator/{lib,storybook,test,design}`, `hosts/vanilla/{lib,test}`, `test/{fablebook,support,fixtures,contract}`, `assets/css`, `bin/`, `.planning/`
**Files scanned:** 22 read in full or in targeted ranges; every named analog verified tracked with `git ls-files`
**Pattern extraction date:** 2026-12-22

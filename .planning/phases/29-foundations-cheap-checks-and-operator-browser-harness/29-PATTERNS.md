# Phase 29: Foundations, cheap checks and operator browser harness - Pattern Map

**Mapped:** 2026-12-21
**Files analyzed:** 21 new/modified units
**Analogs found:** 20 / 21 (one file has no direct analog: the new Foundations component)

All analog paths below were verified git-tracked with `git ls-files` before being named. No install/runtime mirror path is used.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `lib/fablebook/catalog_components/foundations.ex` (new) | component | request-response (server-rendered HEEx) | `lib/fablebook/catalog_components.ex` (`overview/1`) | role-match |
| `lib/fablebook/book_live.ex` (modified) | controller (LiveView) | request-response | itself: `assign_book_selection/5`, `assign_book_view/4`, `render/1` | exact |
| `assets/css/fablebook.css` (modified) | config/style | static | itself: `.journey-link` / `.book-link` groups | exact |
| `priv/static/fablebook.css` (modified) | config/style (generated copy) | static | `assets/css/fablebook.css` via `bin/build_chrome_assets` | exact |
| `hosts/operator/design/product/rules/known-source-differences.md` (new) | config/data (canon entry) | transform (frontmatter parse) | `hosts/operator/design/product/rules/orange-not-status.md` | exact |
| `hosts/operator/design/brand/glossary/*.md` (12 modified) | config/data | transform | `hosts/operator/design/brand/glossary/route.md` | exact |
| `hosts/operator/design/product/jobs/job-{dispatcher,driver}.md` (modified) | config/data | transform | `hosts/operator/design/product/jobs/job-dispatcher.md` | exact |
| `hosts/operator/design/provenance.json` (modified) | config/data | transform | itself | exact |
| `hosts/operator/test/canon_conformance_test.exs` (new) | test | file-I/O + transform (CSS parse, render) | `hosts/operator/test/dispatch_board_test.exs` | exact |
| `hosts/operator/test/canon_copy_test.exs` (new) | test | transform (rendered text/attrs) | `hosts/operator/test/dispatch_board_test.exs` + `catalog_ui_test.exs` | role-match |
| `hosts/operator/test/catalog_ui_test.exs` (modified) | test | request-response | itself (`render_live_state/4`) | exact |
| `hosts/operator/test/operator_browser_test.exs` (new) | test | event-driven (browser) | `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs` | role-match |
| `hosts/operator/test/support/e2e_js_logger.ex` (new) | support | event-driven | `hosts/vanilla/test/support/e2e_js_logger.ex` | exact |
| `hosts/operator/test/test_helper.exs` (modified) | config | event-driven | `hosts/vanilla/test/test_helper.exs` | exact |
| `hosts/operator/config/test.exs` (modified) | config | static | `hosts/vanilla/config/test.exs` | exact |
| `hosts/operator/mix.exs` (modified) | config | static | `hosts/vanilla/mix.exs` deps | exact |
| `hosts/operator/mix.lock` + `mix.floor.lock` (regenerated) | config | static | existing locks | exact |
| `test/fablebook/storybook_value_lint_test.exs` (new) | test | file-I/O (source scan) | `test/contract/style_attr_test.exs` | exact |
| `bin/verify_e2e` (modified) | script | batch | itself | exact |
| `bin/verify_canon` (modified) | script | batch | itself | exact |
| `bin/verify_operator_host` (modified) | script | batch | itself | exact |

## Pattern Assignments

### `lib/fablebook/catalog_components/foundations.ex` (component, request-response)

**Analog:** `lib/fablebook/catalog_components.ex` (the only catalog-rendered section component). It is a `@moduledoc false`, `use Phoenix.Component` module with `attr` declarations and a `~H` function component that receives a `component_path` function.

**Module and attr pattern** (lines 1-17, 106-108):
```elixir
defmodule Fablebook.CatalogComponents do
  @moduledoc false

  use Phoenix.Component

  attr :catalog, :map, required: true
  attr :component_path, :any, required: true
```

**Pure presentational section pattern** (lines 109-135):
```elixir
def overview(assigns) do
  assigns = assign(assigns, :tier_groups, tier_groups(assigns.catalog.components))

  ~H"""
  <div class="book-component-overview">
    <section
      :for={{tier, label, sections} <- @tier_groups}
      class="book-overview-collection"
      aria-labelledby={"book-overview-tier-#{tier}"}
    >
      <h2 id={"book-overview-tier-#{tier}"}>{label}</h2>
      ...
    </section>
  </div>
  """
end
```

**No-inline-style constraint:** `test/contract/style_attr_test.exs:4-10` rejects `\bstyle\s*=`, `\bstyle:`, `["']style["']`, `:style\b`, `<style\b` in `lib/**/*.{ex,heex}`. Use SVG presentation attributes only (`fill`, `stroke`, `font-family`, `font-size`, `font-weight`, `letter-spacing`). Never `font-style=` (it matches `\bstyle\s*=`).

**Canon value shapes to render** (from `lib/fablebook/canon/tokens.ex`, verified in research): color value is `%{hex: "F0501E", css: ..., color_space: ..., components: ...}`; dimension is `%{"value" => 4, "unit" => "px"}`; typography is `%{"fontFamily" => ..., "fontSize" => %{"value", "unit"}, "fontWeight" => ..., "lineHeight" => ..., "letterSpacing" => %{...}}`.

**Test hook:** the operator host renders a component directly with `render_component/2` (`catalog_ui_test.exs:712-725`). The new tests can call `render_component(&Foundations.foundations/1, catalog: ..., canon: ..., info: ..., scenario_path: ...)`.

---

### `lib/fablebook/book_live.ex` (controller, request-response)

**Analog:** itself. The phase adds one `when` clause, one path helper, one fallback branch and one render branch.

**Existing two-view clause to extend** (lines 1205-1210):
```elixir
defp assign_book_selection(%{"view" => view}, uri, socket, catalog, info)
     when view in ["overview", "journeys"] do
  if canonical_book_view_uri?(uri, info, view),
    do: assign_book_view(socket, catalog, info, view),
    else: unavailable_socket(socket)
end
```

**View assign + page title** (lines 1232-1248):
```elixir
defp assign_book_view(socket, catalog, info, view) do
  assign(socket,
    catalog: catalog,
    book_info: info,
    stories: catalog.stories,
    ...
    book_view: view,
    ...
    page_title: if(view == "journeys", do: "#{info.title} — Journeys", else: info.title)
  )
end
```
Add `view == "foundations"` to the `page_title` conditional.

**Path helpers** (lines 1467-1471):
```elixir
defp book_path(info), do: "#{info.path}/book/#{info.id}"

defp book_overview_path(info), do: "#{book_path(info)}?view=overview"

defp journeys_path(info), do: "#{book_path(info)}?view=journeys"
```
Add `foundations_path(info)` beside them.

**Canonical guard** (lines 1527-1530):
```elixir
defp canonical_book_view_uri?(uri, info, view) do
  parsed = URI.parse(uri)
  parsed.path === book_path(info) and canonical_query?(parsed.query, "view=#{view}")
end
```
No change needed; `?view=foundations` already matches the generic helper.

**Sidebar placement** (lines 516-527): the nav is `id="catalog-navigation"`, with the Book title link above and the Journeys section below. The Foundations link goes between them, rendered only `:if={@catalog && @catalog.canon}`.

**Render branch risk (Pitfall 3):** the `.book-view` section at lines 579-627 unconditionally renders `.book-overview-collections`, whose `aria-labelledby` points at the `h1`/`h2` id. Guard the collections with `:if={@book_view in ["overview", "journeys"]}` and render Foundations in its own branch, otherwise the page emits a dangling `aria-labelledby` and a Journeys list.

**Canon-less fallback (Pitfall 9):** `resolve_params/3` returns `{:noreply, socket}` (lines 70-81). Set a pending-patch assign in the canon-less branch, then return `{:noreply, push_patch(socket, to: book_overview_path(info), replace: true)}` from `resolve_params/3`; do not call `push_patch` inside `assign_book_view/4` and discard its socket.

---

### `assets/css/fablebook.css` (config/style, static)

**Analog:** itself. Reuse the existing grouped selectors rather than duplicating them.

**Shared 44px nav-row geometry** (lines 93-101, 329-332):
```css
.book-link,
.journey-link,
.scenario-link,
.component-entry > a.component-name {
  display: flex;
  min-height: 44px;
  align-items: center;
  padding: 8px;
  border: 1px solid transparent;
  border-radius: 4px;
  text-decoration: none;
  overflow-wrap: anywhere;
  transition: background-color 120ms ease-out;
}
.journey-link {
  font-weight: 600;
}
```

**Hover and current grouping** (lines 317-321, 333-350):
```css
.book-link:hover,
.journey-link:hover,
.scenario-link:hover,
.component-entry > a.component-name:hover {
  background: #f6f4ef;
}
.book-link[aria-current="page"],
.journey-link[aria-current="page"],
... {
  position: relative;
  border-color: #17181c;
  background: #f6f4ef;
  font-weight: 600;
}
.book-link[aria-current="page"]::before,
... {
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
Add `.book-view-link` to these grouped selectors.

**Section/card/prose patterns** (lines 379-400, 513-524, 606): `.book-description` (16px / 1.5, `max-width: 65ch`), `.book-overview-collection > h2` (20px / 600 / 1.25), `.journey-scenario-card` (16px padding, 1px hairline, 4px radius).

**Hard gates on new CSS:**
- `hosts/operator/test/operator_host_test.exs:294-305` allows only `font-size` ∈ `["13px","14px","16px","20px","24px"]` and `font-weight` ∈ `["400","600"]` in the catalog CSS. Canon specimen sizes (56/28/12/700) must live in SVG attributes, not CSS.
- `operator_host_test.exs:325-342` rejects `2|6|10px` and non-4-multiples in `gap|margin|padding`. Use `padding: 4px 8px` for the status badge, not the UI-SPEC's `2px 8px` (Pitfall 2).
- `test/contract/asset_drift_test.exs` requires `priv/static/fablebook.css` to be byte-identical to `assets/css/fablebook.css`; regenerate with `bin/build_chrome_assets`.

---

### `hosts/operator/design/product/rules/known-source-differences.md` (config/data, transform)

**Analog:** `hosts/operator/design/product/rules/orange-not-status.md` (same `kind: rule`, same layer, same quoting style):
```markdown
---
kind: rule
id: orange-not-status
status: proposal
owner: "Fablebook"
reviewed: "2026-12-20"
waiver:
  reason: "The product canon narrows the brand rule to the operator console board."
---
On the operator console board, orange is artwork, never a status. ...
```

Use `kind: rule`, `id: known-source-differences`, `status: proposal`, then a `differences:` list of maps. The frontmatter parser accepts a list of multi-key maps at depth 2 (`lib/fablebook/canon/frontmatter.ex:251-303`, per research) but rejects unquoted plain scalars containing `": "` (line 384). Quote every `source`, `contract` and `why` value.

**Provenance coupling:** add `"design/product/rules/known-source-differences.md"` to `hosts/operator/design/provenance.json` `entries` (29 → 30) or `bin/verify_canon`'s `provenance_entry_check` fails (`bin/verify_canon:272-288`).

---

### `hosts/operator/design/brand/glossary/*.md` and `hosts/operator/design/product/jobs/*.md` (config/data, transform)

**Analog:** `hosts/operator/design/brand/glossary/route.md` and `hosts/operator/design/product/jobs/job-dispatcher.md`.

**Current term shape** (`route.md`):
```markdown
---
kind: term
id: route
status: assumed
owner: "Fablebook"
reviewed: "2026-12-20"
---
The ordered stops one driver drives in a day.

Avoid: trip, run, journey.
```
Move the trailing `Avoid:` line into `avoid: [trip, run, journey]` in the frontmatter and drop the body line. `Entry.from_frontmatter/2` stores unknown frontmatter keys verbatim in `data` (`lib/fablebook/canon/entry.ex:31-53`), so no parser change is needed.

**Current job shape** (`job-dispatcher.md`): add `title: "Run the dispatch day"` (and `title: "Work the stops"` for `job-driver`) to the frontmatter. The section entry already shows the scalar pattern (`sections/operator-console.md` has `title: "Operator console"`).

**Body edit:** remove the backticks around `LGX-0417-DE` in `design/brand/glossary/shipment.md` so the definition stays plain prose.

---

### `hosts/operator/test/canon_conformance_test.exs` (test, file-I/O + transform)

**Analog:** `hosts/operator/test/dispatch_board_test.exs`. It already parses the `--lx-*` blocks and asserts literal containment.

**Declaration-block extraction** (lines 827-834):
```elixir
defp declaration_blocks(css) do
  [light] = Regex.run(~r/\.lx-board \{([^{}]*)\}/s, css, capture: :all_but_first)

  [dark] =
    Regex.run(~r/\.lx-board\[data-scheme="dark"\] \{([^{}]*)\}/s, css, capture: :all_but_first)

  {light, dark}
end
```

**Declaration read + `var()` resolution** (lines 836-850):
```elixir
defp block_declaration(block, name) do
  [_, value] =
    Regex.run(~r/(?:^|[;\n])\s*#{Regex.escape(name)}\s*:\s*([^;]+);/, block)

  String.trim(value)
end

defp block_color(block, name) do
  value = block_declaration(block, name)

  case Regex.run(~r/\Avar\((--lx-[a-z0-9-]+)\)\z/, value) do
    [_, reference] -> block_color(block, reference)
    nil -> css_hex_color(value)
  end
end
```

**CSS rule/property reader** (lines 852-868): `css_declarations(css, selector, property)` and `css_declaration/3`.

**Rendered-board loop to copy** (lines ~729-740):
```elixir
for story <- catalog.stories,
    story.section == "Operator console",
    scenario <- story.scenarios,
    do: scenario

for scenario <- scenarios do
  assert {:ok, iodata} = Render.render(scenario, %{}, :canvas)
  markup = iodata |> IO.iodata_to_binary()
  ...
end
```

**Existing "all literals live in the blocks" assertion to extend** (lines 347-356):
```elixir
test "the board keeps every color literal in the role declaration blocks" do
  css = board_css()
  {light, dark} = declaration_blocks(css)
  rules = css |> String.replace(light, "") |> String.replace(dark, "")

  refute rules =~ ~r/#[0-9a-fA-F]{3,6}\b/
  refute css =~ "--fb-"
  refute css =~ ~r/#f0501e/i
  refute css =~ ~r/#ff6a3d/i
end
```

**Canon value oracle:** build `Catalog.build(OperatorHost.Book)` in `setup_all` and pass `%{canon: catalog.canon}` (same pattern as `hosts/operator/test/canon_test.exs:56-59`).

**Single documented exception list:** scoped to the properties the rendered-board check collects (color, background, font-size, font-weight, line-height, gap/margin/padding), the exceptions are the 22px wordmark font size, the 14/18/20/22px line heights, the 6px/10px control padding and the -1px visually-hidden margin; the test lists them explicitly, not as a weakened regex. Unitless `0`/`auto` and CSS keywords (`inherit`, `currentColor`, `transparent`, `none`) are skipped. Height, width, border, radius, font-stretch, container-threshold and grid-track values are outside the check.

---

### `hosts/operator/test/canon_copy_test.exs` (test, transform)

**Analog:** `hosts/operator/test/dispatch_board_test.exs` for the render loop, plus `hosts/operator/test/catalog_ui_test.exs` for catalog access.

**Render each operator Scenario** (dispatch_board_test.exs ~730):
```elixir
assert {:ok, iodata} = Render.render(scenario, %{}, :canvas)
markup = iodata |> IO.iodata_to_binary()
```

**Scope rule:** only `story.section == "Operator console"` scenarios. Never inspect Foundations, the chrome or canon prose (UI-SPEC Interaction §9), because Foundations intentionally displays retired wording.

**Text/attribute extraction:** `lazy_html` is already `only: :test` in `hosts/operator/mix.exs:58`. `Fablebook.HTML.Tokenizer.tokenize/2` is the no-browser alternative (`lib/fablebook/html/tokenizer.ex:22-26`; tokens are `{:open, tag, attrs, void?}`, `{:text, raw}`, etc.). Inspect text nodes and `aria-label`, `title`, `placeholder`, `alt`, `value`.

**Retired set derivation:** term `data["avoid"]` plus the voice body's `Not this:` lines. `voice.md` holds 8 `Say:` / `Not this:` pairs. Add the documented `load` exception (Pitfall 1) rather than dropping the term.

---

### `hosts/operator/test/catalog_ui_test.exs` (test, request-response)

**Analog:** itself. Add Foundations structural tests beside the existing book-view tests.

**Canonical state render helper** (lines 749-759) — reuse for direct-URL and fallback assertions:
```elixir
defp render_live_state(book, action, params, uri) do
  {:ok, socket} = Fablebook.BookLive.mount(%{}, %{"book" => book}, %Phoenix.LiveView.Socket{})
  socket = Phoenix.Component.assign(socket, :live_action, action)
  {:noreply, socket} = Fablebook.BookLive.handle_params(params, uri, socket)

  socket
  |> Map.fetch!(:assigns)
  |> Fablebook.BookLive.render()
  |> Phoenix.HTML.Safe.to_iodata()
  |> IO.iodata_to_binary()
end
```

**Assertion style** (lines 267-298, 384-399): plain `assert body =~ ...`, `index/2` for order, `refute`, and `has_element?/3` for LiveView views. Reuse `index/2` (lines 786-791) for section-order assertions.

**Canon-less fixture pattern:** define a fixture Book module in the test file (lines 56-93 show the pattern: a module with `__fablebook_book__/0` and no `canon:` key) and pass it through `render_live_state/4`.

---

### `hosts/operator/test/operator_browser_test.exs` (test, event-driven)

**Analog:** `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs`.

**Test module setup** (lines 1-15):
```elixir
defmodule VanillaWeb.HostConsumptionBrowserTest do
  use PhoenixTest.Playwright.Case, async: false

  import PhoenixTest

  @moduletag browser: :chromium
```

**JS evaluation helper** (lines 218-227):
```elixir
defp js(conn, expression, opts \\ []) do
  {:ok, value} =
    PlaywrightEx.Frame.evaluate(
      conn.frame_id,
      Keyword.merge([expression: expression, is_function: true, timeout: 10_000], opts)
    )

  value
end
```

**Wait primitive** (lines 200-214):
```elixir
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

**Init script before navigation** (lines 209-217 of the same file): `PlaywrightEx.BrowserContext.add_init_script/2` through `unwrap/2`. Collection must start before `visit`.

**Zero-error assertion** (lines 53-54, 79-80): `assert Agent.get(VanillaWeb.E2e.Errors, & &1) == []` at the end of each test. Reset in `setup` (lines 38-41).

**Iframe access:** the vanilla suite reads the parent frame. The operator leg needs the board inside the canvas iframe; `PlaywrightEx.Frame.child_frames/1` is not defined in `playwright_ex 0.16.0`, so evaluate in the parent frame against the same-origin iframe element (`document.querySelector('iframe#book-canvas').contentDocument` / `contentWindow`). Assert `.lx-topbar` 44px, `.lx-rail` 156px, `.lx-row` 32px / 13px, and `scrollWidth <= clientWidth` at 1280×720 and 320×800.

**No timing crutches:** no `Process.sleep`, fixed `setTimeout`, `async: true` or screenshot diff (UI-SPEC Operator Browser Harness Rules).

---

### `hosts/operator/test/support/e2e_js_logger.ex` (support, event-driven)

**Analog:** `hosts/vanilla/test/support/e2e_js_logger.ex` — copy verbatim, renaming the Agent:
```elixir
defmodule VanillaWeb.E2e.JsLogger do
  @moduledoc false

  @behaviour PlaywrightEx.JsLogger

  @impl true
  def log(:error, text, msg) do
    Agent.update(VanillaWeb.E2e.Errors, &[{text, msg} | &1])
    PhoenixTest.Playwright.JsLogger.log(:error, text, msg)
  end

  def log(level, text, msg), do: PhoenixTest.Playwright.JsLogger.log(level, text, msg)
end
```
Rename to `OperatorHost.E2e.JsLogger` and `OperatorHost.E2e.Errors`.

---

### `hosts/operator/test/test_helper.exs` (config, event-driven)

**Analog:** `hosts/vanilla/test/test_helper.exs` (entire file):
```elixir
ExUnit.start(exclude: [:browser])

if System.get_env("FABLEBOOK_E2E") == "1" do
  {:ok, _} = Agent.start_link(fn -> [] end, name: VanillaWeb.E2e.Errors)
  {:ok, _} = PhoenixTest.Playwright.Supervisor.start_link()
  Application.put_env(:phoenix_test, :base_url, VanillaWeb.Endpoint.url())
end
```
For the operator host, the base URL is the separately started dev server (`FABLEBOOK_OPERATOR_E2E_URL`), not `OperatorHost.Endpoint.url()` (the test endpoint has no server).

---

### `hosts/operator/config/test.exs` (config, static)

**Analog:** `hosts/vanilla/config/test.exs:1-25`:
```elixir
e2e? = System.get_env("FABLEBOOK_E2E") == "1"

config :vanilla, VanillaWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "...",
  server: e2e?

if e2e? do
  config :phoenix_test,
    otp_app: :vanilla,
    playwright: [
      assets_dir: "./assets",
      timeout: 10_000,
      browser_launch_timeout: 60_000,
      browser_pools: [[id: :default_pool, size: 1]],
      js_logger: VanillaWeb.E2e.JsLogger
    ]
end
```
Operator delta: keep `server: false` (ADR 0027), set `assets_dir: "../vanilla/assets"` (resolved and `Path.expand`ed from `hosts/operator`), and use `js_logger: OperatorHost.E2e.JsLogger`.

---

### `hosts/operator/mix.exs` (config, static)

**Analog:** `hosts/vanilla/mix.exs:55-56`:
```elixir
{:lazy_html, ">= 0.1.0", only: :test},
{:phoenix_test_playwright, "== 0.19.0", only: :test, runtime: false},
```
Add the same `phoenix_test_playwright` line to the operator `shared` list (`hosts/operator/mix.exs:49-61`). Also add `"test/support"` to `elixirc_paths(:test)` (currently `["lib", "storybook"]`, line 40) so the JsLogger compiles.

---

### `hosts/operator/mix.lock` + `hosts/operator/mix.floor.lock` (config, static)

No code excerpt. Regenerate both locks after the dependency change; `bin/verify_ci_hosts:36-49` runs `mix deps.get --check-locked` against both. `hosts/vanilla/mix.lock:26` already pins `phoenix_test_playwright 0.19.0` and `playwright_ex 0.16.0`; the operator lock should resolve the same versions.

---

### `test/fablebook/storybook_value_lint_test.exs` (test, file-I/O)

**Analog:** `test/contract/style_attr_test.exs` — the canonical source-scan test shape.

**Pattern table + scan loop** (lines 1-49):
```elixir
defmodule Fablebook.Contract.StyleAttrTest do
  use ExUnit.Case, async: true

  @lib_patterns [
    {~S|\bstyle\s*=|, ~S|<div style="color: red">|},
    ...
  ]

  test "lib/ and Fablebook-authored JS carry no inline style" do
    hits = scan(Path.wildcard("lib/**/*.{ex,heex}"), @lib_patterns)

    assert hits == [], "inline style found: #{Enum.join(hits, ", ")}"
  end

  test "every pattern matches its own sample" do
    for {pattern, sample} <- @lib_patterns ++ @js_patterns do
      assert Regex.match?(Regex.compile!(pattern), sample), "#{pattern} misses #{sample}"
    end
  end

  defp scan(paths, patterns) do
    regexes = Enum.map(patterns, fn {pattern, _} -> Regex.compile!(pattern) end)

    for path <- paths -- @vendored,
        {line, n} <- path |> File.read!() |> String.split("\n") |> Enum.with_index(1),
        Enum.any?(regexes, &Regex.match?(&1, line)),
        do: "#{path}:#{n}"
  end
end
```

**Adaptation for Phase 29:** scan `hosts/operator/storybook/*.ex` with `~r/#[0-9a-fA-F]{3,6}\b/`, `~r/\brgba?\(/`, `~r/\bhsla?\(/`, `~r/\b\d+(?:\.\d+)?px\b/`, `~r/\b\d+(?:\.\d+)?rem\b/`. This session's scan found zero hits, so it starts green. Include the self-test that each pattern matches its sample. Place it under `test/fablebook/` (not `test/contract/`) to avoid ADR 0021 coupling with `lib/` changes; adding a new contract file is allowed, editing an existing one is not.

---

### `bin/verify_e2e` (script, batch)

**Analog:** itself. Keep the existing vanilla leg; append the operator leg after it.

**Existing shape** (lines 14-39): `run_mix deps.get --check-locked`, `compile --warnings-as-errors`, `assets.setup`, `assets.build`, `test --only browser --warnings-as-errors`, all through `env -u MIX_EXS -u MIX_LOCKFILE -u MIX_DEPS_PATH -u MIX_BUILD_PATH -u FABLEBOOK_FLOOR`.

**Operator leg:** start a separate dev server (`MIX_ENV=dev FABLEBOOK_OPERATOR_SERVER=1 FABLEBOOK_OPERATOR_PORT=4019 mix phx.server`), poll with `curl`, trap the exact PID, run `MIX_ENV=test FABLEBOOK_E2E=1 FABLEBOOK_OPERATOR_E2E_URL=http://127.0.0.1:4019 mix test --only browser --warnings-as-errors` in `hosts/operator`, then kill the PID. Do not add a CI job or YAML step; `ci.yml` is at 240 lines against a 250-line cap (`test/contract/ci_shape_test.exs:513`).

---

### `bin/verify_canon` (script, batch)

**Analog:** itself. Add checks to the existing `check_canon/0` list (`bin/verify_canon:79-97`):
```elixir
checks =
  [
    entries_check(canon.entries),
    fields_check(canon.entries),
    token_hash_check(),
    scheme_check(canon.scheme),
    contrast_check(canon.contrast),
    notice_check(canon.provenance),
    section_reference_check(canon.entries),
    provenance_entry_check(canon.entries, canon.provenance)
  ] ++ provenance_checks(canon.provenance)
```

**Gaps to close:** validate every token file by enumerating `design/{brand,product}/tokens/*.tokens.json` (today only `logistify.tokens.json` is hash-pinned); assert every entry has a non-empty body; assert every term has an `avoid` list and every job has a `title`. Keep the modes (`--check-canon`, `--check-source`, `--self-test`) and roots unchanged: `test/contract/canon_verify_wiring_test.exs:22-31` pins them and must not be edited in the same PR (ADR 0021).

---

### `bin/verify_operator_host` (script, batch)

**Analog:** itself. It runs explicit file lists (`bin/verify_operator_host:7-8`). Add the new conformance and copy test files to the appropriate `mix test` invocation. Keep the browser test out of this list (it is excluded by `ExUnit.start(exclude: [:browser])` anyway).

## Shared Patterns

### Authentication / authorization
Not applicable. The catalog and the operator host are read-only local surfaces; there is no auth in this phase.

### Error handling
No new error path. A canon that fails to load fails the catalog build before Foundations renders (Phase 27). Foundations has no partial error page; the catalog's existing `unavailable_state` covers route errors (`lib/fablebook/book_live.ex:577`).

### Input validation / escaping
All canon prose is rendered as escaped paragraphs split on blank lines. Never call `Phoenix.HTML.raw` on canon text and do not introduce a Markdown renderer (UI-SPEC Canon Content Rendering §3; Security Domain: stored XSS via canon prose).

### No inline styles
`test/contract/style_attr_test.exs` is the cross-cutting guard for `lib/**/*.{ex,heex}`. Use SVG presentation attributes only. Do not use `font-style`.

### Canon data access
Read only `catalog.canon` (`Fablebook.Canon.t/0`, `lib/fablebook/canon.ex:16-26`). The component never re-reads the design directory or `.cache/`.

### Contract-test separation (ADR 0021)
`test/contract/**` files must not be edited in the same PR as `lib/**` or `.github/**`. New contract files are allowed. Any `bin/verify_canon` wiring assertion lands in a separate test-only PR. The new source-lint test goes under `test/fablebook/`, not `test/contract/`.

### Recorded outputs and honesty
Recorded outputs change with a `Recorded-Output-Change:` trailer. Anything unrun is `not-run`, never `pass`. No visual baseline and no auto-accept in Phase 29.

### Dependency budget
The operator host is an adopter-side host, not the library. Adding `phoenix_test_playwright` test-only does not change the root dependency budget; the root `test/contract/dependency_budget_test.exs` inspects the prod closure and `lib/`.

## No Analog Found

| File | Role | Data Flow | Reason |
|------|------|-----------|--------|
| `lib/fablebook/catalog_components/foundations.ex` | component | request-response | No existing catalog view renders canon content; `overview/1` is the closest structural template (role-match, not exact). Use the UI-SPEC component anatomy plus the SVG/no-inline-style constraints. |

Everything else has a direct codebase analog or is a modification of an existing file.

## Metadata

**Analog search scope:** `lib/fablebook/`, `assets/css/`, `hosts/operator/{design,storybook,test,config}`, `hosts/vanilla/{test,config}`, `test/{contract,fablebook}`, `bin/`.
**Files scanned:** ~35 (20 analog files read or excerpted).
**Pattern extraction date:** 2026-12-21
**Tracked-source verification:** every named analog path passed `git ls-files` (non-empty). No `.gsd` capability mirror or `hosts/*/deps` / `node_modules` path is named.

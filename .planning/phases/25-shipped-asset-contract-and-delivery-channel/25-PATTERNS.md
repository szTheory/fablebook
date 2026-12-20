# Phase 25: Shipped asset contract and delivery channel - Pattern Map

**Mapped:** 2026-12-19
**Files analyzed:** 20 (new + modified)
**Analogs found:** 18 / 20 (2 generated committed copies have no source analog)

**Tracked-source gate:** every analog path below is git-tracked project source, verified with `git ls-files -- <path>`. The two `hosts/vanilla/deps/phoenix_live_dashboard/...` paths are **installed dependency source**, not tracked project source and not a capability mirror. They are cited as read-only pattern references only: never edit them, never copy the path into a plan action as a file to change. The new `lib/fablebook/assets.ex` is original code that follows the pattern.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `lib/fablebook/assets.ex` | service (Plug) | request-response | `Phoenix.LiveDashboard.Assets` (installed dep, reference only) + module conventions from `lib/fablebook/canvas_token.ex` | role-match |
| `lib/fablebook/router.ex` | route / macro | compile-time transform | itself (`lib/fablebook/router.ex`) | exact |
| `lib/fablebook/book_live.ex` | component (LiveView) | request-response | itself (`lib/fablebook/book_live.ex`) | exact |
| `assets/css/fablebook.css` | asset (stylesheet) | static transform | `hosts/operator/priv/static/assets/app.css` (chrome subset) | role-match |
| `assets/js/fablebook.js` | hook | event-driven | `hosts/vanilla/assets/js/app.js` + `hosts/operator/priv/static/assets/app.js` | exact (behavior source) |
| `priv/static/fablebook.css` | asset | static | none — byte copy of the authored source | no analog |
| `priv/static/fablebook.js` | asset | static | none — byte copy of the authored source | no analog |
| `bin/build_chrome_assets` | utility (shell) | file-I/O | `bin/pre_push`, `bin/plt_key` | role-match |
| `test/contract/asset_drift_test.exs` | test (contract) | file-I/O | `test/contract/style_attr_test.exs` + `tarball_test.exs` tmp-dir style | exact |
| `test/contract/asset_css_content_test.exs` | test (contract) | transform (regex scan) | `test/contract/style_attr_test.exs` | exact |
| `test/contract/asset_js_content_test.exs` | test (contract) | transform (regex scan) | `test/contract/style_attr_test.exs` | exact |
| `test/fablebook/assets_delivery_test.exs` | test (plug + render) | request-response | `test/fablebook/canvas_token_test.exs`, `test/fablebook/book_live_csp_nonce_test.exs`, `hosts/operator/test/operator_host_test.exs` (conn style) | exact |
| `test/fablebook/router_canvas_test.exs` | test (router) | compile-time | itself | exact |
| `test/contract/tarball_test.exs` | test (contract) | file-I/O | itself | exact |
| `test/contract/mount_literal_ast_test.exs` | test (contract) | AST transform | itself | exact |
| `bin/verify_root_dependency_boundary` | utility (shell) | file-I/O | itself | exact |
| `mix.exs` | config | static | itself (`package/0`) | exact |
| `docs/adr/0005-livedashboard-style-packaging.md` | docs | transform | itself (`## Decision` bullets) | exact |
| `docs/adr/0003-iframe-canvas-through-host-pipeline.md` | docs | transform | itself (`## Amendments` block) | exact |
| `docs/adr/0019-dx-install-upgrade.md` | docs | transform | itself (Installer bullets) | exact |

## Pattern Assignments

### `lib/fablebook/assets.ex` (service / Plug, request-response)

**Analog (read-only reference):** `hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/controllers/assets.ex` — installed dependency, never edit.

**Compile-time embed + MD5 + immutable headers** (lines 6-50):

```elixir
css_path = Path.join(__DIR__, "../../../../dist/css/app.css")
@external_resource css_path
@css File.read!(css_path)

@hashes %{
  :css => Base.encode16(:crypto.hash(:md5, @css), case: :lower),
  :js => Base.encode16(:crypto.hash(:md5, @js), case: :lower)
}

def init(asset) when asset in [:css, :js], do: asset

def call(conn, asset) do
  {contents, content_type} = contents_and_type(asset)

  conn
  |> put_resp_header("content-type", content_type)
  |> put_resp_header("cache-control", "public, max-age=31536000, immutable")
  |> put_private(:plug_skip_csrf_protection, true)
  |> send_resp(200, contents)
  |> halt()
end

defp contents_and_type(:css), do: {@css, "text/css"}
defp contents_and_type(:js), do: {@js, "text/javascript"}
```

Fablebook adaptation: paths become `Path.join(__DIR__, "../../priv/static/fablebook.css")` / `.../fablebook.js`; add `url/2` and `current_hash/1`; add the digest check (`conn.path_params["digest"] == current_hash(kind)`) with a 404 branch, which LiveDashboard does not have.

**Module conventions** (`lib/fablebook/canvas_token.ex:1-30`): `@moduledoc false`, module attributes for constants, `@spec` on each public function, no comments that restate code.

**Do not use** `put_resp_content_type/2` — it emits `text/css; charset=utf-8` and fails the exact `text/css` assertion (Pitfall 9 in RESEARCH).

---

### `lib/fablebook/router.ex` (route / macro, compile-time transform)

**Analog:** itself. Extend the existing option pipeline; do not invent a second validation path.

**Option schema** (lines 30-33) — add `csp_nonce_assign_key` here:

```elixir
@canvas_options_schema [
  canvas_pipeline: [type: :atom],
  canvas_root_layout: [type: {:or, [{:tuple, [:atom, :atom]}, {:in, [false]}]}]
]
```

**Validation + typed error** (lines 142-161) — the existing pattern to extend:

```elixir
defp resolve_canvas_options(opts_ast, caller) do
  unless Keyword.keyword?(opts_ast) do
    raise_option_error(caller, "options must be a literal keyword list")
  end

  literals =
    Enum.map(opts_ast, fn {key, value} -> {key, literal_option(key, value, caller)} end)

  validated =
    try do
      NimbleOptions.validate!(literals, @canvas_options_schema)
    rescue
      error in NimbleOptions.ValidationError -> raise_option_error(caller, error.message)
    end

  Enum.flat_map(validated, fn
    {:canvas_pipeline, pipeline} -> [pipeline: pipeline]
    {:canvas_root_layout, layout} -> [root_layout: layout]
  end)
end
```

**Literal-atom guard + `CompileError`** (lines 163-168, 199-205):

```elixir
defp literal_option(:canvas_pipeline, pipeline, _caller)
     when is_atom(pipeline) and pipeline not in [nil, true, false],
     do: pipeline

defp literal_option(:canvas_pipeline, _pipeline, caller),
  do: raise_option_error(caller, "canvas_pipeline must be a literal pipeline atom")

defp raise_option_error(caller, description) do
  raise CompileError,
    file: caller.file,
    line: caller.line,
    description: description
end
```

`csp_nonce_assign_key` follows the same shape, rejecting `nil`/`true`/`false` (RESEARCH Open Question 5). Unknown keys already fall through `literal_option(_unknown, ...) -> nil`, so NimbleOptions raises `unknown options [...]` — keep that behavior and add a test.

**Emitted router code** (lines 67-87) — asset routes and the session MFA go inside this quote:

```elixir
quote do
  require Phoenix.Router
  require Phoenix.LiveView.Router

  # Preserve the fully qualified call required by the router macro AST.
  # credo:disable-for-next-line Credo.Check.Design.AliasUsage
  Phoenix.LiveView.Router.live_session :fablebook_catalog,
    session: %{"book" => unquote(book)} do
    # credo:disable-for-next-line Credo.Check.Design.AliasUsage
    Phoenix.LiveView.Router.live(
      unquote(path),
      Fablebook.BookLive,
      :catalog,
      as: :fablebook
    )
  end

  unquote(canvas_session)
end
```

The new shape replaces the map session with `{Fablebook.Router, :__session__, [...]}` and adds the two `Phoenix.Router.get` asset routes. `Phoenix.Router.scoped_path(__MODULE__, unquote(path)) <> "/assets"` must be **in the emitted quote inside the scope**, not the macro body (Pitfall 1).

**Session MFA reference** (installed dep, read-only): `hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/router.ex:300-335` builds `session: {__MODULE__, :__session__, session_args}`; lines 356-410 define `__session__/N` and read `conn.assigns[csp_nonce_assign_key[:style]]`. Fablebook's version reads `conn.assigns[key]` and returns a string-keyed map containing `"book"`, `"asset_base"`, and `"csp_nonce"`.

**`canvas_session/3`** (lines 90-140) is the pattern for threading a new option into a session: `Keyword.take(canvas_opts, [:root_layout])` and the conditional `pipe_through` wrapper.

---

### `lib/fablebook/book_live.ex` (component / LiveView, request-response)

**Analog:** itself.

**Mount** (lines 10-28) — session already carries `"book"`; extra keys are additive:

```elixir
def mount(params, %{"book" => book} = session, socket) when is_atom(book) do
  socket =
    socket
    |> assign_defaults(book)
    |> assign(:journey_previews, Map.get(session, "journey_previews", %{}))

  if connected?(socket) do
    subscribe_to_catalog(socket, book)
  end

  socket = load_initial_catalog(socket)

  {:ok, assign(socket, current_params: params, current_uri: nil)}
end
```

Add `asset_base: Map.get(session, "asset_base")` and the nonce-key assign after `assign_defaults/2`. `assign_new/3` only assigns when the key is absent, so the configured nonce key must be assigned before any nil fallback (Pitfall 8).

**Default assigns** (lines 1048-1093) — add `asset_base: nil` and `csp_nonce_assign_key: :csp_nonce` here; replace the hardcoded line 1092:

```elixir
|> assign_new(:csp_nonce, fn -> nil end)
```

with an assign of the configured key (the existing `:csp_nonce` fallback remains for direct mounts/tests only).

**Workbench render root** (lines 440-449) — tags go inside the `<main class="ui-catalog">` branch:

```elixir
def render(assigns) do
  assigns = Map.put_new(assigns, :selected_entry, nil)

  ~H"""
  <main
    :if={@live_action in [:catalog, :book, :journey, :screen]}
    class="ui-catalog"
    data-fablebook-root
    data-book={@book_info && @book_info.id}
  >
```

**Canvas document render root** (lines 938-965) — the canvas branch needs the stylesheet (and the script before the host's deferred `app.js`):

```elixir
<div :if={@live_action == :canvas} class="canvas-document" data-canvas-document>
  <div
    :if={!is_nil(@scenario_result) and not token_rejected?(Map.get(assigns, :canvas_render))}
    id="canvas-screen"
    phx-hook="FablebookCanvas"
    data-screen={@scenario_id}
    data-render-mode={Render.mode(@selected_entry)}
  >
```

Tag shape (verified nil behavior in RESEARCH): `<link rel="stylesheet" href={...} nonce={assigns[assigns.csp_nonce_assign_key]} />` and a classic `<script src={...} nonce={...}></script>` — no `defer`, no `async`, no `type="module"`. Guard both on `@asset_base` being present.

---

### `assets/css/fablebook.css` (asset / stylesheet, static transform)

**Analog:** `hosts/operator/priv/static/assets/app.css` — copy the chrome subset; keep the host copy in place this phase (Pitfall 6).

**Host rules to keep out of the shipped sheet** (lines 1-97): `:root`, `@font-face`, `*`, `body`, `::selection`, `input, textarea` caret, bare `a`, the global focus-visible block, `h1/h2/p` base rules, `.host-home`, `.primary-link`.

**Chrome starts here** (line 99):

```css
.ui-catalog {
  display: grid;
```

**Canvas document rules** (lines 1058-1068):

```css
.canvas-document {
  min-height: 100vh;
  padding: 16px;
  background: #fff;
}
```

**Responsive + reduced motion** (mobile block lines 1177-1313 minus the host rules at 1305-1312, wide block 1315-1338, host global reduced-motion 1340-1347):

```css
@media (prefers-reduced-motion: reduce) {
  *,
  *::before,
  *::after {
    scroll-behavior: auto !important;
    transition-duration: 0.01ms !important;
  }
}
```

Re-express this scoped to `.ui-catalog` / `.canvas-document` descendants; an unscoped `*` rule leaks into the Canvas subject (Pitfall 7). The UI-SPEC's Chrome Surface Inventory (89 selectors) is the extraction checklist; it is non-exhaustive, so the executor may add a selector the markup needs but may not add a new visual value.

---

### `assets/js/fablebook.js` (hook, event-driven)

**Analog:** unify two tracked host copies.

**Phase 24 navigation interception** (`hosts/vanilla/assets/js/app.js:46-102`):

```js
const fablebookHooks = {
  FablebookCanvas: {
    mounted() {
      const intercept = (event) => {
        if (event.defaultPrevented) return
        if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return

        const target = event.target instanceof Element ? event.target : null
        if (!target) return

        const anchor = target.closest("a[href]")
        const form = target.closest("form[action]")
        // ... modifier, download, data-phx-link, phx-click, target, origin,
        // same-document checks, then:
        event.preventDefault()
        this.pushEvent("fablebook_navigate", {path: destination(url)})
      }

      this.intercept = intercept
      this.el.addEventListener("click", intercept, true)
      this.el.addEventListener("submit", intercept, true)

      announceCanvasState("ready", this.el.dataset.screen)
    },
    destroyed() {
      this.el.removeEventListener("click", this.intercept, true)
      this.el.removeEventListener("submit", this.intercept, true)
    }
  }
}
```

**Copy hook, journey hook, announce, canvas-side responder** (`hosts/operator/priv/static/assets/app.js`):

- `announceCanvasState` (lines 2-13): same-origin `postMessage` of `{type: "fablebook:canvas", state, screen}`, with a try/catch.
- `FablebookJourneySteps` (lines 205-225): `mounted`/`updated` call `revealStep`, which compares `dataset.selectedStep`, no-ops on a URL hash, then `scrollIntoView` + focus the step's `h3`.
- `FablebookCopyScenario` (lines 232-253): async click handler reads `data-copy-source`, writes the clipboard, pushes `scenario_copy_result` with `{status: "copied"}` / `{status: "failed"}`, removes the listener on destroy.
- Canvas-side status responder (lines 256-269): answers `fablebook:canvas-status-request` for the matching screen. Include it in `FablebookCanvas.mounted` and remove it on destroy (RESEARCH Open Question 4).

**Bundle wrapper** (RESEARCH Pattern 3): one classic IIFE assigning `window.FablebookHooks = {FablebookCanvas, FablebookCopyScenario, FablebookJourneySteps}`. Do not include the parent-side status watcher, the mobile `Browse`/`Attrs` toggles, LiveSocket construction, CSRF, or topbar — those stay host-owned.

**Constraints:** no `eval`, no `new Function`, no inline JS, no `style=` / `setAttribute("style")` / `cssText` (`test/contract/style_attr_test.exs:12-16` scans `assets/js/**/*.{js,mjs,ts}`).

---

### `priv/static/fablebook.css` and `priv/static/fablebook.js` (asset, static)

**No analog.** These are byte-for-byte copies produced by `bin/build_chrome_assets`; the drift test, not a build tool, guarantees identity. Do not hand-edit them.

---

### `bin/build_chrome_assets` (utility / shell, file-I/O)

**Analog:** `bin/pre_push:1-8` and `bin/plt_key:1-8` for header, strict mode, and repo-root resolution:

```bash
#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
```

`bin/pre_push` resolves the root with `cd "$(git rev-parse --show-toplevel)"`; `bin/verify_root_dependency_boundary:9-10` uses `script_dir` + `repo_root`. Either style is fine. The script does two `cp` calls, no minification, no transform, and exits non-zero on failure.

---

### `test/contract/asset_drift_test.exs` (test / contract, file-I/O)

**Analog:** `test/contract/style_attr_test.exs:1-47` for shape; `test/contract/tarball_test.exs:6-8` for `@moduletag :tmp_dir`.

**Header and scanner shape** (`style_attr_test.exs:1-3, 20-26, 40-47`):

```elixir
defmodule Fablebook.Contract.StyleAttrTest do
  use ExUnit.Case, async: true

  @lib_patterns [ ... ]

  test "lib/ and Fablebook-authored JS carry no inline style" do
    hits = scan(Path.wildcard("lib/**/*.{ex,heex}"), @lib_patterns) ++ ...
    assert hits == [], "inline style found: #{Enum.join(hits, ", ")}"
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

Drift test: compare `File.read!(committed) == File.read!(authored)` for each pair; the failure message names `bin/build_chrome_assets`. Add a `@tag :tmp_dir` negative control that mutates a copy and asserts inequality (RESEARCH Code Examples, lines 531-559). The test is created in the CSS PR (plan 25-03) and covers the CSS pair; its `assets/js/*.js` glob picks up the JS pair automatically when plan 25-04 adds it, with no edit to the drift test.

---

### `test/contract/asset_css_content_test.exs` (test / contract, transform)

**Analog:** `test/contract/style_attr_test.exs` and `test/planning/canvas_claims_test.exs:37-43` for the "control" test that proves the checker catches a seeded violation.

Required assertions (ASSET-02):

```elixir
assert shipped_css =~ ".ui-catalog"
assert shipped_css =~ ".canvas-document"
refute shipped_css =~ ~r/^\s*:root\b/m
refute shipped_css =~ ~r/^\s*@font-face\b/m
refute shipped_css =~ ~r/^\s*body\b/m
```

Use the control-test convention from `canvas_claims_test.exs:37-43`: feed a seeded bad string through the same helper and assert it is flagged.

---

### `test/contract/asset_js_content_test.exs` (test / contract, transform)

**Analog:** `test/contract/style_attr_test.exs` and `test/planning/canvas_claims_test.exs:37-43`.

Required assertions (ASSET-03):

```elixir
assert shipped_js =~ "FablebookCanvas"
assert shipped_js =~ "FablebookCopyScenario"
assert shipped_js =~ "FablebookJourneySteps"
assert shipped_js =~ "fablebook_navigate"
assert shipped_js =~ "dataset.copySource"
```

The JS content test is added (`A`) in the same PR as `lib/` changes, which ADR 0021 allows; only a modified (`M`) contract test is forbidden there. Use the same seeded-violation control test.

---

### `test/fablebook/assets_delivery_test.exs` (test / plug + render, request-response)

**Analog:** `hosts/operator/test/operator_host_test.exs:1-4, 93, 774-775` for conn-request style; `test/fablebook/canvas_token_test.exs:212-237` and `test/fablebook/book_live_csp_nonce_test.exs:10-24` for mount/render/parse.

The plug and render cases share one file to keep plan 25-04 at ten modified files.

```elixir
defmodule OperatorHost.OperatorBookTest do
  use ExUnit.Case, async: false
  import Plug.Conn
  import Phoenix.ConnTest

  @endpoint OperatorHost.Endpoint

  conn = get(build_conn(), path)
  assert conn.status == 200
```

For the plug half, use `Plug.Test.conn(:get, "/assets/css-" <> digest) |> Fablebook.Assets.call(:css)`, then assert `conn.status`, `conn.resp_body`, `get_resp_header(conn, "content-type") == ["text/css"]`, `cache-control`, and the stale-digest 404. Keep `async: true`; no endpoint is needed.

For the render half, mount and render (see the analog):

```elixir
{:ok, socket} = BookLive.mount(%{}, %{"book" => Book}, %Phoenix.LiveView.Socket{})
# ... set live_action, params ...
html =
  socket.assigns
  |> BookLive.render()
  |> Safe.to_iodata()
  |> IO.iodata_to_binary()

html
|> LazyHTML.from_fragment()
|> LazyHTML.query("iframe#book-canvas")
|> LazyHTML.attribute("src")
|> List.first()
```

**Nonce assign** (`book_live_csp_nonce_test.exs:10-24`):

```elixir
socket = %Phoenix.LiveView.Socket{
  private: %{live_temp: %{}, assign_new: {%{csp_nonce: "nonce-abc"}, []}}
}

{:ok, socket} = BookLive.mount(%{}, %{"book" => @book}, socket)
assert socket.assigns.csp_nonce == "nonce-abc"
```

New tests assert: the `<link>` and `<script>` carry the configured nonce, a custom session key works, `nil` omits the attribute, and the script tag has no `defer`/`async`/`type="module"`.

---

### `test/fablebook/router_canvas_test.exs` (test / router, compile-time)

**Analog:** itself. Add tests using the existing helpers (lines 92-120):

```elixir
defp route(router, path), do: Enum.find(router.__routes__(), &(&1.path == path))

defp live_session(router, path) do
  {_, _, _, session} = route(router, path).metadata.phoenix_live_view
  session
end

defp compile_mount(opts_source) do
  Code.compile_string("""
  defmodule Fablebook.RouterCanvasTest.Throwaway#{System.unique_integer([:positive])} do
    use Phoenix.Router
        import Fablebook.Router

    pipeline :browser do
      plug :accepts, ["html"]
    end

    scope "/dev" do
      pipe_through :browser
      fablebook "/fablebook", Fablebook.RouterCanvasTest.Book, #{opts_source}
    end
  end
  """)
end
```

Existing option-error assertions (lines 168-184) are the template for the new `csp_nonce_assign_key` default/custom/unknown cases. Assert the session MFA shape and the two asset route paths here too.

---

### `test/contract/tarball_test.exs` (test / contract, file-I/O) — test-only PR

**Analog:** itself. Change only these points (lines 10-12, 95-140):

```elixir
@top_level ~w(mix.exs .formatter.exs README.md LICENSE CHANGELOG.md usage-rules.md)
@denied_prefixes ~w(storybook/ design/ hosts/ test/ bench/ docs/ .planning/ priv/)
@denied_extensions ~w(.beam .tar)
```

```elixir
defp expected_files do
  lib = for path <- Path.wildcard("lib/**", match_dot: true), File.regular?(path), do: path
  Enum.sort(lib ++ @top_level ++ ["hex_metadata.config"])
end

defp denied?(file) do
  base = Path.basename(file)

  String.starts_with?(file, @denied_prefixes) or Path.extname(file) in @denied_extensions or
    base == ".DS_Store" or String.starts_with?(base, ".env")
end

defp packaged?(file),
  do: file == "lib" or String.starts_with?(file, "lib/") or file in @top_level
```

Sequencing (RESEARCH Pitfall 5): add `@assets ~w(priv/static/fablebook.css priv/static/fablebook.js)`; include each asset in `expected_files/0` only when `File.regular?/1`; exempt `@assets` from `denied?/1`; add `@assets` to `packaged?/1`; keep the `priv/static/app.js` rejection control in the "rejects unlisted and denied files" test (lines 37-49).

---

### `test/contract/mount_literal_ast_test.exs` (test / contract, AST transform) — test-only PR

**Analog:** itself. Two breakages must be fixed before the implementation (RESEARCH Pitfalls 2-3).

Current finder (lines 90-97, 116-136):

```elixir
defp mounted_book(book_ast) do
  expansion = expand_mount(book_ast)

  case find_router_get_args(expansion) do
    ["/fablebook", _placeholder, book, [as: :fablebook]] -> book
    nil -> find_live_session_book(expansion)
  end
end

defp find_router_get_args({:__block__, _, expressions}) do
  Enum.find_value(expressions, &find_router_get_args/1)
end

defp find_router_get_args({{:., _, [_router, :get]}, _, args}), do: args
defp find_router_get_args(_other), do: nil

defp find_live_session_book(ast) do
  {_ast, book} =
    Macro.prewalk(ast, nil, fn
      {{:., _, [_router, :live_session]}, _, [_, [session: {:%{}, _, [{"book", book}]}], _]} =
          node,
        nil ->
        {node, book}

      node, found ->
        {node, found}
    end)

  book || flunk("expected Fablebook.Router to put the compiled Book in the LiveView session")
end
```

Fix: stop relying on `find_router_get_args/1` for the book (the asset `get` routes now match first and raise `CaseClauseError`); match both the map session and `{:{}, _, [_, :__session__, [book | _]]}`; keep the assertion that the book is the exact resolved module. Do not touch the implementation in the same PR.

---

### `bin/verify_root_dependency_boundary` (utility / shell, file-I/O)

**Analog:** itself. The failing logic is `check_dependency_delta/0` (lines 152-178):

```bash
check_dependency_delta() {
  local base_ref="${FABLEBOOK_BASE_REF:-origin/main}"
  local file diff_output line

  for file in mix.exs mix.lock mix.floor.lock; do
    diff_output="$(git -C "$repo_root" diff --unified=0 "$base_ref" -- "$file")"

    while IFS= read -r line; do
      case "$line" in
        ""|diff\ --git*|index\ *|---\ *|+++\ *|@@*) continue ;;
        +*)
          allowed_test_only_change "$file" "$line" ||
            fail "unexpected root dependency addition in $file"
          ;;
        -*)
          allowed_security_patch_removal "$file" "$line" ||
            fail "unexpected root dependency removal or modification in $file"
          ;;
      esac
    done <<< "$diff_output"
  done
}
```

Extend `allowed_test_only_change/2` with the exact old/new `files:` lines, and add positive and negative self-test cases in `self_test/0` (lines 76-150). The negative control must keep `priv/static/app.js` failing.

---

### `mix.exs` (config, static)

**Analog:** itself (`package/0`, lines 73-79):

```elixir
defp package do
  [
    licenses: ["MIT"],
    links: %{"GitHub" => @source_url},
    files: ~w(lib mix.exs .formatter.exs README.md LICENSE CHANGELOG.md usage-rules.md)
  ]
end
```

Add exactly `priv/static/fablebook.css` and `priv/static/fablebook.js`. No dependency changes; `test/contract/dependency_budget_test.exs:13-20` and `bin/verify_root_dependency_boundary` enforce that.

---

### `docs/adr/0005-livedashboard-style-packaging.md`, `docs/adr/0003-iframe-canvas-through-host-pipeline.md`, `docs/adr/0019-dx-install-upgrade.md` (docs)

**Analog:** themselves.

- ADR 0005 "Chrome assets" (lines 16-19) currently says "built ... with the standalone `tailwind`/`esbuild` Hex binaries" and "CI checks the committed bundle against a fresh build". Amend to the authored `assets/` source copied byte-for-byte to `priv/static/` with a drift test. Keep one `## Reversal trigger`.
- ADR 0003 line 27 says placement CSS is "through a nonce'd `<style>`"; line 32 starts `## Amendments (Canvas containment, 2026-12-09)`. Append a bullet to that existing amendments block or use a singular `## Amendment (...)`; `test/planning/canvas_claims_test.exs:57-71` treats a second `## Amendments` heading as a violation and also checks the existing block's needles.
- ADR 0019 line 14 says the installer "Never touches `app.js`". Add the hook-registration notice path without weakening that line.

## Shared Patterns

### Contract-test style
**Source:** `test/contract/style_attr_test.exs`, `test/contract/tarball_test.exs`, `test/planning/canvas_claims_test.exs`
**Apply to:** every new `test/contract/*.exs`

- `use ExUnit.Case, async: true` unless the test touches git/Mix state.
- Module attributes hold patterns and expected sets; private helpers do the scanning.
- Every checker gets a "control" test that feeds a known violation and asserts it is caught.
- Failure messages name the fix (`"run bin/build_chrome_assets"`).
- `@moduletag :release` only for the tarball test; `@moduletag :tmp_dir` for tests that write files.

### ADR 0021 sequencing
**Source:** `test/planning/contract_rule_test.exs:8-11, 119-127`
**Apply to:** the whole phase

```elixir
@pairs [
  {"test/contract/", ["lib/", ".github/"]},
  {"test/planning/", [".planning/intent/", ".planning/REQUIREMENTS.md"]}
]
```

An added (`A`) contract test is allowed alongside `lib/`; a modified (`M`) one is not. So: PR 1 docs, PR 2 test-only (`tarball_test`, `mount_literal_ast_test`), PR 3 CSS (creates `asset_drift_test` covering the CSS pair), PR 4 delivery + JS (adds `asset_js_content_test`; the drift glob now also covers the JS pair), PR 5 nonce option.

### Typed compile-time errors
**Source:** `lib/fablebook/router.ex:199-205`
**Apply to:** every new router option

`raise CompileError, file: caller.file, line: caller.line, description: ...`. Never `raise ArgumentError` for option validation (the existing `ArgumentError` at line 187 comes from Phoenix's pipeline check, not from Fablebook's own validation).

### Nonce propagation
**Source:** `lib/fablebook/book_live.ex:1048-1093` + installed-dep `Phoenix.LiveDashboard.Router.__session__/N`
**Apply to:** `BookLive.mount/3`, `render/1`, the catalog and canvas session MFAs

Read the configured key, not `:csp_nonce`. Assign with `assign_new/3` before any nil fallback. Every Fablebook-authored `<link>` and `<script>` carries the nonce. The nonce belongs on document tags, never on the asset response.

### Byte-identical file comparison
**Source:** `test/contract/tarball_test.exs:100-104`, `test/contract/style_attr_test.exs:40-47`
**Apply to:** the drift test and the build script

Use `File.read!/1` and direct `==`; no normalization, no line-ending rewriting. The copy is `cp`, not a formatter.

### CSS host/chrome boundary
**Source:** `hosts/operator/priv/static/assets/app.css:1-97, 99-1062, 1058-1068, 1340-1347`; UI-SPEC "Host-Owned vs Shipped Boundary"
**Apply to:** `assets/css/fablebook.css` and its content test

Host keeps `:root`, `@font-face`, `body`, `*`, `::selection`, caret/input, bare element rules, global focus-visible, `.host-home`, `.primary-link`, operator preview styles, and the global reduced-motion `*` rule. Shipped sheet scopes base re-expressions and reduced motion under `.ui-catalog` / `.canvas-document`. Do not remove chrome from the operator CSS in Phase 25 (Pitfall 6).

## No Analog Found

| File | Role | Data Flow | Reason |
|------|------|-----------|--------|
| `priv/static/fablebook.css` | asset | static | Generated byte copy; no source analog. Created by `bin/build_chrome_assets`. |
| `priv/static/fablebook.js` | asset | static | Generated byte copy; no source analog. Created by `bin/build_chrome_assets`. |

The two committed copies are intentionally generated, not authored; the planner should treat them as outputs of the build script and guard them with the drift test.

## Metadata

**Analog search scope:** `lib/`, `test/contract/`, `test/fablebook/`, `test/planning/`, `bin/`, `hosts/operator/`, `hosts/vanilla/`, `docs/adr/`, root `mix.exs`
**Files scanned:** 30+ (read or grepped; 19 tracked analog paths confirmed with `git ls-files`)
**Installed-dependency references (read-only, never edit):** `hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/controllers/assets.ex`, `.../router.ex`
**Pattern extraction date:** 2026-12-19

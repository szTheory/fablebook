# Phase 26: Host consumption and browser proof - Pattern Map

**Mapped:** 2026-12-20
**Files analyzed:** 20 (13 modified, 7 created)
**Analogs found:** 20 / 20 (18 strong, 2 partial)

All analog paths below are git-tracked source, verified with `git ls-files -- <path>` in this session. No gitignored mirror or `deps/` path is named as a pattern source; `deps/` paths appear only as behavioural evidence in the research, not as files to copy.

## File Classification

| New/Modified File | Action | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|--------|------|-----------|----------------|---------------|
| `hosts/vanilla/assets/js/app.js` | modify | config (JS bootstrap) | event-driven | `hosts/operator/priv/static/assets/app.js` (LiveSocket construction + hooks map) | role-match |
| `hosts/operator/priv/static/assets/app.js` | modify | config (JS bootstrap) | event-driven | `hosts/vanilla/assets/js/app.js` (LiveSocket construction) | role-match |
| `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex` | create | middleware (Plug) | request-response | `hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex` | exact |
| `hosts/vanilla/lib/vanilla_web/router.ex` | modify | route config | request-response | itself (pipeline + scope) | exact |
| `hosts/operator/lib/operator_host.ex` | modify | route config + middleware | request-response | itself (`SecurityHeaders`, `Router`) + `lib/fablebook/router.ex:112-121` session shape | exact |
| `hosts/operator/storybook/operator_book.ex` | modify | session provider | request-response | itself (`JourneyPreview.session/1`) + `lib/fablebook/router.ex:114-121` | exact |
| `hosts/vanilla/config/test.exs` | modify | config | batch | itself (`e2e?` block) | exact |
| `hosts/vanilla/test/test_helper.exs` | modify | test bootstrap | batch | itself | exact |
| `hosts/vanilla/test/support/e2e_js_logger.ex` | create | test support (recorder) | event-driven | `hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex` (env gate) + `PhoenixTest.Playwright.JsLogger` (behaviour) | partial (no custom logger exists yet) |
| `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs` | create | test (browser E2E) | event-driven | `hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs` + `canvas_browser_fidelity_test.exs` | exact |
| `hosts/vanilla/test/vanilla_web/canvas_browser_{containment,fidelity,navigation,reload}_test.exs` | modify | test (browser E2E) | event-driven | each file's own `@message_recorder` | exact |
| `hosts/operator/priv/static/assets/app.css` | modify | config (stylesheet) | transform | itself (host base/preview blocks) + `priv/static/fablebook.css` (replacement source) | exact |
| `hosts/operator/test/operator_host_test.exs` | modify | test (integration) | request-response | itself (CSS read helpers + asset test) | exact |
| `hosts/operator/test/controls_copy_test.exs` | modify | test (integration) | request-response | itself | exact |
| `test/contract/host_asset_consumption_test.exs` | create | test (contract) | batch | `test/contract/asset_drift_test.exs` (file drift + negative control) + `test/contract/ci_scripts_test.exs` (repo-file assertions) | exact |
| `test/contract/docs_drift_test.exs` | create | test (contract) | batch | `test/fablebook/install_docs_test.exs` + `test/contract/asset_drift_test.exs` | exact |
| `README.md` | modify | docs | transform | itself (fence + citation contract) | exact |
| `usage-rules.md` | modify | docs | transform | itself | exact |
| `docs/adr/0005-livedashboard-style-packaging.md` | modify | docs (decision record) | transform | itself (existing option list) | exact |
| `docs/adr/0020-host-apps-dogfood.md` | modify | docs (decision record) | transform | itself (Phase 24 amendment) | exact |

## Pattern Assignments

### `hosts/vanilla/assets/js/app.js` (config, event-driven)

**Analog:** `hosts/operator/priv/static/assets/app.js` (LiveSocket construction) and the file's own current shape.

**Imports pattern** (lines 20-26, unchanged):
```javascript
import "phoenix_html"
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import {hooks as colocatedHooks} from "phoenix-colocated/vanilla"
import topbar from "../vendor/topbar"
```

**Deletion boundary** (lines 28-102): remove `announceCanvasState` (28-39), `sameDocument` (41-42), `destination` (44) and the whole `const fablebookHooks = {...}` object (46-102). The shipped bundle already carries all four (`assets/js/fablebook.js:3-16,18-87`).

**Core pattern — merge the shipped global** (replace line 108):
```javascript
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: {...colocatedHooks, ...(window.FablebookHooks || {})},
})
```
The operator form is the single-spread variant (`const hooks = {...window.FablebookHooks}`) because the operator has no colocated hooks.

**Keep unchanged** (lines 111-114 topbar, 117 `liveSocket.connect()`, 123 `window.liveSocket`, 131-158 live-reload block). Do not touch `hosts/vanilla/assets/css/app.css` or the Tailwind config.

**Load-order contract** (why the global exists): `hosts/vanilla/lib/vanilla_web/components/layouts/root.html.heex:9-10` loads `app.js` with `defer`; `lib/fablebook/book_live.ex:468-472` emits a classic (non-deferred) `<script>` in the body. The classic script runs during parsing, before the deferred host script. Do not add a Fablebook `<link>`/`<script>` to the root layout.

---

### `hosts/operator/priv/static/assets/app.js` (config, event-driven)

**Analog:** `hosts/vanilla/assets/js/app.js` for the LiveSocket block; the file's own structure for the host-only behavior to keep.

**Deletion boundary:**
- Delete `announceCanvasState` (lines 2-13).
- Delete `const canvasScreen = ...` (line 203), the local `const hooks = {...}` object (204-254) and the canvas-side status responder (256-269). The shipped `FablebookCanvas` includes the status responder (`assets/js/fablebook.js:61-86`).
- Replace the local hooks object with one line:
```javascript
const hooks = {...window.FablebookHooks};
```

**Keep unchanged** (host-only behavior, per UI-SPEC "Host-Owned vs Shipped Boundary"):
- Parent-side canvas status watcher, lines 15-127 (`[data-canvas-frame]` / `[data-canvas-status]`).
- Mobile `Browse` disclosure, lines 129-163 (`#catalog-navigation-toggle` / `#catalog-navigation`).
- Mobile `Attrs` sheet, lines 165-201 (`#scenario-attrs-toggle` / `#scenario-inspector`).
- LiveSocket block, lines 271-280 (`hooks,` stays at line 274).

`{...undefined}` is valid JS and yields `{}` on the host home page where no Fablebook script exists; do not add a guard.

---

### `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex` (middleware, request-response)

**Analog:** `hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex` — same role (env-gated `:browser`-pipeline plug), same file location, same module shape.

**Full analog** (`browser_csp.ex`, whole file):
```elixir
defmodule VanillaWeb.Plugs.BrowserCsp do
  @moduledoc false

  @behaviour Plug

  import Plug.Conn

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(conn, _opts) do
    if System.get_env("FABLEBOOK_E2E") == "1" do
      nonce = Base.url_encode64(:crypto.strong_rand_bytes(18), padding: false)

      conn
      |> assign(:csp_nonce, nonce)
      |> put_resp_header("content-security-policy", policy(nonce))
    else
      conn
    end
  end
```

Copy this exact shape: `@moduledoc false`, `@behaviour Plug`, `import Plug.Conn`, `@impl` on both callbacks, `if System.get_env("FABLEBOOK_E2E") == "1"` gate, unchanged `conn` in the else branch.

**New body:**
```elixir
def call(conn, _opts) do
  if System.get_env("FABLEBOOK_E2E") == "1" do
    put_session(conn, "journey_previews", %{
      "header" => %{
        description: "A header walks from a title-only state to a subtitle.",
        steps: [
          %{title: "Start with a title", description: "The title-only header.", scenario_id: "title_only"},
          %{title: "Add a subtitle", description: "The header with a subtitle.", scenario_id: "with_subtitle"}
        ]
      }
    })
  else
    conn
  end
end
```

**Fixture keys that must match** (verified):
- Book id `"vanilla"` — `hosts/vanilla/storybook/book.ex:6`.
- Story id `"header"` — derived from `VanillaWeb.Storybook.Header`.
- Scenario ids `"title_only"` / `"with_subtitle"` — `hosts/vanilla/storybook/header.ex:6-12`.
- Route: `/dev/fablebook/book/vanilla/journey/header?scenario=title_only`.

**Why it reaches the LiveView:** `BookLive.mount/3` reads `Map.get(session, "journey_previews", %{})` (`lib/fablebook/book_live.ex:17`); LiveView merges the Plug session under the router `session:` map. The macro's map has no `"journey_previews"` key, so the Plug value survives.

---

### `hosts/vanilla/lib/vanilla_web/router.ex` (route config, request-response)

**Analog:** itself, lines 4-15.

**Core pattern** (lines 4-15):
```elixir
pipeline :browser do
  plug :accepts, ["html"]
  plug :fetch_session
  plug :fetch_live_flash
  plug :put_root_layout, html: {VanillaWeb.Layouts, :root}
  plug :protect_from_forgery
  plug :put_secure_browser_headers
end
```

Add exactly one line after `plug :fetch_session`:
```elixir
plug VanillaWeb.Plugs.E2eJourneyPreview
```
`fetch_session` must precede it (`put_session/3` requires the session fetched). Do not touch the `fablebook "/fablebook", VanillaWeb.Storybook, canvas_pipeline: :browser_csp` line (45) — `test/fablebook/install_docs_test.exs` compares it to the README fence.

---

### `hosts/operator/lib/operator_host.ex` (route config + middleware, request-response)

**Analog:** itself.

**Middleware pattern** (`OperatorHost.SecurityHeaders.call/2`, lines 62-76):
```elixir
def call(conn, _opts) do
  nonce = Base.url_encode64(:crypto.strong_rand_bytes(18), padding: false)

  conn
  |> put_resp_header(
    "content-security-policy",
    "... script-src 'self' 'nonce-#{nonce}'; style-src 'self' 'nonce-#{nonce}'; ..."
  )
  ...
end
```
Add `|> assign(:csp_nonce, nonce)` to the pipeline so the session MFA reads the same nonce as the header. `assign/3` is already available via `import Plug.Conn` (line 57).

**Route pattern** (lines 139-154) — the two asset routes go inside the existing `scope "/admin/dev"`, before the `live_session` block:
```elixir
if Application.compile_env(:operator_host, :dev_routes, false) do
  scope "/admin/dev" do
    pipe_through(:browser)

    get("/fablebook/assets/css-:digest", Fablebook.Assets, :css, as: :fablebook_asset_css)
    get("/fablebook/assets/js-:digest", Fablebook.Assets, :js, as: :fablebook_asset_js)

    live_session :operator_book, session: {OperatorHost.Book.JourneyPreview, :session, []} do
      ...
    end
  end
end
```
Mirror `lib/fablebook/router.ex:78-85` for the exact route shape and action names. `Fablebook.Assets.call/2` compares `conn.path_params["digest"]` and 404s on mismatch (`lib/fablebook/assets.ex:30-44`); no extra action code is needed.

**Session shape** (the contract, `lib/fablebook/router.ex:114-121`):
```elixir
def __session__(conn, book, asset_base, nonce_key) do
  %{
    "book" => book,
    "asset_base" => asset_base,
    "csp_nonce_assign_key" => nonce_key,
    "csp_nonce" => conn.assigns[nonce_key]
  }
end
```
`BookLive.mount/3` reads `"asset_base"`, `"csp_nonce_assign_key"` (default `:csp_nonce`) and `"csp_nonce"` (`lib/fablebook/book_live.ex:11-20`); `render/1` gates the tags on `@asset_base` (lines 462-472).

---

### `hosts/operator/storybook/operator_book.ex` (session provider, request-response)

**Analog:** itself, `OperatorHost.Book.JourneyPreview.session/1`, lines 104-143.

**Current shape** (lines 104-112):
```elixir
defmodule OperatorHost.Book.JourneyPreview do
  @moduledoc false

  @doc false
  def session(_conn) do
    # Order follows /flows/1/steps in the pinned Logistify excerpt.
    %{
      "book" => OperatorHost.Book,
      "journey_previews" => %{
```

**Change:** `def session(conn) do`, keep `"book"` and `"journey_previews"` verbatim, append:
```elixir
"asset_base" => "/admin/dev/fablebook/assets",
"csp_nonce_assign_key" => :csp_nonce,
"csp_nonce" => conn.assigns[:csp_nonce]
```
Keep `@moduledoc false` / `@doc false`. Prefer duplicating the four keys over calling `Fablebook.Router.__session__/4` (it is `@doc false`).

---

### `hosts/vanilla/config/test.exs` (config, batch)

**Analog:** itself, lines 5, 12-21.

**Gating pattern** (lines 5, 10-21):
```elixir
e2e? = System.get_env("FABLEBOOK_E2E") == "1"

config :vanilla, VanillaWeb.Endpoint,
  ...
  server: e2e?

if e2e? do
  config :phoenix_test,
    otp_app: :vanilla,
    playwright: [
      assets_dir: "./assets",
      timeout: 10_000,
      browser_launch_timeout: 60_000,
      browser_pools: [[id: :default_pool, size: 1]]
    ]
end
```

Add one key to the existing `playwright:` keyword list: `js_logger: VanillaWeb.E2e.JsLogger`. Do not add a new `if` block or change `dev_routes: true` (line 37).

---

### `hosts/vanilla/test/test_helper.exs` (test bootstrap, batch)

**Analog:** itself (whole file):
```elixir
ExUnit.start(exclude: [:browser])

if System.get_env("FABLEBOOK_E2E") == "1" do
  {:ok, _} = PhoenixTest.Playwright.Supervisor.start_link()
  Application.put_env(:phoenix_test, :base_url, VanillaWeb.Endpoint.url())
end
```

Add the Agent start inside the existing `if`, before `PhoenixTest.Playwright.Supervisor.start_link()`:
```elixir
{:ok, _} = Agent.start_link(fn -> [] end, name: VanillaWeb.E2e.Errors)
```
Order matters: the logger resolves the Agent on the first page event, so it must exist before the supervisor starts.

---

### `hosts/vanilla/test/support/e2e_js_logger.ex` (test support, event-driven)

**Analog:** no exact analog exists (partial). Use the env-gated module shape from `hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex` plus the default behaviour implementation in `hosts/vanilla/deps/phoenix_test_playwright/lib/phoenix_test/playwright/js_logger.ex` (`@behaviour PlaywrightEx.JsLogger`, `@impl true def log(level, text, msg)`).

**Target shape** (research §Code Examples; behaviour verified in `playwright_ex/lib/playwright_ex/periphery/js_logger.ex`):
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
Delegating preserves the default `Logger` output. `text` is the message body; `msg` is `%{params: %{location: ...}}`. Console `"error"` maps to `:error` and `page_error` is logged at `:error` by the connection (`deps/playwright_ex/lib/playwright_ex/processes/connection.ex:718-733`), which is why one logger covers both signals. Keep `@moduledoc false` (host support modules follow that convention, e.g. `browser_csp.ex`).

---

### `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs` (browser E2E, event-driven)

**Analog:** `hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs` (thinnest real path) and `canvas_browser_fidelity_test.exs` (computed styles via `js/2`).

**Module header pattern** (`smoke_test.exs:9-16`):
```elixir
use PhoenixTest.Playwright.Case, async: false

import PhoenixTest

@moduletag browser: :chromium

@workbench "/dev/fablebook"
@canvas_selector "iframe#book-canvas >> internal:control=enter-frame"
```

**Init-script pattern** (`smoke_test.exs:49-57`):
```elixir
defp record_canvas_messages(conn) do
  PhoenixTest.Playwright.unwrap(conn, fn %{context_id: context_id} ->
    {:ok, _} =
      PlaywrightEx.BrowserContext.add_init_script(context_id,
        source: @message_recorder,
        timeout: 10_000
      )
  end)
end
```
Install init scripts before `visit` (the UI-SPEC requires collection from before navigation).

**Wait pattern** (`smoke_test.exs:59-75`):
```elixir
defp assert_canvas_ready(conn) do
  PhoenixTest.Playwright.unwrap(conn, fn %{frame_id: frame_id} ->
    expression = """
    () => (window.__fablebookMessages || []).some(
      (message) => message.type === "fablebook:canvas" && message.state === "ready")
    """

    case PlaywrightEx.Frame.wait_for_function(frame_id,
           expression: expression,
           is_function: true,
           timeout: 10_000
         ) do
      {:ok, _} -> :ok
      {:error, error} -> flunk("canvas never announced ready: #{inspect(error)}")
    end
  end)
end
```
No `Process.sleep`, no `setTimeout`, no `async: true`. Reuse this exact `wait_for_function` + `flunk` shape for every wait.

**JS evaluation helper** (`fidelity_test.exs:278-286`) — copy verbatim for computed-style assertions:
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

**Computed-style pattern** (`fidelity_test.exs:57-96`): one `js/2` call returning a map, then plain `assert` on each field. For the chrome, read `getComputedStyle` in the main frame and assert the UI-SPEC table:
- `.ui-catalog`: `display == "grid"`, first `gridTemplateColumns` token `"256px"` (Chromium resolves tracks; split on space).
- `.catalog-sidebar`: `position == "sticky"`, `backgroundColor == "rgb(255, 255, 255)"`, `borderRightWidth == "1px"`, `borderRightColor == "rgb(217, 214, 206)"`.
- `.catalog-main`: `paddingTop == "32px"`, `paddingLeft == "32px"`, `backgroundColor == "rgb(255, 255, 255)"`.
- `.canvas-shell`: `padding == "24px"`, `borderTopWidth == "1px"`.
- `#book-canvas`: `minHeight == "680px"`.

**Stylesheet provenance pattern** (`fidelity_test.exs:66-88`): map `Array.from(document.styleSheets)` to `{href, rules}` with `try/catch` around `cssRules.length`, then assert a sheet whose `href` ends with `/dev/fablebook/assets/css-#{Fablebook.Assets.current_hash(:css)}` and `rules > 0`. Import `Fablebook.Assets` at test compile time; the hash is a compile-time constant.

**Error-collector assertion:** reset the Agent in `setup`, assert `Agent.get(VanillaWeb.E2e.Errors, & &1) == []` after the final DOM assertion plus one `js(conn, "() => true")` round-trip. The reset goes in `setup` so load-time errors from the navigation are retained.

**Hook-mount assertions:**
1. `window.FablebookHooks` keys sorted equals `["FablebookCanvas", "FablebookCopyScenario", "FablebookJourneySteps"]` (global at `assets/js/fablebook.js:134-138`).
2. `FablebookCanvas`: `assert_canvas_ready/1` from the smoke test, plus screen id equals `#book-canvas`'s `data-screen`.
3. `FablebookCopyScenario`: `click(conn, "#scenario-copy-action", ...)`, then `wait_for_function` for `.scenario-copy-success` or `.scenario-copy-failure` (rendered at `lib/fablebook/book_live.ex:938-943`). Either terminal outcome is a pass; a stuck `aria-busy="true"` is a failure.
4. `FablebookJourneySteps`: visit the journey URL, assert `#journey-steps[data-selected-step="journey-step-1"]`, then `wait_for_function` for `document.activeElement === document.querySelector("#journey-step-1 h3")`. The hook focuses `#journey-step-1 h3` (`assets/js/fablebook.js:102-107`); the h3 carries `tabindex="-1"` (`lib/fablebook/book_live.ex:1060`). If a lazy step iframe steals focus on the first hosted run, assert the real mount and record focus as `not-run` (do not weaken the mount claim).

---

### `hosts/vanilla/test/vanilla_web/canvas_browser_{containment,fidelity,navigation,reload}_test.exs` (browser E2E, event-driven)

**Analog:** each file's own `@message_recorder`.

**Current line** (containment 22, fidelity 36, navigation 22, reload 44):
```javascript
window.__fablebookMessages.push({ type: data.type, state: data.state, screen: data.screen, search: data.search || "" })
```

**Replacement:**
```javascript
window.__fablebookMessages.push({
  type: data.type,
  state: data.state,
  screen: data.screen,
  search: (event.source && event.source.location && event.source.location.search) || ""
})
```
One line per file. The shipped hook posts `{type, state, screen}` only (`assets/js/fablebook.js:3-9`), so `data.search` is always `undefined`; the recorder must derive it from `event.source`. Preserve every existing assertion. `canvas_browser_smoke_test.exs` does not read `search` (lines 24-29 record `origin` instead) — leave it alone.

---

### `hosts/operator/priv/static/assets/app.css` (stylesheet, transform)

**Analog:** the file's own host-owned blocks; the replacement chrome content is `priv/static/fablebook.css`.

**Verified boundaries** (line numbers from this session):
- Keep host base: lines 1-98 (`:root`, `@font-face`, `*`, `body`, `::selection`, `a`, `h1`, `h2`, `p`, `.host-home`, `.primary-link`).
- Remove chrome: line 99 (`.ui-catalog {`) through the `.canvas-document` rule ending at line 1062, **except** keep `.empty-state, .unavailable-state` (lines 806-816) and `.text-link` (818+) — `OperatorHost.ErrorHTML` renders them and links only `/assets/app.css` (`operator_host.ex:41-47`).
- Keep host preview: line 1064 (`.operator-preview {`) through 1175 (`.illustrative-notice`), including `.record-facts`, `.empty-scenario`, `.illustrative-*`, `.status-word`.
- `@media (max-width: 767px)` (line 1177): remove `.ui-catalog`, `.catalog-*`, `.journey-*`, `.scenario-*`, `.screen-*`, `.book-overview-*`, `.canvas-shell`, `.canvas-document`, `.breadcrumbs`; keep `.operator-preview`, `.record-facts`.
- `@media (min-width: 1280px)` (line 1315): all chrome — remove.
- `@media (prefers-reduced-motion: reduce)` (line 1340): host-owned global — keep.
- Remove `.scenario-copy-source:focus-visible` from the host `a:focus-visible, ...` selector list (line 52); the shipped CSS covers it under `.ui-catalog`.

Every removed selector exists in `priv/static/fablebook.css` (verified in research, including `.scenario-state-error`, `.scenario-copy-*`, `.journey-*`, `.canvas-shell`, `#book-canvas`, `.visually-hidden`, `.canvas-document`). Do not edit `priv/static/fablebook.css`; it is generated from `assets/css/fablebook.css` and guarded by `test/contract/asset_drift_test.exs`.

---

### `hosts/operator/test/operator_host_test.exs` (integration test, request-response)

**Analog:** itself.

**Module attributes** (lines 1-19):
```elixir
defmodule OperatorHost.OperatorBookTest do
  use ExUnit.Case, async: false
  import Plug.Conn
  import Phoenix.ConnTest

  @endpoint OperatorHost.Endpoint
  @root "/admin/dev/fablebook"
  @app_css Path.expand("../priv/static/assets/app.css", __DIR__)
```

**Change:** add `@shipped_css Path.expand("../../../priv/static/fablebook.css", __DIR__)` (repo root `priv/static`) and switch the chrome assertions at lines 220 ("catalog chrome meets the approved contrast, target, type, and spacing scales"), 356 ("Canvas status stays accessible..."), 506 ("main surfaces stay white...") to `File.read!(@shipped_css)`. Keep `@app_css` for host-only rules (`a:focus-visible`, `.operator-preview`, `.record-facts`).

The local helpers `css_declaration/3`, `css_hex_color/1`, `contrast_ratio/2` stay as-is; only the read source changes.

**Asset-route test pattern** (lines 767-778) — extend the existing loop:
```elixir
test "the host serves same-origin assets used by the root layout" do
  for path <- [
        "/assets/app.css",
        "/assets/app.js",
        "/phoenix/phoenix.js",
        "/phoenix_live_view/phoenix_live_view.js"
      ] do
    conn = get(build_conn(), path)
    assert conn.status == 200
    assert get_resp_header(conn, "content-type") != []
  end
end
```
Add `/admin/dev/fablebook/assets/css-#{Fablebook.Assets.current_hash(:css)}` and `.../js-#{Fablebook.Assets.current_hash(:js)}` to the list, and assert the catalog HTML contains both digest URLs (the tags come from `lib/fablebook/book_live.ex:462-472`).

**Keep green without change:** "scenario fact collections preserve zero, one, and many long rows" (line 431) reads `.operator-preview` / `.record-facts`, which stay in the host CSS.

---

### `hosts/operator/test/controls_copy_test.exs` (integration test, request-response)

**Analog:** itself, lines 108-114 and 184-209.

**Current hook read** (line 109):
```elixir
source = File.read!(Path.expand("../priv/static/assets/app.js", __DIR__))

assert source =~ "FablebookCopyScenario"
assert source =~ "window.navigator.clipboard.writeText(source)"
assert source =~ "this.el.addEventListener(\"click\", this.copyScenario)"
```
Point it at the shipped bundle: `Path.expand("../../../priv/static/fablebook.js", __DIR__)` (authored source `assets/js/fablebook.js`, copied byte-for-byte). The assertions still hold.

**Block-splitting pattern** (lines 133-135):
```elixir
hook = File.read!(Path.expand("../priv/static/assets/app.js", __DIR__))
[_, copy_hook] = String.split(hook, "FablebookCopyScenario:", parts: 2)
[copy_hook, _] = String.split(copy_hook, "\n    }\n  };", parts: 2)
```
The shipped bundle uses `const FablebookCopyScenario = {` (`assets/js/fablebook.js:111`), so split on `"const FablebookCopyScenario = {"` and close on the next `"\n  };"`. Read the shipped file once and pass it to both assertions.

**CSS read** (line 184): switch to the shipped `priv/static/fablebook.css`. Every assertion listed there (`.scenario-copy-action`, `.scenario-copy-source`, focus outline, `.scenario-attrs-empty p:last-child`) exists in the shipped stylesheet.

This file is not in `bin/verify_operator_host`, but it must stay green for local runs.

---

### `test/contract/host_asset_consumption_test.exs` (contract test, batch)

**Analog:** `test/contract/asset_drift_test.exs` — the closest role (reads repo files, asserts content, includes a negative control).

**Header + path pattern** (`asset_drift_test.exs:1-16`):
```elixir
defmodule Fablebook.Contract.AssetDriftTest do
  use ExUnit.Case, async: true

  @globs ["assets/css/*.css", "assets/js/*.js"]

  test "committed assets are byte-identical to their authored sources" do
    for authored <- authored_files() do
      committed = Path.join("priv/static", Path.basename(authored))

      assert File.regular?(committed),
             "#{committed} is missing; run bin/build_chrome_assets"

      assert File.read!(committed) == File.read!(authored),
             "#{committed} drifted from #{authored}; run bin/build_chrome_assets"
    end
  end
```

**Negative-control pattern** (`asset_drift_test.exs:18-27`):
```elixir
@tag :tmp_dir
test "the byte comparison detects a mutated copy", %{tmp_dir: dir} do
  authored = hd(authored_files())
  copy = Path.join(dir, Path.basename(authored))

  File.cp!(authored, copy)
  File.write!(copy, File.read!(authored) <> "\n/* mutated */\n")

  refute File.read!(copy) == File.read!(authored)
end
```

**Repo-file assertion pattern** (`ci_scripts_test.exs:4-5, 20-34`): absolute module attributes from `__DIR__` and `File.read!` at test time.
```elixir
@script Path.expand("../../bin/verify_ci_hosts", __DIR__)
@ci_yml Path.expand("../../.github/workflows/ci.yml", __DIR__)

ci = File.read!(@ci_yml)
assert count(ci, invocation) == 1, "expected exactly one #{invocation}"
```

**Target assertions (ASSET-07):**
- `@hosts` names the two files explicitly: `hosts/vanilla/assets/js/app.js`, `hosts/operator/priv/static/assets/app.js`.
- Vanilla contains `...(window.FablebookHooks || {})` and `hooks: {...colocatedHooks,`; operator contains `{...window.FablebookHooks}`.
- Neither file matches `const FablebookCanvas =`, `const FablebookCopyScenario =`, `const FablebookJourneySteps =`, `fablebookHooks = {`.
- Vanilla does not contain `announceCanvasState` or `pushEvent("fablebook_navigate"` (navigation interception must not reappear).
- Negative control: a private `divergences/2`-style helper that takes `(file_body, merge_line)` and returns a non-empty list for a seeded body containing a local hook copy. Assert it is non-empty (mirrors the tmp-dir mutated-copy test).
- Optional secondary assertion (research §Operator CSS removal): fail if `hosts/operator/priv/static/assets/app.css` still contains `.ui-catalog`, `.catalog-sidebar`, `.catalog-main`, `.canvas-shell` or `#book-canvas`; exclude `.empty-state`, `.unavailable-state`, `.text-link`.

`use ExUnit.Case, async: true` (all reads, no shared state).

---

### `test/contract/docs_drift_test.exs` (contract test, batch)

**Analog:** `test/fablebook/install_docs_test.exs` (document-to-host comparison) + `asset_drift_test.exs` (negative control).

**Document read pattern** (`install_docs_test.exs:4-5, 105`):
```elixir
@root Path.expand("../..", __DIR__)
@documents ["README.md", "usage-rules.md"]

defp read(relative), do: @root |> Path.join(relative) |> File.read!()
```

**Fence/citation rule to respect** (`install_docs_test.exs:6-19`): every `elixir` fence must cite a `hosts/vanilla/...` path and match it. Therefore the new "Shipped assets and hooks" section uses prose plus a **`javascript`** fence only. Do not add an uncited `elixir` fence.

**Target assertions (ASSET-09):**
- Both docs mention `assets/css-` and `assets/js-`.
- Both docs mention `window.FablebookHooks`; the documented merge line (whitespace-trimmed) equals the vanilla `app.js` merge line.
- Both docs name `canvas_pipeline`, `canvas_root_layout`, `csp_nonce_assign_key`; `lib/fablebook/router.ex` contains the same three schema keys (`@canvas_options_schema`, lines 30-34).
- `hosts/operator/lib/operator_host.ex` contains both asset route paths, `"asset_base"` and `"csp_nonce_assign_key"`; the vanilla router uses `fablebook` (the fence comparison itself stays in `install_docs_test.exs` — do not duplicate it).
- Neither root layout (`hosts/vanilla/lib/vanilla_web/components/layouts/root.html.heex`, `hosts/operator/lib/operator_host.ex` `OperatorHost.Layouts.root/1`) contains a Fablebook asset tag (`FablebookHooks`/`fablebook.css`/`fablebook.js`).
- Negative control: a helper returning divergences for a seeded doc/host pair; assert non-empty.

---

### `README.md` (docs, transform)

**Analog:** itself.

**Constraints to preserve** (`install_docs_test.exs:85-103`): the strings `reserves the name`, `unreleased`, `mix fablebook.bundle`, `__fablebook_book__/0`, and the headings `### Fablebook cannot be mounted in a prod build`, `## Mounting`, `## Install and authoring`. The router fence (lines 11-23) must stay byte-compatible with `hosts/vanilla/lib/vanilla_web/router.ex`.

**Stale line to fix** (line 118):
```
- Rendering a mounted page is `not-run` in CI: `dev_routes` is off in the test environment and there is no browser lane.
```
Replace with the e2e-lane statement (renders a mounted page on `hosts/vanilla` in the digest-pinned Playwright container; the operator host makes no browser claim).

**Add** a "Shipped assets and hooks" section after "Install and authoring", prose + one `javascript` fence:
```javascript
hooks: {...colocatedHooks, ...(window.FablebookHooks || {})},
```
Cover: `<mount>/assets/css-:digest` / `js-:digest` are emitted by Fablebook (do not add your own tag); the operator-style `{...window.FablebookHooks}` merge; the three real options; host-owned mobile `Browse`/`Attrs` and the parent Canvas status watcher.

---

### `usage-rules.md` (docs, transform)

**Analog:** itself.

**Stale line to replace** (line 5):
```
- Call `fablebook/2` only inside a Phoenix router, after `import Fablebook.Router`. It takes a path and a Book module, and no options.
```
Replace with the three options (`canvas_pipeline`, `canvas_root_layout`, `csp_nonce_assign_key`) and add:
```
- Merge `window.FablebookHooks` into your `LiveSocket` hooks; never copy the three hooks into your app.
```
Keep the release wording (`unreleased`, `reserves the name`) and the `mix fablebook.bundle` / `__fablebook_book__/0` lines that `install_docs_test` checks (lines 3, 10, 7).

---

### `docs/adr/0005-livedashboard-style-packaging.md` (decision record, transform)

**Analog:** itself.

**Stale option list** (line 15):
```
  - Options are validated by NimbleOptions: `on_mount`, `live_session_name`, `csp_nonce_assign_key`, `as`, `canvas_pipeline`, `canvas_root_layout`.
```
Amend to the three implemented options (`canvas_pipeline`, `canvas_root_layout`, `csp_nonce_assign_key`) and mark the others deferred. Keep the Chrome-assets bullets (lines 16-19) verbatim — they already record the delivery decision.

---

### `docs/adr/0020-host-apps-dogfood.md` (decision record, transform)

**Analog:** itself, Phase 24 amendment block (lines 34-48).

**Stale wording** (line 40-43 and the follow-up paragraph):
```
- **Copied hook.** `assets/js/app.js` carries the `FablebookCanvas` hook and `announceCanvasState`, copied from `hosts/operator` per ADR 0018's copy-paste rule rather than imported from a shipped asset.
...
**The install/DX follow-up.** The library emits `phx-hook="FablebookCanvas"` but ships no registration, so an adopter must copy the hook or run the installer. A shipped hook asset and installer wiring are a follow-up, not part of this phase.
```
Add a short dated Phase 26 amendment superseding both statements (Phase 25 shipped the bundle; Phase 26 consumes it; the host merges `window.FablebookHooks` and carries no copy). Wording correction only — no new ADR, no gate change.

---

## Shared Patterns

### Env-gated test wiring (`FABLEBOOK_E2E=1`)
**Source:** `hosts/vanilla/config/test.exs:5,10-21`; `hosts/vanilla/test/test_helper.exs:3-6`; `hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex:11-13`
**Apply to:** the new plug, the new logger, `config/test.exs`, `test_helper.exs`, and every browser test.
```elixir
e2e? = System.get_env("FABLEBOOK_E2E") == "1"

if e2e? do
  ...
end
```
The normal host suite stays Node-free; `bin/verify_e2e` sets `FABLEBOOK_E2E=1`.

### Browser wait primitives, never sleeps
**Source:** `hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs:59-75`
**Apply to:** every assertion in the new browser proof.
```elixir
case PlaywrightEx.Frame.wait_for_function(frame_id,
       expression: expression, is_function: true, timeout: 10_000) do
  {:ok, _} -> :ok
  {:error, error} -> flunk("...: #{inspect(error)}")
end
```
`flunk/1` with the Playwright error is the house style for a timed-out wait.

### Init scripts before navigation
**Source:** `canvas_browser_smoke_test.exs:49-57`; `canvas_browser_fidelity_test.exs:135-149`
**Apply to:** the message recorder, the error collector, and any DOM observer.
```elixir
PhoenixTest.Playwright.unwrap(conn, fn %{context_id: context_id} ->
  {:ok, _} = PlaywrightEx.BrowserContext.add_init_script(context_id,
    source: @message_recorder, timeout: 10_000)
end)
```
Both existing tests install init scripts on the **context**, before `visit`.

### File-drift contract test with a negative control
**Source:** `test/contract/asset_drift_test.exs:6-27`
**Apply to:** `host_asset_consumption_test.exs` and `docs_drift_test.exs`.
Every new contract test ships a seeded-failure assertion (tmp dir or pure helper) so the checker cannot silently pass. `use ExUnit.Case, async: true`; absolute paths from `__DIR__`.

### Digest URLs come from `Fablebook.Assets`
**Source:** `lib/fablebook/assets.ex:19-24`
**Apply to:** operator host tests, the browser proof's stylesheet-href assertion, and the docs.
```elixir
def url(kind, base) when kind in [:css, :js] and is_binary(base),
  do: base <> "/" <> asset_name(kind) <> "-" <> current_hash(kind)
```
Never hand-build `"/assets/css-" <> hash`.

### Shipped-global merge at `LiveSocket` construction
**Source:** `assets/js/fablebook.js:134-138` (producer), `hosts/vanilla/assets/js/app.js:105-109` and `hosts/operator/priv/static/assets/app.js:271-280` (consumers)
**Apply to:** both hosts, README, usage-rules, ADR 0019.
```javascript
window.FablebookHooks = { FablebookCanvas, FablebookCopyScenario, FablebookJourneySteps };
```
Hosts spread it; they never define the three objects.

## No Analog Found

| File | Role | Data Flow | Reason |
|------|------|-----------|--------|
| `hosts/vanilla/test/support/e2e_js_logger.ex` | test support (recorder) | event-driven | No custom `PlaywrightEx.JsLogger` exists in the repo; the nearest analog is the env-gated `browser_csp.ex` module shape plus the vendored default logger implementation in `hosts/vanilla/deps/`. Planner should follow the research §Code Examples shape and verify on the first hosted `e2e` run (Assumption A1/A2). |
| `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs` | browser E2E | event-driven | No test currently asserts computed styles in the **main** frame (existing ones read inside the iframe). The `js/2` + `wait_for_function` helpers transfer exactly; only the target document differs. Classified as exact for mechanics, novel for the target. |

## Metadata

**Analog search scope:** `hosts/vanilla/{assets,lib,config,test}`, `hosts/operator/{lib,priv,storybook,test}`, `test/contract`, `test/fablebook`, `assets/js`, `lib/fablebook`, `docs/adr`, repo root docs, `bin/`.
**Files scanned:** 27 (all named analogs above plus `bin/verify_e2e`, `bin/verify_operator_host`, the vanilla root layout, the vanilla Book/Story fixtures).
**Pattern extraction date:** 2026-12-20
**Tracked-source gate:** every analog path passed `git ls-files -- <path>`. `hosts/vanilla/deps/...` is named only as behavioural evidence for the `JsLogger` behaviour, never as a file to copy or edit.

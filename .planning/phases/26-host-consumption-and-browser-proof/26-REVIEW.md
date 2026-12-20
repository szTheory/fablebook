---
phase: 26-host-consumption-and-browser-proof
reviewed: 2026-12-20T00:00:00Z
depth: standard
files_reviewed: 27
files_reviewed_list:
  - README.md
  - assets/js/fablebook.js
  - bin/verify_operator_host
  - docs/adr/0005-livedashboard-style-packaging.md
  - docs/adr/0020-host-apps-dogfood.md
  - hosts/operator/lib/operator_host.ex
  - hosts/operator/priv/static/assets/app.css
  - hosts/operator/priv/static/assets/app.js
  - hosts/operator/storybook/operator_book.ex
  - hosts/operator/test/controls_copy_test.exs
  - hosts/operator/test/operator_host_test.exs
  - hosts/vanilla/assets/js/app.js
  - hosts/vanilla/config/test.exs
  - hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex
  - hosts/vanilla/lib/vanilla_web/router.ex
  - hosts/vanilla/test/support/e2e_js_logger.ex
  - hosts/vanilla/test/test_helper.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs
  - hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs
  - lib/fablebook/assets.ex
  - priv/static/fablebook.js
  - test/contract/docs_drift_test.exs
  - test/contract/host_asset_consumption_test.exs
  - usage-rules.md
findings:
  critical: 0
  warning: 4
  info: 4
  total: 8
  necessity: 0
status: issues_found
---

# Phase 26: Code Review Report

**Reviewed:** 2026-12-20
**Depth:** standard
**Files Reviewed:** 27
**Status:** issues_found

## Summary

The phase moves both hosts from local hook copies to the shipped `window.FablebookHooks` global, serves the digest-addressed assets from both hosts, and adds the browser proof plus the contract guards. I read every listed file, traced the shipped hooks into `Fablebook.BookLive`, and checked the called modules (`Fablebook.Assets`, `Fablebook.Router`, `Plug.CSRFProtection`, `Phoenix.CodeReloader`, `Phoenix.LiveView.Route`, `PlaywrightEx`). The core mechanics are sound: the authored and shipped JS/CSS are byte-identical (`diff` clean), the CSRF skip for the public JS bundle is effective (the `register_before_send` check runs after the route handler sets the private flag), the operator's CSP nonce is assigned once and read by the session MFA, and the digest routes 404 on a mismatch.

No Critical findings. Four Warnings: one browser test races the unsigned→signed canvas reload, the operator's dev code reloader registers a new `after_compiler` callback on every request, the vanilla host splits the catalog and workbench routes across two `live_session`s (downgrading the primary `patch` navigation to a remount), and the new operator asset test never asserts that the CSP header nonce matches the nonce on the emitted tags. Four Info items cover guard weaknesses and duplication.

Necessity review: no necessity findings. Every guard inspected defends a state that can occur in this stack (the `window.parent === window` branch for direct canvas loads, the clipboard/string checks for the disabled copy button, the same-origin `message` origin/source checks, and the digest 404 path).

## Warnings

### WR-01: Browser fidelity test races the unsigned→signed canvas reload

**File:** `hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs:48`
**Issue:** The first test calls `assert_canvas_ready/1`, which accepts *any* `fablebook:canvas` `ready` message (`:151-167`). The workbench dead-renders the canvas unsigned, then re-signs the `src` on connect and the iframe reloads once. The other four browser modules explicitly wait for the signed document (`doc.location.search.includes("fbt=")` plus a message whose source URL carries `fbt=`) to avoid this race; this test does not, so `within/3` and the subsequent `js/2` calls can run while the frame is navigating, producing intermittent "frame detached"/stale-document failures. This is the same class of race the inline comments in `canvas_browser_navigation_test.exs:67-70` warn about.
**Fix:** Wait for the signed ready before interacting, exactly like the sibling tests:
```elixir
assert_canvas_ready_signed(conn)
```
(rename the local `assert_canvas_ready/1` helper or inline the signed check used at `:172-194`).

### WR-02: Operator dev reloader registers a new compiler callback on every request

**File:** `hosts/operator/lib/operator_host.ex:202-210` (with `prepare/2` at `:166-199`)
**Issue:** `Phoenix.CodeReloader.call/2` invokes the configured reloader on **every** request (`deps/phoenix/lib/phoenix/code_reloader.ex:113`), and `reload/2` calls `prepare/2`, which calls `Mix.Task.Compiler.after_compiler/2`. `after_compiler` prepends to a list (`Mix.ProjectStack.prepend_after_compiler/2`), so callbacks accumulate without bound over a dev session; each `:elixir` callback also registers an `:app` callback and each `:app` callback a `:fablebook` callback when it runs. The result is duplicated `finish_reload/6` work and duplicate `{:fablebook_catalog_reloaded, ...}` broadcasts, plus stale `before` snapshots captured at registration time. This predates Phase 26, but it is in a listed file and is a real robustness defect.
**Fix:** Register the compiler callbacks once (e.g., from `OperatorHost.Application.start/2` or behind a one-time `:persistent_term`/process-dictionary guard is forbidden here, so use an application-start hook or a module attribute initialized once) and have `reload/2` only snapshot membership before delegating to `Phoenix.CodeReloader.reload/2`.

### WR-03: Vanilla catalog and workbench routes live in different `live_session`s

**File:** `hosts/vanilla/lib/vanilla_web/router.ex:46-54`
**Issue:** The macro's catalog route is created in `:fablebook_catalog` (`lib/fablebook/router.ex:89-105`), while the host hand-wires `book`/`journey`/`screen`/`unavailable` in `:vanilla_workbench`. The catalog's sidebar uses `<.link patch={...}>` (`lib/fablebook/book_live.ex:481-489, 519-527, 746-753`). A `live_patch` whose target belongs to a different `live_session` is treated as external (`Phoenix.LiveView.Route.live_link_info!/3` returns `{:external, uri}`), so the channel replies `link_redirect: true` and the client calls `replaceMain/4` (`deps/phoenix_live_view/assets/js/phoenix_live_view/view.ts:2695-2699`, `live_socket.ts:927-967`). Every sidebar click therefore remounts `BookLive` (fresh catalog load, fresh canvas iframe) instead of patching, which differs from the operator host where all routes share `:operator_book` and patch normally. The canonical example in the README inherits this behavior.
**Fix:** Let the catalog and the host's workbench routes share one session. The cleanest route is to add a `session:` option (or a `catalog_session` override) to `Fablebook.Router.fablebook/3` so the host can pass `{VanillaWeb.Book.JourneyPreview, :session, []}` for the catalog route; failing that, document that a hand-wired host must not rely on `patch` links from the catalog.

### WR-04: Operator asset test never checks the header nonce matches the tag nonce

**File:** `hosts/operator/test/operator_host_test.exs:769-789`
**Issue:** The new test proves the two digest routes return 200 and that the catalog HTML contains their URLs, but it never reads the `content-security-policy` header and compares its `nonce-...` value to the `nonce` attribute on the emitted `<link>`/`<script>`. T-26-06 (`26-SECURITY.md:39`) is marked closed on code inspection only, and the operator has no browser lane, so a regression in the session key wiring (e.g., `JourneyPreview.session/1` reading a different assign) would pass every current test while breaking the operator's strict CSP at runtime.
**Fix:** Fetch the catalog once and assert both from the same conn:
```elixir
conn = get(build_conn(), @root)
body = html_response(conn, 200)
[header] = get_resp_header(conn, "content-security-policy")
[_, nonce] = Regex.run(~r/'nonce-([^']+)'/, header)
assert body =~ ~s(nonce="#{nonce}")
```

## Info

### IN-01: Docs drift merge guard passes when the merge fence is absent

**File:** `test/contract/docs_drift_test.exs:106-111`
**Issue:** `merge_documented?/2` returns `true` when `documented_merge_line/1` returns `nil`, so a document that keeps the string `window.FablebookHooks` elsewhere but drops the ```javascript merge snippet passes the drift check. The first test only requires the substring, not the fence.
**Fix:** For `README.md`, assert `documented_merge_line/1` is non-nil before comparing, or treat a missing fence as a divergence when the document is expected to carry the snippet.

### IN-02: Canvas message recorder duplicated verbatim across five test modules

**File:** `hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs:16-26` (also `canvas_browser_fidelity_test.exs:30-40`, `canvas_browser_navigation_test.exs:16-26`, `canvas_browser_reload_test.exs:38-48`, `host_consumption_browser_test.exs:20-35`)
**Issue:** The `@message_recorder` init-script string is copied verbatim in five modules. A change to the recorded shape (e.g., another field) must be made five times, and the copies have already drifted slightly (`|| data.search || ""` in four, `|| ""` in the new host-consumption test).
**Fix:** Move the script into a shared test-support module (e.g., `VanillaWeb.E2e.InitScripts`) and reference it from each test.

### IN-03: Test-only `secret_key_base` is committed

**File:** `hosts/vanilla/config/test.exs:9`
**Issue:** A fixed `secret_key_base` is checked into git. It is the standard `phx.new` test-config pattern and the E2E server binds to `127.0.0.1`, so this is not a production credential; but it is a hardcoded key and the test server can be reached by any local process. Flagging for awareness rather than as a blocker.
**Fix:** Either leave it (documented test-only value) or generate it at test start from `System.get_env/1` with a fixed fallback.

### IN-04: Side-effect guard misses multi-alias syntax

**File:** `hosts/operator/test/controls_copy_test.exs:236-260`
**Issue:** `alias_map/1` handles `alias Foo` and `alias Foo, as: Bar` but not `alias Fablebook.{Controls.Cast, Error}` (used by `lib/fablebook/controls/draft_scenario.ex:4`). Today the unresolved names are not forbidden modules, so the guard still passes, but a future `alias SomeApp.{File, Repo}` in the copy path would be a false negative for the "no file/persistence/network calls" guard.
**Fix:** Add a clause for the multi-alias AST (`{:alias, _, [{{:., _, [{:__aliases__, _, prefix}, :{}]}, _, aliases}]}`) and map each expanded alias, or assert on the fully-qualified module names only.

---

_Reviewed: 2026-12-20_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_

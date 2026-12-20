---
phase: 24-canvas-browser-proofs-and-e2e-lane
reviewed: 2026-12-19T00:00:00Z
depth: standard
files_reviewed: 22
files_reviewed_list:
  - .github/workflows/ci.yml
  - README.md
  - bin/verify_e2e
  - docs/adr/0020-host-apps-dogfood.md
  - hosts/vanilla/README.md
  - hosts/vanilla/assets/js/app.js
  - hosts/vanilla/config/test.exs
  - hosts/vanilla/lib/vanilla_web/components/layouts/root.html.heex
  - hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex
  - hosts/vanilla/lib/vanilla_web/router.ex
  - hosts/vanilla/mix.exs
  - hosts/vanilla/mix.lock
  - hosts/vanilla/test/support/adversarial/probe.ex
  - hosts/vanilla/test/test_helper.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_csp_test.exs
  - lib/fablebook/book_live.ex
  - test/fablebook/book_live_csp_nonce_test.exs
findings:
  critical: 1
  warning: 3
  info: 11
  total: 15
status: issues_found
---

# Phase 24: Code Review Report

**Reviewed:** 2026-12-19
**Depth:** standard
**Files Reviewed:** 22
**Status:** issues_found

## Summary

Phase 24 adds the real-browser canvas proofs on `hosts/vanilla`, a test-only nonce CSP plug, a copy of the `FablebookCanvas` hook, the `fablebook_navigate` server clause, and one digest-pinned `e2e` CI job driven by `bin/verify_e2e`.

What holds up after tracing the code:

- **Nonce generation and header replacement are sound.** `Base.url_encode64(:crypto.strong_rand_bytes(18), padding: false)` is 144 bits of CSPRNG; `put_resp_header/3` replaces (not appends) Phoenix's stock header; `assign_new(:csp_nonce, ...)` correctly adopts `conn.assigns.csp_nonce` through LiveView's `private.assign_new` mechanism (verified against `deps/phoenix_live_view/lib/phoenix_live_view/utils.ex:70-84` and `static.ex:144`), and the `nil` attribute is omitted by `Phoenix.HTML` (`deps/phoenix_html/lib/phoenix_html.ex:213`), so gate-off pages do not render an empty `nonce`.
- **The e2e lane fails closed.** `mix test --only browser` exits non-zero when no tests run (verified in `mix/tasks/test.ex` line 730: `excluded == total and Keyword.has_key?(opts, :only) -> nothing_executed`), so the `@moduletag browser: :chromium` value tag still matches `--only browser` and an empty run cannot pass. A supervisor/browser start failure raises in `test_helper.exs` or the case setup, so `bin/verify_e2e` cannot exit 0 on a browser-start failure.
- **CI shape is clean.** `ci.yml` is 239 lines (cap 250), the `e2e` image is digest-pinned, the job has `timeout-minutes: 20`, `cache: 'false'` correctly disables the composite action's cache (`if: inputs.cache == 'true'`), and there is no `continue-on-error`, `|| true`, `set +e`, or `if: false`. `e2e` is in `ci-gate.needs` and the gate script requires `success`.
- **The navigation path is bounded.** `handle_event("fablebook_navigate", ...)` only logs; `CanvasLog.navigation/2` clips the name to 256 bytes and `String.byte_slice/3` backs off codepoint boundaries, so a long path cannot grow the stored log. No `eval`, no atoms from input, no `bypass_csp`, no PII or absolute home paths, and no `test/contract/**` edit.

The defects that remain are concentrated in the new click/submit interceptor (one real interaction break plus an accuracy gap) and in how the browser tests decide the signed canvas is ready (a reload race that can flake the navigation, containment, fidelity and reload proofs). One documentation defect makes the primary install snippet non-copyable for adopters.

## Critical Issues

### CR-01: Same-page fragment links (and query-bearing links) are swallowed by the canvas interceptor

**File:** `hosts/vanilla/assets/js/app.js:51-63` (decision at lines 56-61)
**Category:** bug

**Issue:** The anchor branch treats every same-origin `http(s)` link as a page navigation. For `<a href="#section">`, `new URL(anchor.href, document.baseURI)` resolves to the current document with a fragment, so `url.protocol`/`url.origin` pass and the code calls `event.preventDefault()` and pushes `{path: url.pathname}`. The in-page scroll/tab/skip-link is prevented and the workbench log records a bogus `Would navigate to <current path>`. The same branch drops the query string: a link to `/current?tab=2` is logged as `/current`, so two distinct destinations collapse to one and the recorded intent is wrong.

**Failure scenario:** A scenario renders `<a href="#details">Details</a>` (table of contents, skip link, `:target`-based tabs). In the canvas the click does nothing and `#workbench-event-log` shows `Would navigate to /dev/fablebook/canvas/...`. The preview no longer matches the real app, which is exactly the fidelity property the phase is proving.

**Fix:** Let the browser handle links that stay in the same document, and log the full intent for real navigations:

```js
const url = new URL(anchor.href, document.baseURI)
if (url.protocol !== "http:" && url.protocol !== "https:") return
if (url.origin !== window.location.origin) return

const current = new URL(window.location.href)
if (url.pathname === current.pathname && url.search === current.search) return

event.preventDefault()
this.pushEvent("fablebook_navigate", {path: url.pathname + url.search})
```

Add a regression case to `canvas_browser_navigation_test.exs` with `href="#section"` (assert the log is unchanged and the fragment is applied) and with `href="?tab=2"` (assert the logged path keeps the query).

## Warnings

### WR-01: The signed-ready check can be satisfied by the unsigned document, so browser tests can race the iframe reload

**File:** `hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs:30-42, 174-196`; `hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs:16-28, 73-95`; `hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs:16-28, 204-219`; `hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs:38-50, 90-105`

**Issue:** The recorder captures `search` by reading `event.source.location.search` at receive time. `event.source` is a live `WindowProxy`, so after the iframe navigates from the unsigned dead-render URL to the token-signed URL, an earlier unsigned `ready` message is recorded with the *signed* search. `assert_canvas_ready_signed` therefore can pass while the signed document's hook has not mounted/connected. Additionally `canvas_browser_smoke_test.exs:59-75` and the first fidelity test (`canvas_browser_fidelity_test.exs:153-169`) accept any `ready` message, not the signed one.

**Failure scenario:** The workbench re-signs the iframe `src` immediately after the unsigned document posts `ready`; the recorder reads the new signed location, `assert_canvas_ready_signed` passes, and the test clicks `#canvas-link` before the signed LiveView connects. The click is not intercepted (the hook is not mounted), the iframe navigates to `/somewhere`, and `wait_for_event_log(conn, "Would navigate to /somewhere")` times out — a flaky red, not a false green, but a red all the same. The smoke test and the first fidelity test can similarly interact with a document that is about to be replaced.

**Fix:** Capture the URL at post time in the message payload rather than reading the live source window:

```js
// app.js announceCanvasState
window.parent.postMessage(
  {type: "fablebook:canvas", state, screen, search: window.location.search},
  window.location.origin
)
```

Then assert on `message.search` (the string captured when the message was posted) in `assert_canvas_ready_signed`, and use that helper in the smoke and first fidelity tests as well. This also removes the need for the `try/catch` around `event.source.location`.

### WR-02: The README's primary mount snippet names a fixture-only pipeline, so an adopter copy fails to compile

**File:** `README.md:7-23` (line 19)

**Issue:** The "Mount Fablebook inside the `dev_routes` block…" example is the install snippet, but it now reads `fablebook "/fablebook", MyAppWeb.Storybook, canvas_pipeline: :browser_csp`. `:browser_csp` is defined only in `hosts/vanilla/lib/vanilla_web/router.ex`. An adopter who copies the block without defining `pipeline :browser_csp` makes Phoenix treat the atom `:browser_csp` as a function plug: the router emits a call to an undefined `browser_csp/2` (a warning, or a hard failure under `--warnings-as-errors`) and the canvas route raises at request time. The prose calls the option optional and vanilla-specific, but the code block is what people copy.

**Failure scenario:** A new adopter follows "Mounting", pastes the fence, runs `mix phx.server`, opens the catalog, and gets an `UndefinedFunctionError` from `browser_csp/2` (or a `--warnings-as-errors` build failure) rather than a working catalog.

**Fix:** Because the install-docs contract (`test/fablebook/install_docs_test.exs`) requires every fence to be a faithful excerpt of a cited host file, a generic line without the option cannot be shown against the current host router. Keep the faithful fence but put an explicit "copy this without `canvas_pipeline` unless you define that pipeline" warning immediately above it, and consider a minimal example host file that the generic fence can cite. The prose-only mention is too easy to miss.

### WR-03: The form submit interceptor ignores the submitter's `formaction` and logs the wrong destination

**File:** `hosts/vanilla/assets/js/app.js:65-75` (line 69)

**Issue:** `form.action` is the form's action, but a submit button can override it with `formaction`. The interceptor prevents the submit and logs the form's action, so the recorded "would navigate" intent names the wrong path and the real destination is lost.

**Failure scenario:** A scenario renders a form with a default action and a "Save and preview" button carrying `formaction="/preview"`. The log says `Would navigate to /save` instead of `/preview`, so the preview's navigation evidence is wrong.

**Fix:** Read the submitter:

```js
const action = event.submitter && event.submitter.formAction
  ? event.submitter.formAction
  : form.action
const url = new URL(action, document.baseURI)
```

## Info

### IN-01: `form.action || window.location.href` is unreachable

**File:** `hosts/vanilla/assets/js/app.js:69`
`form` is non-null only when `target.closest("form[action]")` matched, so the `action` attribute is present and `form.action` is always a non-empty resolved URL. Drop the fallback (or derive the action from the submitter as in WR-03).

### IN-02: `csp_nonce` is hardcoded and is dead-render-only

**File:** `lib/fablebook/book_live.ex:1092`
`assign_new(:csp_nonce, fn -> nil end)` hardcodes the assign key, while ADR 0005 and SEC-03 name `csp_nonce_assign_key` as the option. More importantly, on the connected mount `private.assign_new` is dropped, so the assign becomes `nil`; it works today only because the root layout is rendered in the dead render and the canvas template never reads `@csp_nonce`. If a future LiveView template uses it, the nonce disappears after connect. When SEC-03 lands, route the key through the documented option and keep the nonce out of connected-render templates.

### IN-03: The CSP gate is a runtime environment check, not a compile-time/config gate

**File:** `hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex:12`
`System.get_env("FABLEBOOK_E2E") == "1"` is evaluated per request. Today the canvas routes are compile-time dev-only (`Application.compile_env(:vanilla, :dev_routes)`), so a leaked env var cannot expose the policy in a prod build; the risk is a copied plug/pipeline, which would then be gated by a leaked env var instead of by config. Prefer a config flag set in `config/test.exs` (e.g. `Application.get_env(:vanilla, :e2e, false)`) or a `Mix.env()` guard in the fixture, so accidental production enablement is impossible by construction.

### IN-04: `set -e` is disabled inside `run_mix` and the npm subshell because both are invoked in `||` lists

**File:** `bin/verify_e2e:22-33`
Bash ignores `set -e` inside a function invoked as `run_mix ... || fail`, so a failed `cd -- "$host_dir"` would continue and run `mix` in the caller's directory (the `[[ -d "$host_dir" ]]` check makes this unlikely). The npm subshell has no equivalent guard for `hosts/vanilla/assets`; a missing `assets/` would run `npm install` in `hosts/vanilla` and only fail later in the `assets_dir` validation. Add `cd -- "$dir" || exit 1` inside both subshells.

### IN-05: The reload test can observe zero src changes and still pass

**File:** `hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs:16-36, 59-67`
`MutationObserver` batches the iframe's `addedNodes` with the later `src` attribute mutation, and `record/1` reads `getAttribute("src")` at callback time, so the unsigned initial src can be missed and `first` can be `[signed]`. `assert length(first) <= 2` then passes without ever observing the expected unsigned→signed change. Assert `length(first) == 2`, that `first` contains no `fbt=`, and that `List.last(first)` does — or record the src at node-add time by reading it synchronously in a `childList` handler.

### IN-06: The default scenario under test depends on catalog discovery order

**File:** `hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs:44-55`; `hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs:30-48`
Both tests visit `/dev/fablebook` and assume the default scenario is `browser_proofs`. That holds because `story_modules: :discover` sorts `VanillaWeb.Storybook.Adversarial` before `Header`/`Icon`; a new story module sorting earlier changes the default and breaks the proof. Visit the explicit `canvas/vanilla/<story>/<scenario>` URL, or assert the selected scenario against the catalog before interacting.

### IN-07: The e2e job re-downloads its toolchain and npm package on every run

**File:** `.github/workflows/ci.yml:189-197`; `bin/verify_e2e:30-38`
`cache: 'false'`, `apt-get update && install`, `npm install playwright@1.64.1`, `tailwind.install`/`esbuild.install` and `assets.build` all repeat per run. The job is 133 s and off the critical path, so this is not urgent, but the host `_build/vanilla`, the tailwind/esbuild binaries and `assets/node_modules` are stable across runs and could be cached without weakening any gate. (Recorded here because the owner asked for CI bottlenecks and low-hanging fruit.)

### IN-08: The client sends an unbounded `path` before the server clips it

**File:** `hosts/vanilla/assets/js/app.js:61, 74`
`CanvasLog.navigation/2` clips the stored name to 256 bytes, so the log itself is bounded. The `pushEvent` payload is not clipped client-side, so a pathological same-origin `href` sends an unbounded frame. Clipping in the hook (`url.pathname.slice(0, 256)`) keeps the wire payload bounded too.

### IN-09: The library emits `phx-hook="FablebookCanvas"` but ships no registration

**File:** `lib/fablebook/book_live.ex:942`; `hosts/vanilla/assets/js/app.js:38-89`
The ready announcement and navigation absorption live only in the vanilla host's copied hook. An adopter gets an undefined-hook warning and none of this phase's behavior until they copy the hook or the installer wires it. ADR 0020's amendment records this as a follow-up, so this is a known gap rather than a regression, but it means the phase's product behavior is not yet a library behavior.

### IN-10: `canvas_csp_test` mutates process-global environment

**File:** `hosts/vanilla/test/vanilla_web/canvas_csp_test.exs:13-23`
`System.put_env/delete_env` is safe today because `VanillaWeb.ConnCase` is `async: false`, but the test would race any other canvas-rendering test if the module were made async. Prefer an application-config flag (see IN-03) or make `async: false` explicit with a comment.

### IN-11: The smoke test's click proves only that an element was clicked

**File:** `hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs:43-46`
`click(conn, "#canvas-screen", "probe ok")` clicks a `div`; nothing observes an effect, so the proof is "a click was dispatched", which the module doc already says. The navigation and containment tests carry the real interaction proofs; consider asserting one observable (e.g. the hook's `ready` message) in the smoke test so it cannot pass on a canvas whose hook never mounted.

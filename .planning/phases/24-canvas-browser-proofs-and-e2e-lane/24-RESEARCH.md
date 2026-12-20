# Phase 24: Canvas browser proofs and e2e lane - Research

**Researched:** 2026-12-19
**Domain:** Phoenix LiveView host testing with `phoenix_test_playwright`, nonce CSP, Playwright iframe interaction, GitHub Actions container jobs
**Confidence:** HIGH on the runner API, the host wiring, the CSP mechanics and the CI contracts; MEDIUM on two hosted-only facts (`setup-beam` inside the container job, and the image's preinstalled browser revision matching the npm package)

## Summary

Phase 23 fixed the runner (`phoenix_test_playwright == 0.19.0`, npm Playwright 1.64.1, the pinned Playwright container) and proved three containment-relevant spike criteria locally. Phase 24 turns that into product proofs on `hosts/vanilla` and one hosted `e2e` job. This research resolves the implementation-level unknowns the planner needs: the exact API surface of the pinned runner, the exact host wiring, a concrete fixture design, and the traps that would otherwise cost a red hosted run.

Three findings change how the plans should be written. First, `phoenix_test_playwright` 0.19.0 exposes everything needed — context-level init scripts (`BrowserContext.add_init_script(source:)` via `unwrap/2`), main-frame `evaluate`, `Frame.wait_for_function`, a second page via `BrowserContext.new_page`, and documented iframe entry via `within(conn, "iframe#book-canvas >> internal:control=enter-frame", fun)` — but `evaluate` always runs in the **main frame**, so reading the canvas document requires `iframe.contentDocument` from the parent (the Phase 23 spike proved that reachable). Second, `assert_has/refute_has` in this driver append `visible=true`, so the hidden `#workbench-event-log` and `#canvas-event-log` must be read with `evaluate`, never `assert_has`. Third, and load-bearing for the nonce CSP: **`conn.assigns[:csp_nonce]` does not reach the root layout by itself.** LiveView stores the conn assigns for lazy `assign_new/3` lookup (`phoenix_live_view/static.ex:144`), and `assign_new/3` only copies a value when the LiveView calls it (`utils.ex:46-68`); `BookLive.mount/3` never does. A plug that assigns the nonce therefore leaves the inline theme script without one, and the clean canvas raises a `script-src` violation. The cheapest correction is one library line: `assign_new(socket, :csp_nonce, fn -> nil end)` in `BookLive.assign_defaults/2`, which adopts the host's nonce on the dead render and nil elsewhere (the root layout is not re-rendered on connect). The fallback, if a library change is rejected, is to move the theme bootstrap to an external non-deferred `<script src>` (the operator host's pattern: a nonce in the header and no inline scripts).

**Primary recommendation:** Build one `bin/verify_e2e` script (mode 100755) and one `e2e` job of 17 lines; write three `:browser` test modules that use context-level init scripts for the CSP collector, the hook postMessage recorder and the iframe `src` MutationObserver, and read every hidden/cross-document value through `evaluate` rather than `assert_has`.

## User Constraints (from CONTEXT.md)

<user_constraints>

### Locked Decisions

#### E2E lane
- One `e2e` job in `.github/workflows/ci.yml`, `runs-on: ubuntu-24.04`, `timeout-minutes: 20` (the image pull and host build are unmeasured; a 15-minute cap is too tight for a first hosted run) — **Reversibility:** costly — changing the lane shape later means re-pinning the image, re-measuring the critical path and re-running the hosted receipt.
- `container.image` is the digest-only reference `mcr.microsoft.com/playwright@sha256:2f05f8a734509a7b3f26a912639488ee08f58a7b292d14d62271bcff9038768f`, with the tag in a comment; the full tag-plus-digest reference is 127 characters and `ci_shape_test` caps lines at 120. Re-confirm the digest before pinning.
- The job body is checkout, `./.github/actions/setup`, then one `bin/verify_e2e` script. No new `.github/` file; the script lives in `bin/`.
- Append `e2e` to `ci-gate.needs`. The contract derives the expected needs set from every non-schedule job, so this edit needs no contract-test change.
- The pinned image has no `make`/`gcc`. Add a `build-essential` install step (the image runs as root, so no `sudo`) so `lazy_html` can build if the precompiled download misses; give the job its own cache key or disable the `_build` restore, because a container workspace path differs from the host runner's.
- `bin/verify_e2e` is mode 100755, `set -euo pipefail`, unsets `MIX_EXS`/`MIX_LOCKFILE`/`MIX_DEPS_PATH`/`MIX_BUILD_PATH`/`FABLEBOOK_FLOOR`, and runs from `hosts/vanilla`: `mix deps.get --check-locked`, `mix assets.setup`, `mix assets.build`, npm `playwright@1.64.1` into `assets/node_modules`, then `mix test --only browser --warnings-as-errors`. A missing `node`, missing browser executable or failed compile exits non-zero and prints `::error::`.
- `hosts/vanilla/config/runtime.exs` overrides the endpoint port from `PORT` unconditionally, so `bin/verify_e2e` exports a fixed `PORT` and builds `:phoenix_test, :base_url` from it.

#### Test harness
- `{:phoenix_test_playwright, "== 0.19.0", only: :test, runtime: false}` is added to `hosts/vanilla/mix.exs` only, with the resulting `hosts/vanilla/mix.lock` update. The root `mix.exs`, `mix.lock`, `mix.floor.lock` and the dependency budget stay untouched.
- Browser tests carry `@moduletag :browser`. `hosts/vanilla/test/test_helper.exs` starts `ExUnit.start(exclude: [:browser])` and starts `PhoenixTest.Playwright.Supervisor` plus sets `:phoenix_test, :base_url` only when `FABLEBOOK_E2E=1`. `config/test.exs` sets `server:` from the same variable.
- This exclusion is load-bearing: `bin/verify_vanilla_host` runs the whole host suite from core partition 2, and would otherwise launch a browser with no Node.
- `mix hex.audit` in `bin/verify_vanilla_host` now scans the new test-only lock entries; the phase must show it green.

#### Nonce CSP on vanilla
- Add a `:browser_csp` pipeline and pass `canvas_pipeline: :browser_csp` on the single existing `fablebook "/fablebook", VanillaWeb.Storybook` mount line, using the macro's real `canvas_pipeline` option. The plug is a runtime no-op unless `FABLEBOOK_E2E=1`, so the dev host and the normal host suite keep Phoenix's stock CSP.
- The plug must `assign(conn, :csp_nonce, nonce)`; the operator precedent generates a nonce but never assigns it, so copying it alone leaves the layout without a nonce. The directive set keeps `frame-ancestors 'self'` and `base-uri 'self'`, allows the LiveView socket via `connect-src`, and carries `script-src`/`style-src` with the nonce. The inline theme script in `root.html.heex` carries `nonce={assigns[:csp_nonce]}`.
- The mount line keeps the `fablebook "/fablebook", VanillaWeb.Storybook` prefix so `canvas_containment_pins_test.exs` still matches one mount and no canvas route. Do not wrap the mount in a compile-time `if`; that would make the pin count two.
- `README.md` quotes the router block and `test/fablebook/install_docs_test.exs` requires the fence to match the real file, so the README fence and its prose change in the same PR as the router. `hosts/vanilla/README.md`'s hand-wired diff list gains the new plug, pipeline, nonce, hook and test config.
- ADR 0020 calls vanilla "literal `phx.new` output"; this test-only wiring needs a dated amendment section recording it. The amendment records a fixture deviation, not a lowered gate.

#### Hook and status
- Copy `FablebookCanvas` and `announceCanvasState` from the operator host into `hosts/vanilla/assets/js/app.js`, merged into the existing hooks object. This is ADR 0018 copy-paste; a library-shipped hook asset is a later installer/DX change.
- FIDEL-06's hook-mount evidence is the real `fablebook:canvas` ready `postMessage` recorded by a page-level init script, not a test-only DOM attribute. Do not port the operator's full parent status protocol; the vanilla workbench has no `#canvas-status` consumer, and leaving it absent is a known vanilla gap, not a regression.
- The library emits `phx-hook="FablebookCanvas"` but ships no registration, so an adopter must copy it or run the installer. Record this as an install/DX follow-up; do not build the installer wiring in this phase.

#### Navigation interception (new product behavior)
- FIDEL-05 requires the canvas to absorb a plain link click and a form submit. Today nothing intercepts them, so the honest verdict without this change is `fail`. The hook gains a capture-phase listener on its own element for same-origin anchors and forms, calling `preventDefault()` and `pushEvent("fablebook_navigate", %{path: ...})`.
- The listener excludes `phx-click`, `phx-submit`, `data-phx-link`, `download`, `target`, modifier-key clicks and non-http(s) schemes, so LiveView's own bindings are untouched and nothing is double-logged.
- The listener attaches in `mounted/0` and is removed in `destroyed/0`; it must not leak on canvas re-render.
- The server clause goes immediately before the canvas catch-all at `lib/fablebook/book_live.ex:211`; anywhere later is unreachable and logs `Event recorded: fablebook_navigate` instead of `Would navigate to /x`. It calls the existing `CanvasLog.navigation/2`.
- A test-only navigation Scenario supplies a same-origin `<a href>` and a `<form action>`; none exists today.

#### Isolation and reload proofs
- FIDEL-04 needs a test-only mutating Scenario. Under the nonce CSP an inline `<style>` is blocked, so mutation uses a host class with a distinctive computed style plus the existing `Counter` DOM mutation. The failing Scenario reuses the existing `raises` fixture.
- The "sibling canvas" is a second page opened at another canvas URL, because the workbench renders one canvas iframe and the vanilla book configures no journey previews.
- Row 8 ("one-reload observation") is proved by a page-level `MutationObserver` on `iframe#book-canvas[src]`: at most one change after the initial render, then stable.

#### Fidelity evidence
- FIDEL-03 asserts the CSP response shape, a parsed `app.css` stylesheet, a known utility's computed style (`text-lg`/`font-semibold` on the Header `h1`), and the host's configured sans stack on the iframe body.
- Vanilla ships no `@font-face` and no font file. Asserting the host's configured stack is the honest "fonts applied" proof on vanilla; a font-file proof belongs to `hosts/operator` and is recorded `not-run` on vanilla with that reason. Do not claim a font-file pass.
- The `securitypolicyviolation` collector is a page-level init script installed before navigation, reading the iframe's own `contentWindow` array. A positive control injects a nonce-less inline script and asserts a violation, proving the listener observes the CSP rather than an empty array. `bypass_csp` is never set.

#### Ledger
- The ledger is `24-VERIFICATION.md`, following the phase-ledger convention. The v0.16 audit is historical and is not rewritten; the v0.17 milestone audit and the PR description cross-reference it.
- Rows 1, 2, 3, 4 and 8 are `pass` only with the hosted e2e run link; row 3 is `fail` if interception does not land; rows 5 (panel styling) and 6 (visible event log) stay `not-run` as out of scope per roadmap criterion 5. Row 7 (`bin/verify_operator_host` run locally) is `pass` annotated "hosted core partition 3; local superseded", because the check now runs hosted and FIDEL-08 accepts a hosted link.
- A file inside the PR cannot cite its own final-head run: cite the code-head e2e run and put the final-head link in the PR description.

#### Flakiness and honesty
- Forbidden: `Process.sleep`, fixed `setTimeout` waits, `async: true`, screenshot diffs, text-only selectors where an id exists. Use `wait_for_function`/`wait_for_selector` and product ready signals.
- A check that did not run is `not-run`, never `pass`. A red `e2e` job fails `ci-gate`; `continue-on-error`, `|| true` and `if: false` are contract-forbidden.

#### Decided autonomously
- [CI] Q: "Shard the e2e job?" → Selected: "No; one job" — a matrix would duplicate the image pull and host compile for four proofs
- [CI] Q: "Cache node_modules?" → Selected: "No; one exact package install is seconds and a cache adds stale-version risk" — removing a cache is local and cheap
- [CI] Q: "Which ExUnit tag?" → Selected: ":browser with --only browser" — the tag name is internal and reversible
- [CI] Q: "Where does the e2e script live?" → Selected: "bin/verify_e2e" — `ci_shape_test` forbids a new `.github/` file and the line budget is tight
- [Harness] Q: "Separate MIX_ENV for e2e?" → Selected: "No; FABLEBOOK_E2E=1 gates the test env" — a new env would need its own config and dep resolution
- [Hook] Q: "Test-only mount attribute or real postMessage?" → Selected: "Real postMessage via init script" — a test-only attribute proves nothing about the product
- [Ledger] Q: "New milestone-level ledger file or the phase verification file?" → Selected: "24-VERIFICATION.md" — follows the phase-ledger convention and archives with the phase

### Claude's Discretion
- Exact assertion wording, selector choices and the order of the four browser proof modules.
- Whether the mutating Scenario lives in `storybook/` or `test/support/adversarial/`; it must be available to the browser test and must not ship in prod.
- The exact `connect-src` origins for the LiveView socket in the test CSP.

### Deferred Ideas (OUT OF SCOPE)
- Library-shipped canvas hook asset and installer wiring (adopter gap; install/DX phase).
- The operator's full parent status protocol on vanilla (`#canvas-status`), unless FIDEL-06 needs it.
- A global stylesheet-leak proof for Scenario inline `<style>`, which needs a nonce mechanism or a CSP exception.
- Real `@font-face` fidelity on `hosts/operator`.

</user_constraints>

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| FIDEL-03 | A browser opens a Scenario's canvas iframe on `hosts/vanilla` and asserts the host's real `app.css` and fonts apply and the page raises no `securitypolicyviolation` under the nonce CSP. | Nonce CSP plug mechanics (header replacement), the verified conn-assign → `assign_new` → layout path (one library line), context-level violation collector + script-src positive control, `document.styleSheets`/`cssRules` read, computed `text-lg`/`font-semibold` on the Header `h1`, canvas-vs-host body font equality. |
| FIDEL-04 | A browser asserts a failing Scenario's typed panel and a mutating Scenario's styles and DOM stay inside their own canvas document while the UI catalog and a sibling canvas keep responding. | Test-only `mutation` Scenario (host class + `Counter`), second page via `BrowserContext.new_page`, `[data-canvas-error][data-error-type]` panel, parent-DOM absence checks, socket liveness. |
| FIDEL-05 | A browser clicks a link and submits a form inside the canvas and asserts the iframe does not leave its URL and the event log records "Would navigate to /x". | Hook capture-phase listener design, `fablebook_navigate` server clause before `book_live.ex:211`, `within(... enter-frame ...)` click path, hidden-log read via `evaluate`. |
| FIDEL-06 | A browser asserts the `FablebookCanvas` hook mounts on `hosts/vanilla` and a canvas event reaches the signed-topic event log. | Real `fablebook:canvas` ready postMessage recorded by an init script; independent canvas event via a plain `phx-click` absorbed by the canvas catch-all and broadcast to the UI catalog's `#workbench-event-log`. |
| FIDEL-07 | One `e2e` job runs FIDEL-03 to FIDEL-06 on hosted CI in a pinned container and is in `ci-gate`'s `needs`; `ci.yml` stays at or under 250 lines with exactly 3 workflows, SHA-pinned actions and a `timeout-minutes`; the exact-head run's critical path is measured and recorded. | Verified digest, container job shape that satisfies every `ci_shape_test` rule, `bin/verify_e2e` body, 237-line projection, Phase 23 measurement template. |
| FIDEL-08 | A verification ledger lists each of v0.16's eight `not-run` rows as `pass` with a hosted CI run link, `fail`, or `not-run` with the reason; nothing is reported as `pass` that did not run. | Eight-row mapping to FIDEL ids and to the exact evidence each row needs; code-head vs final-head link rule. |

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Browser proofs of canvas fidelity, isolation, navigation and hook | Host app test suite (`hosts/vanilla/test`, `:browser`) | Host app runtime (`config/test.exs`, `test_helper.exs`) | The proofs exercise the real host pipeline, root layout, assets and LiveSocket; only the host can serve them. |
| CSP nonce policy | Host app HTTP tier (`VanillaWeb.Router` `:browser_csp` pipeline + plug) | Library render (`BookLive.assign_defaults/2` adopts the conn nonce) and root layout (`root.html.heex` nonce attribute) | The response header and the inline-script nonce must be produced by the same request; the host owns the header, the library only copies the assign into the socket so the layout can render it. |
| Navigation interception | Browser / Client (host-copied `FablebookCanvas` hook) | API / Backend (`BookLive.handle_event` clause + `CanvasLog`) | Only the client sees the click/submit; only the server can record it on the signed topic. |
| Canvas document observation (CSP violations, postMessage, iframe src) | Browser / Client (Playwright context init scripts + parent-page `evaluate`) | — | Init scripts run before any document script; same-origin `contentDocument` gives the parent read access. |
| E2E lane | CI (`ci.yml` `e2e` job) | `bin/verify_e2e` | The job is a thin wrapper; all commands live in the script so the workflow stays inside the line cap. |
| Ledger | Planning artifacts (`24-VERIFICATION.md`) | Hosted run metadata | A file cannot cite its own final-head run; the ledger cites the code-head run and the PR carries the final-head link. |

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| `phoenix_test_playwright` | `== 0.19.0` | ExUnit driver that runs PhoenixTest cases in a real browser via Playwright | Fixed by ADR 0011's Phase 23 amendment; `0.19.0` is the latest stable on Hex (`[VERIFIED: hex.pm API 2026-12-19]`: `latest_stable_version` = `0.19.0`, source `https://github.com/ftes/phoenix_test_playwright`). |
| `playwright_ex` (transitive) | `0.16.0` | Elixir client for the Playwright node driver; supplies `Frame`, `BrowserContext`, `EventWaiter` | Resolved by `phoenix_test_playwright 0.19.0`'s `{:playwright_ex, "~> 0.15"}`; the Phase 23 spike locked `0.16.0`. |
| `phoenix_test` (transitive) | `0.14.0` | PhoenixTest core assertions and session helpers | Resolved by `>= 0.12.0 and < 1.0.0`; the Phase 23 lock patch shows `0.14.0`. |
| npm `playwright` | `1.64.1` | The node CLI the Elixir client spawns (`assets/node_modules/playwright/cli.js`) | Fixed by the Phase 23 amendment; `[VERIFIED: npm view playwright@1.64.1 version]` → `1.64.1`. |
| Playwright container image | `mcr.microsoft.com/playwright@sha256:2f05f8a734509a7b3f26a912639488ee08f58a7b292d14d62271bcff9038768f` | Deterministic browser + OS for the e2e job | Digest re-confirmed this session with `docker buildx imagetools inspect mcr.microsoft.com/playwright:v1.64.1-noble` → `Digest: sha256:2f05f8a7…8768f` for the OCI image index (`linux/amd64` and `linux/arm64` manifests present). |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `lazy_html` (already a host test dep) | `>= 0.1.0` (host lock resolves 0.1.16+) | Not used by the browser proofs; stays the DOM oracle for the non-browser host suite | Never inside `:browser` modules — the browser is the DOM oracle there. |
| `jason` (already a host dep) | `~> 1.2` | Required transitively by `phoenix_test` | No action; the host is outside Fablebook's dependency budget. |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `phoenix_test_playwright` | Generated `@playwright/test` spec | ADR 0011's documented fallback; only if the Wave 0 smoke shows the iframe interaction path blocked. |
| `within(conn, "iframe… >> internal:control=enter-frame", …)` | `PlaywrightEx.EventWaiter` to discover the child frame guid, then `PlaywrightEx.Frame.click/2` | Both are trusted input. `within` is the package's documented path (README line 310) and needs no helper; the EventWaiter path is the fallback (verified in source). |
| Context-level init script | Page-level `Page.add_init_script` | Context-level also covers the second page and any new document; same `source:` option. |

**Installation (host only):**

```elixir
# hosts/vanilla/mix.exs
{:phoenix_test_playwright, "== 0.19.0", only: :test, runtime: false},
```

```bash
cd hosts/vanilla && mix deps.get   # updates hosts/vanilla/mix.lock only
```

```bash
# run from hosts/vanilla/assets (creates only assets/node_modules, which is gitignored)
npm install --no-save --no-package-lock --no-audit --no-fund playwright@1.64.1
```

**Version verification (commands run this session):**

```bash
npm view playwright@1.64.1 version                     # 1.64.1
curl -s https://hex.pm/api/packages/phoenix_test_playwright   # latest_stable_version 0.19.0
docker buildx imagetools inspect mcr.microsoft.com/playwright:v1.64.1-noble
# Digest: sha256:2f05f8a734509a7b3f26a912639488ee08f58a7b292d14d62271bcff9038768f
```

## Package Legitimacy Audit

Phase 23 already completed the owner-approved package-legitimacy gate for exactly these packages (INT-20261219-01, `.planning/phases/23-ci-headroom-and-browser-runner/evidence/23-package-legitimacy.md`). Phase 24 installs the same exact pins, so no new package is introduced.

| Package | Registry | Age | Downloads | Source Repo | Verdict | Disposition |
|---------|----------|-----|-----------|-------------|---------|-------------|
| `phoenix_test_playwright` 0.19.0 | Hex | 38 releases; CHANGELOG's earliest listed is 0.12.1 dated 2026-02-23 | not measured here | github.com/ftes/phoenix_test_playwright | OK (Phase 23 approval) | Approved — host test dep only |
| `playwright_ex` 0.16.0 | Hex | transitive | not measured here | github.com/ftes/playwright_ex | OK (Phase 23 approval) | Approved — transitive |
| `phoenix_test` 0.14.0 | Hex | transitive | not measured here | github.com/germsvel/phoenix_test | OK (Phase 23 approval) | Approved — transitive |
| npm `playwright` 1.64.1 | npm | Microsoft-maintained | very high | github.com/microsoft/playwright | OK (Phase 23 approval) | Approved — container only |

**Packages removed due to [SLOP] verdict:** none
**Packages flagged as suspicious [SUS]:** none

*Registry existence alone is not `[VERIFIED]`; the `[VERIFIED: …]` tags above cite the tool output, and the legitimacy decision rests on the Phase 23 owner approval (INT-20261219-01).*

## Architecture Patterns

### System Architecture Diagram

```
GitHub Actions (ubuntu-24.04)
└── e2e job (container: playwright@sha256:2f05…)
    ├── checkout (git, persist-credentials: false)
    ├── apt-get install build-essential        # lazy_html fallback
    ├── ./.github/actions/setup (cache: 'false')
    └── bin/verify_e2e  (PORT=4017, FABLEBOOK_E2E=1)
        ├── npm install playwright@1.64.1 → hosts/vanilla/assets/node_modules
        ├── mix deps.get --check-locked     → hosts/vanilla/deps (fablebook path dep)
        ├── mix compile --warnings-as-errors
        ├── mix assets.setup / assets.build → priv/static/assets/{css/app.css,js/app.js}
        └── mix test --only browser
            │
            ├── test_helper.exs: ExUnit.start(exclude: [:browser])
            │                    if FABLEBOOK_E2E=1: start Playwright supervisor + base_url
            ├── config/test.exs:  server: true when FABLEBOOK_E2E=1
            └── :browser modules (async: false, browser pool size 1)
                │
                ├── Browser context (one per test)
                │   ├── init script: CSP violation collector (every frame)
                │   ├── init script: fablebook:canvas postMessage recorder
                │   └── init script: iframe#book-canvas src MutationObserver
                │
                ├── Page A (conn)  = UI catalog (workbench)
                │   ├── iframe#book-canvas ──► Canvas document (host root layout,
                │   │                           /assets/css/app.css, app.js, nonce CSP)
                │   │                           └── #canvas-screen [phx-hook=FablebookCanvas]
                │   │                               └── Scenario markup (link / form / counter)
                │   ├── #workbench-event-log (hidden; signed-topic entries)
                │   └── parent JS: contentDocument reads, computed styles, iframe src history
                │
                └── Page B (BrowserContext.new_page) = second Canvas document
                    └── failing / mutating Scenario, direct URL (no token unless copied)
```

Data flow for the navigation proof: click inside the canvas → hook capture listener `preventDefault()` → `pushEvent("fablebook_navigate", %{path})` → `BookLive.handle_event/3` new clause → `CanvasLog.navigation/2` → `record/2` → `Phoenix.PubSub.broadcast_from/4` on `fablebook:canvas:<id>` → UI catalog LiveView receives `{:fablebook_canvas_event, entry}` → `#workbench-event-log` text "Would navigate to /x" → test reads it with `evaluate`.

### Recommended Project Structure

```
bin/
└── verify_e2e                                  # 100755, one script, all commands

.github/workflows/
└── ci.yml                                      # + e2e job (17 lines) and ci-gate.needs

hosts/vanilla/
├── mix.exs                                     # + phoenix_test_playwright == 0.19.0 (test only)
├── mix.lock                                    # + phoenix_test, phoenix_test_playwright, playwright_ex
├── README.md                                   # hand-wired diff list gains the CSP/hook/test wiring
├── assets/js/app.js                            # + announceCanvasState + FablebookCanvas (copy + intercept)
├── config/test.exs                             # server: true + :phoenix_test config when FABLEBOOK_E2E=1
├── lib/vanilla_web/
│   ├── router.ex                               # + pipeline :browser_csp, canvas_pipeline: :browser_csp
│   ├── plugs/browser_csp.ex                    # nonce policy, runtime no-op unless FABLEBOOK_E2E=1
│   └── components/layouts/root.html.heex       # inline theme <script nonce={assigns[:csp_nonce]}>
└── test/
    ├── test_helper.exs                         # exclude :browser; conditional supervisor + base_url
    ├── support/adversarial/probe.ex            # + mutation and navigation Scenarios (test-only)
    └── vanilla_web/
        ├── canvas_browser_fidelity_test.exs    # FIDEL-03 + FIDEL-06 + reload row 8
        ├── canvas_browser_containment_test.exs # FIDEL-04
        ├── canvas_browser_navigation_test.exs  # FIDEL-05
        └── canvas_csp_test.exs                 # ConnCase: header shape, nonce/body match, gate off/on

lib/fablebook/book_live.ex                      # + assign_new(:csp_nonce, fn -> nil end) + fablebook_navigate clause
```

### Pattern 1: Context-level init script via `unwrap/2`

**What:** Install JavaScript in every page/frame before any document script runs.
**When to use:** The CSP violation collector, the postMessage recorder, and the iframe `src` MutationObserver.

```elixir
# Verified: phoenix_test_playwright 0.19.0 lib/phoenix_test/playwright.ex:1311
#   def unwrap(conn, fun) do tap(conn, &fun.(Map.take(&1, ~w(context_id page_id frame_id)a))) end
# Verified: playwright_ex 0.16.0 lib/playwright_ex/channels/browser_context.ex:368-372
#   source: [type: :string, required: true,
#            doc: "Raw JavaScript code to be evaluated in all pages before any scripts run."]
unwrap(conn, fn %{context_id: context_id} ->
  {:ok, _} =
    PlaywrightEx.BrowserContext.add_init_script(context_id, source: @collector_js, timeout: 10_000)
end)
```

### Pattern 2: Enter the canvas iframe with the documented selector

**What:** Scope PhoenixTest operations into the canvas document without frame-guid discovery.
**When to use:** Trusted clicks (`click`, `click_button`, `click_link`) inside the UI catalog's iframe.

```elixir
# Verified: phoenix_test_playwright 0.19.0 README.md:310
#   |> within("iframe >> internal:control=enter-frame", fn conn ->
# Verified: playwright_ex 0.16.0 Selector.concat/2 builds "left >> right"
canvas_selector = "iframe#book-canvas >> internal:control=enter-frame"

within(conn, canvas_selector, fn conn ->
  click(conn, "#canvas-link")
end)
```

Playwright's server resolves the chained selector through `selectors.callOnSelectorHandle` for both `frame.click` and `frame.innerHTML` (verified in Playwright v1.64.1 `packages/playwright-core/src/server/frames.ts:1209` and `:1353`), which is what makes `within` + `click`/`assert_has` work.

### Pattern 3: Product ready signals, never sleeps

**What:** Wait for the product to announce readiness, then assert.
**When to use:** Before every click that depends on the LiveView socket or the hook.

```elixir
# The hook itself announces readiness; the init-script recorder captures it.
# phoenix_test_playwright has no wait_for_function wrapper, so reach through unwrap/2
# (verified: playwright_ex 0.16.0 lib/playwright_ex/channels/frame.ex:1326).
defp wait_for_canvas_ready(conn, timeout \\ 10_000) do
  unwrap(conn, fn %{frame_id: frame_id} ->
    expression = """
    () => (window.__fablebookMessages || []).some(
      (m) => m.type === "fablebook:canvas" && m.state === "ready")
    """

    case PlaywrightEx.Frame.wait_for_function(frame_id,
           expression: expression, is_function: true, timeout: timeout) do
      {:ok, _} -> :ok
      {:error, error} -> flunk("canvas never announced ready: #{inspect(error)}")
    end
  end)
end
```

`phoenix_test_playwright` 0.19.0 `visit/3` calls `Frame.goto` with `wait_until: "load"` (default), which fires before the LiveView socket connects, so `visit` returning is not a readiness signal.

### Pattern 4: Read hidden and cross-document values with `evaluate`

**What:** `assert_has/refute_has` append `visible=true`; use JS for hidden regions and for the iframe's document.
**When to use:** `#workbench-event-log`, `#canvas-event-log`, computed styles, `contentDocument`, `styleSheets`, iframe `src` history.

```elixir
# Verified: phoenix_test_playwright 0.19.0 lib/phoenix_test/playwright.ex:765
#   |> Selector.concat("visible=true")
evaluate(conn, """
() => {
  const frame = document.querySelector("#book-canvas")
  const doc = frame && frame.contentDocument
  const log = document.querySelector("#workbench-event-log")
  return { canvas: !!doc, log: log ? log.textContent : null }
}
""", is_function: true, timeout: 10_000, fn value -> assert value.canvas end)
```

### Pattern 5: Nonce CSP that replaces, not duplicates, the stock header

**What:** A canvas-only pipeline plug that assigns the nonce and replaces Phoenix's stock policy.
**When to use:** `FABLEBOOK_E2E=1` only.

```elixir
# Verified: hosts/vanilla/deps/phoenix/lib/phoenix/controller.ex:1413
#   {"content-security-policy", "base-uri 'self'; frame-ancestors 'self';"},
# Verified: hosts/vanilla/deps/plug/lib/plug/conn.ex:921
#   %{conn | resp_headers: List.keystore(headers, key, 0, {key, value})}
conn
|> assign(:csp_nonce, nonce)
|> put_resp_header("content-security-policy", policy(nonce))
```

### Anti-Patterns to Avoid

- **`assert_has` on a hidden log:** it appends `visible=true` and can never match; `refute_has` on a hidden log passes vacuously.
- **`evaluate` expecting iframe scope:** `evaluate/2-4` always uses `conn.frame_id` (the page's main frame); use `contentDocument` from the parent, or `PlaywrightEx.Frame.evaluate(child_frame_id, …)`.
- **Trailing comment on `container.image`:** the contract regex captures everything after `image:` and requires the digest at end of line.
- **`Process.sleep` or `setTimeout` waits:** forbidden; wait on `fablebook:canvas` ready, a LiveView patch, or `wait_for_function` on a product value.
- **Text-only selectors where an id exists:** `#canvas-link`, `#canvas-submit`, `#canvas-probe`, `#book-canvas`, `#canvas-screen`, `#workbench-event-log`.
- **Adding a `style=` or inline `<style>` to the fixture:** blocked by `style-src` under the nonce policy; the deferred leak proof owns that.
- **Pinning a Tailwind class the host never emits:** `hosts/vanilla/assets/css/app.css` scans `assets/css`, `assets/js` and `lib/vanilla_web`, **not** `storybook/` or `test/support/`; a class used only in a fixture is not generated.
- **Vocabulary drift in the ledger:** `GLOSSARY.md` says avoid "workbench" for the UI catalog; use "UI catalog" in `24-VERIFICATION.md` prose. `#workbench-event-log` stays as-is because it is an existing DOM identifier. "Canvas" is the product word (not "iframe" or "sandbox").

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Browser automation, frame traversal, input dispatch | A CDP client or a hand-rolled iframe bridge | `phoenix_test_playwright` + `PlaywrightEx` | ADR 0011 rejected an Elixir CDP client; Playwright already resolves `enter-frame` chains and dispatches trusted input. |
| Waiting for LiveView/hook readiness | `Process.sleep` / fixed timeouts | `Frame.wait_for_function` on a product value (`fablebook:canvas` ready, `#workbench-event-log` text, `liveSocket.isConnected()`) | Fixed waits are contract-forbidden and flaky; product signals are the honest readiness proof. |
| Reading hidden DOM | A test-only DOM attribute or a second render path | `evaluate` on `textContent` | A test-only attribute proves nothing about the product; `assert_has` cannot see hidden elements. |
| CSP nonce generation | A custom token scheme | `:crypto.strong_rand_bytes(18) |> Base.url_encode64(padding: false)` (operator precedent) | Same shape as `hosts/operator/lib/operator_host.ex:63`, no new dependency. |
| Navigation containment | A LiveView patch-only story, or accepting a URL change | Capture-phase listener + `pushEvent` + `CanvasLog.navigation/2` | The requirement is "does not leave its URL"; a patch changes the URL. |
| A second browser page | A second ExUnit test module pretending to be concurrent | `PlaywrightEx.BrowserContext.new_page/2` in the same context | The sibling must be live while the first page is being exercised. |

## Common Pitfalls

### Pitfall 1: `container.image` rejects a trailing tag comment
**What goes wrong:** `image: mcr.microsoft.com/playwright@sha256:… # v1.64.1-noble` fails `ci_shape_test`.
**Why it happens:** `image_violations/2` captures `\S.*` after `image:` and requires the ref to end with `@sha256:[0-9a-f]{64}`.
**How to avoid:** Put the tag on its own comment line above `image:`; the digest line is 113 characters, inside the 120 cap.
**Warning signs:** `{:unpinned_image, "ci.yml:NN", "mcr…@sha256:… # v1.64.1-noble"}`.

### Pitfall 2: Hidden event logs and `assert_has`
**What goes wrong:** `assert_has(conn, "#workbench-event-log", text: "…")` times out even though the entry is there.
**Why it happens:** `found?/4` appends `"visible=true"` (`phoenix_test_playwright 0.19.0 lib/phoenix_test/playwright.ex:765`) and then asserts `to.be.visible`, and both log regions carry `hidden`.
**How to avoid:** `wait_for_function` on `document.querySelector("#workbench-event-log")?.textContent.includes("…")`, then assert the returned value.
**Warning signs:** "Could not find element" while a screenshot/`content` shows the region.

### Pitfall 3: `assert_has` does poll, but only for visible elements
**What goes wrong:** A plan that says "assert_has does not wait" leads to unnecessary sleeps; a plan that says "it waits" assumes it can see hidden nodes.
**Why it happens:** The driver's `assert_has/3` calls `found?/4`, which builds `[expression: "to.be.visible", selector: … <> " >> nth=0"]` (or `"to.have.count"` when `count:` is given) and calls `Frame.expect/2`; Playwright's `expect` auto-retries to the timeout (`phoenix_test_playwright 0.19.0 lib/phoenix_test/playwright.ex:747-779`).
**How to avoid:** Use `assert_has` for visible elements; use `wait_for_function` for hidden or cross-document values.
**Warning signs:** none; this is a correctness-of-plan detail.

### Pitfall 4: `evaluate` ignores `within`
**What goes wrong:** `within(conn, iframe_selector, fn conn -> evaluate(conn, "document.querySelector('#canvas-screen')") end)` returns `null`.
**Why it happens:** `evaluate/4` calls `Frame.evaluate(conn.frame_id, expression: …)` with no selector; `within` only scopes selector-building functions.
**How to avoid:** Read the canvas document through `iframe.contentDocument` from the parent, or use `PlaywrightEx.Frame.evaluate(child_frame_id, …)` after discovering the frame.
**Warning signs:** `null` from a selector that exists in the canvas.

### Pitfall 5: The CSP nonce does not reach the root layout without an `assign_new`
**What goes wrong:** The plug assigns `:csp_nonce` and sets the header, but the inline theme script still renders without a nonce and is blocked, producing a `script-src` violation on a clean canvas.
**Why it happens:** `Phoenix.LiveView.Static` stores the conn assigns as `assign_new: {conn.assigns, []}` (`hosts/vanilla/deps/phoenix_live_view/lib/phoenix_live_view/static.ex:144`). `assign_new/3` only copies a value into `socket.assigns` when the LiveView calls it (`hosts/vanilla/deps/phoenix_live_view/lib/phoenix_live_view/utils.ex:46-68`), and `BookLive.mount/3` never calls it. `Phoenix.LiveView.Renderer.render_assigns/1` passes only `socket.assigns` to the layout (`renderer.ex:123-126`), so `assigns[:csp_nonce]` is nil even though the conn has it. The operator precedent never needed the assign because the operator layout has no inline script.
**How to avoid:** Add `assign_new(socket, :csp_nonce, fn -> nil end)` in `BookLive.assign_defaults/2` (one line, internal module). On the dead render it copies `conn.assigns[:csp_nonce]`; on the connected mount it assigns nil, and the root layout is not re-rendered on connect, so the static HTML keeps the nonce. Fallback if a library change is rejected: move the theme bootstrap to an external non-deferred `<script src="/assets/js/theme.js">` in `<head>` (preserves no-flash) and keep the nonce only in the header, matching `hosts/operator`.
**Warning signs:** A `securitypolicyviolation` with `violatedDirective` `script-src-elem` on the clean canvas, or `nonce` absent from the rendered `<script>`.

### Pitfall 6: The LiveView socket origin must match the endpoint `url` host
**What goes wrong:** The socket upgrade is rejected with "origin not allowed" and LiveView silently falls back to long polling or never connects.
**Why it happens:** `check_origin: true` (endpoint default) checks against `config(:url)[:host]`, which defaults to `"localhost"`; `Endpoint.url()` builds `http://localhost:<http[:port]>`.
**How to avoid:** Keep `base_url = VanillaWeb.Endpoint.url()` and the default `url` host, or set both to `127.0.0.1`; never mix `localhost` and `127.0.0.1`. Bind stays `{127, 0, 0, 1}` from `config/test.exs:6`.
**Warning signs:** `window.liveSocket.isConnected()` false, or a `connect-src` violation.

### Pitfall 7: `PORT` is controlled by `runtime.exs`, not `config/test.exs`
**What goes wrong:** Setting `port:` in `config/test.exs` has no effect.
**Why it happens:** `hosts/vanilla/config/runtime.exs:24` runs after and sets `http: [port: String.to_integer(System.get_env("PORT", "4000"))]`.
**How to avoid:** Export `PORT` in `bin/verify_e2e`; do not rely on the test config port.
**Warning signs:** The browser hits 4000 and gets connection refused or another service.

### Pitfall 8: Tailwind does not scan the fixtures
**What goes wrong:** A fixture's `class="text-2xl"` computes to the browser default because the utility was never generated.
**Why it happens:** `hosts/vanilla/assets/css/app.css` declares `@source "../css"`, `@source "../js"`, `@source "../../lib/vanilla_web"`; `storybook/` and `test/support/` are not scanned.
**How to avoid:** Use classes already present in `lib/vanilla_web`; `text-lg font-semibold leading-8` is on the Header `h1` (`core_components.ex:326`).
**Warning signs:** The fixture element's computed `fontSize`/`fontWeight` differ from the values the same classes produce on the UI catalog's Header `h1`.

### Pitfall 9: The browser test helper must not start a browser in the normal host suite
**What goes wrong:** `bin/verify_vanilla_host` (core partition 2) tries to spawn node and fails.
**Why it happens:** Starting `PhoenixTest.Playwright.Supervisor` unconditionally validates `assets/node_modules/playwright/package.json`.
**How to avoid:** `ExUnit.start(exclude: [:browser])` plus the `FABLEBOOK_E2E=1` guard around the supervisor and `base_url`; `server: true` gated on the same variable.
**Warning signs:** Core partition 2 fails with "Could not find Playwright in ./assets".

### Pitfall 10: The server clause must precede the canvas catch-all
**What goes wrong:** A `fablebook_navigate` event logs "Event recorded: fablebook_navigate" and never "Would navigate to /x".
**Why it happens:** `lib/fablebook/book_live.ex:211-212` is a catch-all for every canvas event.
**How to avoid:** Insert the `fablebook_navigate` clause immediately before it; `CanvasLog.navigation/2` (`canvas_log.ex:32`) and its text (`canvas_log.ex:62`) already exist.
**Warning signs:** The log entry name is `fablebook_navigate` instead of the path.

### Pitfall 11: A form submit needs the `submit` event, not the click
**What goes wrong:** A listener that only watches `click` misses keyboard submissions and some button types.
**Why it happens:** Navigation is triggered by `submit`.
**How to avoid:** Attach capture listeners for both `click` and `submit` on the hook element; `preventDefault()` on `submit` for same-origin forms without `phx-submit`.
**Warning signs:** The iframe navigates after a submit click.

### Pitfall 12: A missing baseline is irrelevant here, but a screenshot would trip ADR 0011
**What goes wrong:** A plan adds `assert_screenshot` "for evidence".
**Why it happens:** 0.19.0 writes a missing baseline and passes.
**How to avoid:** Phase 24 takes no screenshots (ADR 0011 amendment); visual baselines are out of scope.

### Pitfall 13: `npm install` can create untracked files
**What goes wrong:** `assets/package.json` / `package-lock.json` appear in the tree.
**Why it happens:** Plain `npm install <pkg>` saves by default.
**How to avoid:** `npm install --no-save --no-package-lock --no-audit --no-fund playwright@1.64.1` from `hosts/vanilla/assets`; `node_modules/` is already gitignored.
**Warning signs:** `git status` shows `hosts/vanilla/assets/package*.json`.

### Pitfall 14: The README fence is a drift-checked quote
**What goes wrong:** The router gains `canvas_pipeline: :browser_csp` but `README.md` still quotes the old mount line; `test/fablebook/install_docs_test.exs` fails.
**Why it happens:** `@cited` + `excerpt/2` compare the fence lines (with `my_app`/`MyApp` normalised to `vanilla`/`Vanilla`) to the host file.
**How to avoid:** Update the README fence and prose in the same PR; keep the `fablebook "/fablebook", VanillaWeb.Storybook` prefix (the containment pin test matches it).
**Warning signs:** "fence citing hosts/vanilla/lib/vanilla_web/router.ex no longer matches the host".

### Pitfall 15: `#canvas-screen` can be re-created, so the hook must clean up
**What goes wrong:** Duplicate listeners fire twice after a scenario re-render, double-logging.
**Why it happens:** LiveView may replace the element when `:if` toggles.
**How to avoid:** Store the listener in `mounted/0`, remove it in `destroyed/0`; attach listeners before announcing ready so "ready" implies "armed".
**Warning signs:** Two log entries per click.

## Code Examples

### 1. `hosts/vanilla/test/test_helper.exs`

```elixir
# Verified: hosts/vanilla/test/test_helper.exs:1 is exactly "ExUnit.start()"
ExUnit.start(exclude: [:browser])

if System.get_env("FABLEBOOK_E2E") == "1" do
  {:ok, _} = PhoenixTest.Playwright.Supervisor.start_link()
  Application.put_env(:phoenix_test, :base_url, VanillaWeb.Endpoint.url())
end
```

### 2. `hosts/vanilla/config/test.exs` additions

```elixir
# Verified: hosts/vanilla/config/test.exs:8 is "  server: false"
e2e? = System.get_env("FABLEBOOK_E2E") == "1"
port = String.to_integer(System.get_env("PORT", "4002"))

config :vanilla, VanillaWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: port],
  secret_key_base: "OvitLqIxE3EZuIIoLhySCEVX2bQV+1MLNNoCaXcPDQfz/leAh53CFVB7RO6w1M88",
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

(`runtime.exs:24` still overrides the port from `PORT`; the value above is a fallback only.)

### 3. `hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex`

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

  defp policy(nonce) do
    "default-src 'none'; base-uri 'self'; form-action 'self'; " <>
      "script-src 'self' 'nonce-#{nonce}'; style-src 'self' 'nonce-#{nonce}'; " <>
      "img-src 'self' data:; font-src 'self' data:; " <>
      "connect-src 'self' ws://localhost:* ws://127.0.0.1:*; " <>
      "frame-src 'self'; frame-ancestors 'self'; object-src 'none'"
  end
end
```

Router changes (both lines keep the pinned prefix):

```elixir
# Verified: hosts/vanilla/lib/vanilla_web/router.ex:4-10, :41
pipeline :browser_csp do
  plug VanillaWeb.Plugs.BrowserCsp
end

# inside the generated dev_routes block
fablebook "/fablebook", VanillaWeb.Storybook, canvas_pipeline: :browser_csp
```

Library change that makes the nonce reach the layout (one line, in `assign_defaults/2`):

```elixir
# lib/fablebook/book_live.ex, end of assign_defaults/2
# Verified: conn assigns are only copied by an explicit assign_new/3 call
# (phoenix_live_view/utils.ex:46-68; renderer.ex:123-126 passes socket.assigns to the layout)
socket
|> assign([... existing assigns ...])
|> assign_new(:csp_nonce, fn -> nil end)
```

### 4. `hosts/vanilla/assets/js/app.js` hook (copy + interception)

```js
const announceCanvasState = (state, screen) => {
  if (window.parent === window) return

  try {
    window.parent.postMessage({ type: "fablebook:canvas", state, screen }, window.location.origin)
  } catch (_error) {}
}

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

        if (anchor && event.type === "click") {
          if (anchor.hasAttribute("download") || anchor.hasAttribute("data-phx-link")) return
          if (anchor.hasAttribute("phx-click") || anchor.closest("[phx-click]")) return
          if (anchor.target && anchor.target !== "_self") return

          const url = new URL(anchor.href, document.baseURI)
          if (url.origin !== window.location.origin) return

          event.preventDefault()
          this.pushEvent("fablebook_navigate", { path: url.pathname })
          return
        }

        if (form && event.type === "submit") {
          if (form.hasAttribute("phx-submit")) return
          if (form.target && form.target !== "_self") return

          const url = new URL(form.action || window.location.href, document.baseURI)
          if (url.origin !== window.location.origin) return

          event.preventDefault()
          this.pushEvent("fablebook_navigate", { path: url.pathname })
        }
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

const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: { _csrf_token: csrfToken },
  hooks: { ...colocatedHooks, ...fablebookHooks }
})
```

### 5. Server clause, immediately before `lib/fablebook/book_live.ex:211`

```elixir
# Verified: lib/fablebook/book_live.ex:211-212
#   def handle_event(event, params, %{assigns: %{live_action: :canvas}} = socket),
#     do: {:noreply, record(socket, CanvasLog.event(event, params, canvas_scenario(socket)))}
def handle_event(
      "fablebook_navigate",
      %{"path" => path},
      %{assigns: %{live_action: :canvas}} = socket
    )
    when is_binary(path),
    do: {:noreply, record(socket, CanvasLog.navigation(path, canvas_scenario(socket)))}
```

### 6. Fixtures in `hosts/vanilla/test/support/adversarial/probe.ex`

```elixir
@scenario desc: "A LiveComponent counter, a host-styled element and an unhandled canvas event."
def mutation(assigns) do
  ~H"""
  <button id="canvas-probe" type="button" phx-click="canvas_probe">Probe</button>
  <div data-mutation-target class="text-lg font-semibold">mutation target</div>
  <.live_component module={Counter} id="counter" />
  """
end

@scenario desc: "A same-origin link and a form that would leave the Canvas."
def navigation(assigns) do
  ~H"""
  <a id="canvas-link" href="/somewhere">Go somewhere</a>
  <form id="canvas-form" action="/submitted" method="get">
    <button id="canvas-submit" type="submit">Submit</button>
  </form>
  """
end
```

`#canvas-probe` is a plain `phx-click` with no `phx-target`, so the canvas catch-all absorbs it, records "Event recorded: canvas_probe" and broadcasts it to the UI catalog's `#workbench-event-log` — FIDEL-06's event is independent of navigation interception.

### 7. Init scripts

```elixir
@csp_collector """
(() => {
  window.__fablebookCspViolations = window.__fablebookCspViolations || []
  document.addEventListener("securitypolicyviolation", (event) => {
    window.__fablebookCspViolations.push({
      directive: event.effectiveDirective || event.violatedDirective,
      blockedURI: event.blockedURI,
      disposition: event.disposition
    })
  }, true)
})()
"""

@message_recorder """
(() => {
  window.__fablebookMessages = window.__fablebookMessages || []
  window.addEventListener("message", (event) => {
    if (event.data && event.data.type === "fablebook:canvas") {
      window.__fablebookMessages.push({ type: event.data.type, state: event.data.state,
                                         screen: event.data.screen, origin: event.origin })
    }
  })
})()
"""

@src_observer """
(() => {
  window.__fablebookCanvasSrc = []
  const record = (el) => {
    if (!el || el.tagName !== "IFRAME" || el.id !== "book-canvas") return
    const src = el.getAttribute("src")
    if (window.__fablebookCanvasSrc.at(-1) !== src) window.__fablebookCanvasSrc.push(src)
  }
  new MutationObserver((records) => {
    for (const r of records) {
      if (r.type === "attributes" && r.attributeName === "src") record(r.target)
      for (const n of r.addedNodes) if (n.nodeType === 1) record(n)
    }
  }).observe(document, { subtree: true, childList: true, attributes: true, attributeFilter: ["src"] })
})()
"""
```

### 8. `bin/verify_e2e`

```bash
#!/usr/bin/env bash
set -euo pipefail

fail() {
  printf 'e2e verification: %s\n' "$*" >&2
  printf '::error::%s\n' "$*"
  exit 1
}

script_dir="$(cd -- "$(dirname -- "$0")" && pwd -P)"
repo_root="$(cd -- "$script_dir/.." && pwd -P)"
host_dir="$repo_root/hosts/vanilla"

export FABLEBOOK_E2E=1
export PORT="${PORT:-4017}"

command -v node >/dev/null 2>&1 || fail "node is required for the browser runner"
command -v npm >/dev/null 2>&1 || fail "npm is required for the browser runner"

run_mix() {
  (
    cd -- "$host_dir"
    env -u MIX_EXS -u MIX_LOCKFILE -u MIX_DEPS_PATH -u MIX_BUILD_PATH -u FABLEBOOK_FLOOR \
      MIX_ENV=test mix "$@"
  )
}

(
  cd -- "$host_dir/assets"
  npm install --no-save --no-package-lock --no-audit --no-fund playwright@1.64.1
) || fail "npm install of playwright@1.64.1 failed"

run_mix deps.get --check-locked || fail "host dependency fetch failed"
run_mix compile --warnings-as-errors || fail "host compile failed"
run_mix assets.setup || fail "asset tool setup failed"
run_mix assets.build || fail "asset build failed"
run_mix test --only browser --warnings-as-errors || fail "browser proofs failed"

printf 'e2e verification passed\n'
```

### 9. `ci.yml` job and gate edit

```yaml
  e2e:
    runs-on: ubuntu-24.04
    timeout-minutes: 20
    container:
      # mcr.microsoft.com/playwright:v1.64.1-noble
      image: mcr.microsoft.com/playwright@sha256:2f05f8a734509a7b3f26a912639488ee08f58a7b292d14d62271bcff9038768f
    env:
      MIX_ENV: test
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - run: apt-get update && apt-get install -y --no-install-recommends build-essential
      - uses: ./.github/actions/setup
        with:
          cache: 'false'
      - run: bin/verify_e2e
```

```yaml
# Verified: .github/workflows/ci.yml:180
#   needs: [lint, core, floor, dialyzer, security, nightly]
  ci-gate:
    needs: [lint, core, floor, dialyzer, security, nightly, e2e]
```

17 lines for the job plus its separator blank line (18 added) plus the one modified `needs:` line → 237 lines total against the 250 cap (current file is 219 lines; the longest new line is 113 characters, inside the 120 cap).

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `phoenix_test` ConnTest + `live/2` as the only containment proof | Real-browser proofs in a pinned container | Phase 24 (ADR 0011 amendment) | The eight v0.16 `not-run` rows can be settled honestly. |
| Phoenix's stock CSP (`base-uri 'self'; frame-ancestors 'self';`) | A canvas-only nonce CSP with `script-src`/`style-src` | Phase 24, gated on `FABLEBOOK_E2E` | Proves nonce enforcement without changing the dev host. |
| `pnpm` per the 0.19.0 README (since 0.17.0) | npm install into `assets/node_modules` | Phase 23 spike finding | The runner only needs `assets/node_modules/playwright/cli.js`; npm works and avoids the pnpm shim. |

**Deprecated/outdated:**
- `playwright_ex` `ws_endpoint`/`websockex` remote-server variant: documented but not needed; the pinned container has browsers locally.
- `phoenix_test_playwright 0.20.0-rc.*`: the later upgrade path; not pinned (ADR 0011 amendment).

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | `erlef/setup-beam` works inside the `container:` job (tool cache mounted at `/__t`, container runs as root) | Standard Stack / Environment Availability | The e2e job fails at setup; fallback is a host-runner e2e with `npx playwright install --with-deps chromium`, or a `docker://`-style runner. |
| A2 | The npm `playwright@1.64.1` postinstall finds the image's preinstalled Chromium (revision 1248) at `PLAYWRIGHT_BROWSERS_PATH=/ms-playwright` and skips the download | Environment Availability | A ~150 MB download per run; still passes, only slower. |
| A3 | `within(conn, "iframe#book-canvas >> internal:control=enter-frame", fun)` + `click`/`assert_has` works end to end | Patterns 2/4 | If not, use `PlaywrightEx.EventWaiter.arm(page_id, :frame_navigated)` to get the child frame guid and `PlaywrightEx.Frame.click/2` (verified source path). |
| A4 | Chromium reports the blocked nonce-less inline script with a directive starting `script-src` | Pitfall 5 / Validation | Assert a prefix, not an exact `script-src-elem`; both `effectiveDirective` and `violatedDirective` are recorded. |
| A5 | `text-lg` computes to 18px and `font-semibold` to 600 in the host's app.css | FIDEL-03 | The Wave 0 smoke records the exact computed values; if the root font size differs, assert against the recorded value, not a literal. |
| A6 | The canvas body's computed `font-family` equals the UI catalog page's, because both load the host preflight | FIDEL-03 | If Fablebook ever injects chrome CSS, the equality becomes the stronger proof that the canvas uses the host stack. |
| A7 | The Tailwind CLI emits `text-lg`/`font-semibold` for the fixture because the same classes appear in `lib/vanilla_web` | Pitfall 8 | A fixture-only class would silently not be generated. |
| A8 | `PORT` default 4017 is free in the container | Code Example 8 | Pick any free port; the value is local and cheap to change. |
| A9 | If the one-line library `assign_new` is rejected, an external non-deferred `theme.js` preserves the no-flash theme bootstrap | Pitfall 5 / Open Question 1 | A deferred script could flash the wrong theme on first paint; a second esbuild entry costs ~8 host lines. |

## Open Questions (RESOLVED)

1. **How does the nonce reach the root layout, given that `conn.assigns` is only copied by an explicit `assign_new/3`?**
   - What we know: the plug can assign the nonce and replace the header; LiveView stores conn assigns for lazy lookup; `BookLive` never calls `assign_new`; the layout sees only socket assigns (all verified in source). The operator host sidesteps this by having no inline script.
   - What's unclear: whether the planner accepts a one-line library change (`assign_new(socket, :csp_nonce, fn -> nil end)` in `BookLive.assign_defaults/2`) or prefers the host-only external-script route.
   - **Resolved:** take the one-line library change — `assign_new(socket, :csp_nonce, fn -> nil end)` in `BookLive.assign_defaults/2`. It keeps the inline theme script (and its no-flash behavior), it is inert when no host assigns a nonce, and it is the foundation for the documented `csp_nonce_assign_key` router option later. Plan 24-02 implemented it and proved the dead render adopts the host nonce (goal unchanged: nonce CSP enforced, zero clean-load violations).

2. **Does `setup-beam` inside the pinned Playwright container work on hosted runners?**
   - What we know: container jobs mount the tool cache at `/__t`, `HOME` at `/github/home`; the image runs as root and includes `curl`, `wget`, `git`, `zstd`; `erlef/setup-beam` downloads glibc builds.
   - What's unclear: the first hosted run is the only receipt; local `act` cannot run the pinned amd64 container (recorded Phase 23 stop).
   - **Resolved:** keep the locked job shape, run the exact affected steps locally (`bin/verify_e2e` on the host) and let the first hosted run be the receipt. Two container fixes were needed before the green run: `ImageOS: ubuntu24` so `erlef/setup-beam` can map a target OS, and `unzip` in the apt step so it can install Elixir. Hosted run 50552380412 then passed with the `e2e` job green; a failure would have been `fail` in the ledger with the run link, not a lowered gate.

3. **Does `within(... enter-frame ...)` survive the `assert_has` `visible=true` concatenation for a hidden target?**
   - What we know: `found?` appends `visible=true` after the within scope; hidden regions are invisible by design.
   - What's unclear: nothing for hidden regions — they are excluded by rule.
   - **Resolved:** never assert hidden regions; use `evaluate`. Plan 24-03 and 24-04 read `#workbench-event-log`, computed styles and the iframe `src` history through `evaluate` from the parent.

4. **Should the operator host's `FablebookCanvas` copy also gain navigation interception?**
   - What we know: CONTEXT scopes FIDEL-05 to `hosts/vanilla`; the operator copy has the full status protocol and no browser navigation proof.
   - What's unclear: whether the divergence is acceptable product-wise.
   - **Resolved:** keep vanilla-only for this phase and record the operator divergence in the ledger's `not-run` notes; the install/DX follow-up owns a single shipped hook. ADR 0020's Phase 24 amendment records the absent library registration and the installer follow-up.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / OTP | Host compile and test | ✓ | 1.20.4 / OTP 29.1.2 | Floor lane 1.18.5 / OTP 27 is not used by the e2e job (it uses the root `.tool-versions`) |
| Node.js | Playwright driver | ✓ (local) | v26.10.0 | Container image installs Node 24 from NodeSource |
| npm | Playwright package install | ✓ (local) | 11.19.1 | — |
| Chromium 1248 | Browser proofs | ✓ (local cache) | `~/Library/Caches/ms-playwright/chromium-1248` | Container ships browsers at `/ms-playwright` |
| Docker | Digest re-confirmation | ✓ | `docker buildx imagetools inspect` succeeded | Recorded Phase 23 receipt |
| Pinned Playwright container | Hosted e2e | not exercised locally (recorded `act` stop) | amd64 and arm64 manifests exist; digest verified | Hosted CI is the receipt |
| `make` / `gcc` | `lazy_html` fallback build | ✗ in image | — | `apt-get install build-essential` step |
| `git` / `curl` / `wget` / `zstd` | checkout, setup-beam | ✓ in image | — | — |

**Missing dependencies with no fallback:**
- Hosted runner access for the container receipt (the phase's FIDEL-07 evidence depends on it).

**Missing dependencies with fallback:**
- Local container run: not possible under the recorded `act` stop; use `bin/verify_e2e` locally for the browser proofs and hosted CI for the container receipt.

## Validation Architecture

> `workflow.nyquist_validation` is `true` in `.planning/config.json`, so this section is required.

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit + `phoenix_test_playwright == 0.19.0` (host `:test` only) |
| Config file | `hosts/vanilla/config/test.exs`, `hosts/vanilla/test/test_helper.exs` |
| Quick run command | `cd hosts/vanilla && FABLEBOOK_E2E=1 PORT=4017 MIX_ENV=test mix test --only browser --warnings-as-errors` |
| Full suite command | `bin/verify_e2e` |
| Root contract command | `mix test test/contract/ci_shape_test.exs test/contract/ci_scripts_test.exs test/fablebook/install_docs_test.exs test/contract/canvas_containment_pins_test.exs` |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| FIDEL-03 | Canvas response carries the nonce policy; the nonce on the inline script matches the header; the plug is a no-op when the gate is off | unit/integration (ConnCase) | `cd hosts/vanilla && MIX_ENV=test mix test test/vanilla_web/canvas_csp_test.exs` | ❌ Wave 0 |
| FIDEL-03 | The dead render adopts a host-assigned `:csp_nonce` and leaves it nil when unset | unit (root suite) | `mix test test/fablebook/book_live_csp_nonce_test.exs` (new file) | ❌ Wave 0 |
| FIDEL-03 | Parsed `app.css`, computed `text-lg`/`font-semibold`, host font stack on the canvas body, zero `securitypolicyviolation`, script-src positive control | browser | `mix test --only browser` (`canvas_browser_fidelity_test.exs`) | ❌ Wave 0 |
| FIDEL-04 | `raises` shows `[data-canvas-error][data-error-type="render_failed"]` inside its own document; a `mutation` Scenario's count/host class stay inside; UI catalog and sibling canvas stay live | browser | `mix test --only browser` (`canvas_browser_containment_test.exs`) | ❌ Wave 0 |
| FIDEL-05 | Link click and form submit leave the canvas URL unchanged; `#workbench-event-log` records "Would navigate to /somewhere" and "/submitted" | browser | `mix test --only browser` (`canvas_browser_navigation_test.exs`) | ❌ Wave 0 |
| FIDEL-06 | `fablebook:canvas` ready postMessage recorded; `#canvas-probe` click reaches `#workbench-event-log` as "Event recorded: canvas_probe" | browser | `mix test --only browser` (`canvas_browser_fidelity_test.exs`) | ❌ Wave 0 |
| FIDEL-07 | `e2e` job admitted by the shape contract, digest-pinned image, timeout, `ci-gate` needs derived, line cap | contract | `mix test test/contract/ci_shape_test.exs test/contract/ci_scripts_test.exs` | ✅ existing (no edit needed) |
| FIDEL-07 | The exact-head hosted run's critical path is measured and recorded | manual/recorded | `gh run view <id> --json jobs` + `24-VERIFICATION.md` / evidence file | ❌ Wave 0 (evidence file) |
| FIDEL-08 | Eight-row ledger with `pass`/`fail`/`not-run` and hosted links | manual/recorded | review of `24-VERIFICATION.md` | ❌ Wave 0 (ledger) |

### Sampling Rate
- **Per task commit:** `cd hosts/vanilla && MIX_ENV=test mix compile --warnings-as-errors` and the focused `mix test --only browser` file being edited.
- **Per wave merge:** `bin/verify_e2e` locally (node + Chromium 1248 present) plus the root contract tests above.
- **Phase gate:** `bin/verify_e2e` green locally, then the exact-head hosted `e2e` job green and `ci-gate` green.

### Wave 0 Gaps
- [ ] `hosts/vanilla/test/vanilla_web/canvas_csp_test.exs` — FIDEL-03 header/nonce/gate proof (ConnCase, `System.put_env`/`on_exit` restore).
- [ ] `lib/fablebook/book_live.ex` — `assign_new(:csp_nonce, fn -> nil end)` in `assign_defaults/2`, covered by a new root-suite `test/fablebook/book_live_csp_nonce_test.exs` (dead render with and without a conn nonce).
- [ ] `hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs` — FIDEL-03 + FIDEL-06 + reload row 8.
- [ ] `hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs` — FIDEL-04.
- [ ] `hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs` — FIDEL-05.
- [ ] A Wave 0 smoke test (can be folded into the fidelity module): `visit` the UI catalog, wait for the `fablebook:canvas` ready message, `within(... enter-frame ...)` `assert_has("#canvas-screen")`, and `click` one element. This resolves A3 before the rest of the suite is written.
- [ ] `hosts/vanilla/test/support/adversarial/probe.ex` — `mutation` and `navigation` Scenarios.
- [ ] `bin/verify_e2e` (100755).
- [ ] `24-VERIFICATION.md` — eight-row ledger.

## Security Domain

`security_enforcement` is enabled with ASVS level 1.

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | The UI catalog is dev-only (`dev_routes`); no auth surface is added. |
| V3 Session Management | no | No new session state; the existing cookie/signing salts are generator output. |
| V4 Access Control | yes | The signed canvas topic token (`CanvasToken`, 300 s, `fbt` query key) gates event broadcast; the CSP keeps `frame-ancestors 'self'` and adds `frame-src 'self'`. |
| V5 Input Validation | yes | `fablebook_navigate` accepts only `path` as a bounded string; `CanvasLog` clips to 256 bytes / 4096-byte payload; no server-side navigation is performed from it. |
| V6 Cryptography | yes | `Phoenix.Token` (existing) for the topic; `:crypto.strong_rand_bytes/1` for the nonce (operator precedent); no hand-rolled crypto. |

### Known Threat Patterns for this stack

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| XSS through Scenario markup or the event log | Tampering / Elevation | HEEx escaping; `CanvasLog` stores bounded strings; the nonce CSP blocks nonce-less inline script. |
| Cross-site WebSocket hijacking | Spoofing | `check_origin: true` compared against the endpoint `url` host; `connect-src 'self'` plus explicit loopback ws origins. |
| CSP bypass by the test harness | Elevation | `bypass_csp` is never set; init scripts run through the Playwright protocol, which is not subject to page CSP. |
| Open redirect / drive-by navigation | Tampering | The hook only *logs* a same-origin path; the server never navigates; the CSP keeps `form-action 'self'`. |
| Cross-document DOM leakage | Information disclosure | The proofs assert the parent document contains no canvas fixture nodes and the sibling document is unchanged. |

## Sources

### Primary (HIGH confidence)
- `phoenix_test_playwright` 0.19.0 tarball (`~/.hex/packages/hexpm/phoenix_test_playwright-0.19.0.tar`, extracted this session): `lib/phoenix_test/playwright.ex` (`evaluate/4` 1279, `unwrap/2` 1311, `within` 1341, `found?` 747, `visible=true` 765, `assert_path` retry 616), `lib/phoenix_test/playwright/case.ex`, `lib/phoenix_test/playwright/config.ex`, `README.md:310`, `CHANGELOG.md`.
- `playwright_ex` 0.16.0 tarball: `channels/browser_context.ex` (`add_init_script/2` 399, `source:` 368-372, `new_page/2` 141), `channels/frame.ex` (`evaluate` 208, `wait_for_function` 1326, `wait_for_selector` 443), `event_waiter.ex:23-25,79`, `periphery/channel.ex` (default connection), `selector.ex` (`concat/2`).
- `phoenix_test` 0.14.0 tarball: `lib/phoenix_test/session_helpers.ex` (`within/3`, `scope_selector/2`).
- Playwright v1.64.1 source: `packages/playwright-core/src/server/frames.ts:1209,1256,1353` (chained selector resolution), `utils/docker/Dockerfile.noble` (base `ubuntu:noble`, `PLAYWRIGHT_BROWSERS_PATH=/ms-playwright`, Node 24 via NodeSource, apt list without `build-essential`/`make`/`gcc`).
- In-repo sources read this session: `hosts/vanilla/lib/vanilla_web/router.ex:4-10,29,41`; `hosts/vanilla/config/test.exs:6,8`; `hosts/vanilla/config/runtime.exs:24`; `hosts/vanilla/test/test_helper.exs:1`; `hosts/vanilla/mix.exs:54-58,91-95`; `hosts/vanilla/lib/vanilla_web/components/layouts/root.html.heex:8-11`; `hosts/vanilla/lib/vanilla_web/components/core_components.ex:326`; `hosts/vanilla/lib/vanilla_web/endpoint.ex`; `hosts/vanilla/assets/css/app.css` (`@source` list); `hosts/vanilla/assets/js/app.js`; `hosts/operator/priv/static/assets/app.js:2-13,226-231,258-270`; `hosts/operator/lib/operator_host.ex:60-78`; `lib/fablebook/book_live.ex:190-212,750-758,930-965`; `lib/fablebook/canvas_log.ex:32,61-63`; `lib/fablebook/canvas_token.ex`; `lib/fablebook/router.ex:31,158`; `.github/workflows/ci.yml:180`; `.github/actions/setup/action.yml`; `bin/verify_vanilla_host`; `bin/verify_ci_hosts`; `test/contract/ci_shape_test.exs:12-13,543-548,569-575,761-782`; `test/contract/ci_scripts_test.exs`; `test/contract/canvas_containment_pins_test.exs`; `test/fablebook/install_docs_test.exs`; `hosts/vanilla/test/vanilla_web/canvas_{route,containment,events}_test.exs`; `docs/adr/0011-browser-runner.md`, `docs/adr/0020-host-apps-dogfood.md`, `docs/adr/0003-iframe-canvas-through-host-pipeline.md`; `.planning/phases/23-…/evidence/23-spike-criteria.md`, `23-spike-vanilla.patch`, `23-02-hosted-receipt.md`; `.planning/VERIFICATION.md`, `.planning/CI-PERFORMANCE.md`.
- Phoenix 1.8.16 source in `hosts/vanilla/deps`: `lib/phoenix/controller.ex:1410-1427` (stock CSP), `lib/phoenix/endpoint/supervisor.ex:240-260,377-400` (`url` assembly, `check_origin` default), `lib/phoenix/endpoint.ex:963-968` (`check_origin` semantics).
- Plug source in `hosts/vanilla/deps`: `lib/plug/conn.ex:913-922` (`put_resp_header` replaces).
- Phoenix LiveView 1.2.16 source in `hosts/vanilla/deps`: `lib/phoenix_live_view/static.ex:136-150` (`assign_new: {conn.assigns, []}`), `lib/phoenix_live_view/utils.ex:46-68` (lazy `assign_new/3`), `lib/phoenix_live_view/renderer.ex:68-126` (layout receives only `socket.assigns`).

### Secondary (MEDIUM confidence)
- Playwright Docker docs (`https://playwright.dev/docs/docker`): "This image includes the Playwright browsers and browser system dependencies"; "The Playwright package/dependency is not included in the image".
- WebSearch on container-job tool cache mounts (`/__t`, `HOME=/github/home`, root-writable) — used only for A1.

### Tertiary (LOW confidence)
- Hosted `setup-beam` behavior inside this specific image (A1) and the npm postinstall browser-revision match (A2): no local receipt; the first hosted run decides them.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — versions, digests and package sources verified with tools this session; the Phase 23 owner approval covers legitimacy.
- Architecture: HIGH — every API call and contract rule cited to the pinned package source or the in-repo contract.
- Pitfalls: HIGH — each pitfall traces to a specific line in the pinned source or a contract rule; A1–A7 are the runtime-dependent claims and each has a named resolution or Wave 0 smoke.
- Hosted container behavior: MEDIUM — `setup-beam` and the npm/browser revision match are unmeasured until the first hosted run.

**Research date:** 2026-12-19
**Valid until:** 2027-01-18 for the API/contract findings; re-confirm the container digest and the two MEDIUM hosted facts on the first e2e run (any `phoenix_test_playwright` or Playwright bump invalidates Patterns 1–4).

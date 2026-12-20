# Phase 23 browser runner spike - criteria ledger

- **Tested commit:** `571d02f8465350b6960edf47064073328cd222f8`
- **Runner:** `phoenix_test_playwright == 0.19.0` (resolves `playwright_ex` 0.16.0, `phoenix_test` 0.14.0), npm `playwright@1.64.1`, Chromium revision 1248 (Chrome for Testing 156.0.8078.4, cached)
- **Machine:** Darwin arm64 (Apple Silicon); Node v26.10.0; Elixir 1.20.4 / OTP 29
- **Command:** `PORT=4017 MIX_ENV=test mix test test/spike_runner_test.exs` in `hosts/vanilla`
- **Workaround lines:** 5 (against the 50-line reversal budget; `grep -c '# workaround' hosts/vanilla/test/spike_runner_test.exs`)
- **Evidence:** `23-spike-run.log` (scrubbed full run). Every `pass` row cites its `SPIKE|<row>|pass` line.

## Criteria

| # | Criterion | Verdict | Reason | Evidence |
|---|-----------|---------|--------|----------|
| C1 | Canvas navigation: workbench iframe src then the canvas top-level | pass | A real browser loaded `/dev/fablebook`, read `iframe#book-canvas` src `/dev/fablebook/canvas/vanilla/adversarial/ok_control?fbt=...`, and the canvas page rendered `#canvas-screen` with text "probe ok"; the unavailable panel was absent | `SPIKE\|C1\|pass` in `23-spike-run.log` |
| 1 | ARIA snapshot access | not-run | Not needed for containment (FIDEL-02 scope) | - |
| 2 | Byte-identical screenshots in the pinned container | not-run | Visual baselines are out of scope for this phase | - |
| 3 | `securitypolicyviolation` listener installed before navigation | pass | The init script installed before the first navigation; the clean canvas load recorded zero violations; a provoked `<base href="https://example.invalid/">` recorded `["base-uri"]` under the stock header `base-uri 'self'; frame-ancestors 'self';` | `SPIKE\|3\|pass` in `23-spike-run.log` |
| 4 | WebSocket frame byte counts | not-run | Dropped by OPEN-QUESTIONS Q9; PERF-03 is measured server-side | - |
| 5 | axe injection under a strict nonce CSP | not-run | axe is not part of FIDEL-03 to FIDEL-06 | - |
| 6 | Sharding | not-run | Out of scope for this phase | - |
| 7 | Media emulation (reduced motion, forced colors, contrast) | not-run | Out of scope for this phase | - |
| 8 | Per-rendition viewport | not-run | Out of scope for this phase | - |
| 9 | Use from a Mix task with a non-test endpoint | not-run | Not exercised; the spike ran under `MIX_ENV=test` | - |
| 10 | Availability of the optional dependency in dev | not-run | The spike used `only: :test`; the dev environment was not exercised | - |
| 11 | Remote Playwright server (`ws_endpoint`, `websockex`) | not-run | Not exercised; the fallback is documented only | - |
| 12 | Apple Silicon determinism | not-run | No screenshots were taken | - |
| 13 | Probe injection with `bypass_csp` left false | not-run | The init script ran with `bypass_csp` never set, but the probe itself was not injected | - |
| C2 | Hook mount | pass | The throwaway `FablebookCanvas` registration set `data-spike-mounted="true"` on `#canvas-screen` after the LiveSocket connected | `SPIKE\|C2\|pass` in `23-spike-run.log` |

## Findings for Phase 24

- **Stock CSP text:** the vanilla host returns Phoenix's stock `base-uri 'self'; frame-ancestors 'self';`. There is no nonce CSP at this commit; FIDEL-03 must settle whether a strict nonce CSP is added. The listener is observable against the stock `base-uri` directive.
- **Hook registration status:** `FablebookCanvas` is not registered in `hosts/vanilla` (it is defined only in `hosts/operator/priv/static/assets/app.js`). The throwaway registration mounted successfully once added to the host's `hooks` object.
- **Asset build:** `MIX_ENV=test mix assets.setup` and `mix assets.build` succeeded (tailwind 4.3.3, esbuild 0.25.4); the built bundle at `priv/static/assets/js/app.js` contained the throwaway hook.
- **pnpm versus the installed-driver path:** `pnpm` is an asdf shim with no version set on this machine. npm installed `playwright@1.64.1` into `hosts/vanilla/assets/node_modules`; the runner uses `./assets/node_modules/playwright/cli.js`.
- **Port conflict:** `config/runtime.exs` unconditionally overrides the endpoint port from the `PORT` environment variable (default 4000). Port 4000 is held by Docker on this machine, so the spike ran with `PORT=4017`. The `port: 4017` set in `config/test.exs` is overridden by `runtime.exs`; the effective control is the `PORT` env var.
- **Iframe `contentDocument` observation:** the same-origin iframe's `contentDocument` was reachable from the workbench page and contained `#canvas-screen` (`child_document_screen=true`). This answers the research's open question: child-frame observation works through the parent page's JS without a dedicated frame helper.
- **Signed canvas token in the src:** the iframe src carries a signed canvas token as a query parameter (`?fbt=...`). The canvas-path regex still matches because the token sits in the last path segment's query string.
- **Second unregistered hook:** the workbench page logs `unknown hook found for "FablebookCopyScenario"` — another hook defined only in the operator host. Not in scope for this phase, but a Phase 24 note for the vanilla host.

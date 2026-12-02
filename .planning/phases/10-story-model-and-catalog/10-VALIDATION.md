---
phase: "10"
slug: "story-model-and-catalog"
status: in_progress
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-01"
---

# Phase 10 — Validation Strategy

> Per-phase validation contract for Story declarations, Catalog behavior, compatibility, and preservation of delivered Book/bundle behavior.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (existing Mix projects) |
| **Config** | Root `mix.exs`, `hosts/operator/mix.exs`, `.github/workflows/ci.yml` |
| **First focused run** | After task 10-01-01 creates the fixture: `(cd hosts/operator && env -u FABLEBOOK_FLOOR MIX_ENV=test mix test test/catalog_reload_test.exs --warnings-as-errors)` and the task's explicit floor invocation below. |
| **Full project run** | `mix ci` from repository root, plus the host, production-boundary, compatibility, browser, and hosted-delivery checks in the plans. |
| **Feedback objective** | Aim for focused checks under 120 seconds; measure during execution. The existing 420-second PR CI p50 is an objective, not a release gate. |

Existing host/bundle command, from `hosts/operator`: `env MIX_ENV=test mix test test/bundle_test.exs test/operator_host_test.exs --warnings-as-errors`.

Existing production-boundary command, from repository root: `bin/verify_operator_host_prod`.

No standalone Wave 0 is planned. Each new test file or helper is created by its owning task and run at that task boundary. Planning has not executed app tests, builds, listeners, or browser checks; the `[VALIDATED: bash -n exit 0]` notes only establish that the command text parses as shell syntax.

## Sampling Rate and Lane Rules

- Run the exact focused command from each task's `<automated>` block after that task creates or extends its target. Those commands are copied into the task map below.
- At each plan boundary run the listed regression commands for every touched surface. Plan 10-05-02 owns final `mix ci`, performance rerun, production exclusion, and integrated event/reload checks.
- `ComponentInfo` runs against the current core/latest and floor locks, then the isolated upstream LiveView canary. Confirm actual loaded versions inside each lane. The canary must record a full upstream SHA and leave repository pins and lockfiles unchanged.
- Catalog uses the accepted `Fablebook.Telemetry.span/3` → `:telemetry.span/3` path. Its callback contains reader failures as closed typed results, so Catalog's reachable lifecycle is one `:start` plus one safe `:stop` with `outcome: :error`; test that raw exception terms never escape. The generic `:exception` terminal remains available to other spans whose callbacks raise.
- The connected floor test uses the signed LiveView channel in process with `server: false`; it must not start an HTTP listener. Core owns the loopback browser review. Keep the Phoenix `>= 1.8.17` floor and all current pins.
- Hosted CI receipts must match the reviewed PR head. Preserve the recorded local `act` no-retry stop.
- Keep the browser review as a human check: automated markup assertions do not establish actual layout, keyboard behavior, overflow, zoom, or visible recovery guidance.

## Per-Task Verification Map

Commands and ownership match the current five plans. “Created by task” means the target does not exist yet at plan time; it is created or extended before that task runs its command. Existing regression targets are identified separately. Plans 10-01 through 10-04 have passed their focused core/floor gates and production boundary checks. Plan 10-05's local core/floor gates and isolated upstream canary pass; exact-head hosted CI and canary remain pending after the contract-guard correction.

| Task | Wave | Requirement coverage | Threat refs | Observable behavior | Test type | Exact task-boundary command | Test target provenance | Result |
|------|------|----------------------|-------------|----------------------|-----------|---------------------------|-------------------------|--------|
| 10-01-01 | 1 | CORE-04, REG-01 | T-10-02 | A held Book refreshes once after successful changed compilation and not after no-op, rejected, failed, or withheld completion; URL and channel survive. | Connected reload integration; core and floor | `(cd hosts/operator && env -u FABLEBOOK_FLOOR MIX_ENV=test mix test test/catalog_reload_test.exs --warnings-as-errors) && (cd hosts/operator && env ASDF_ELIXIR_VERSION=1.18.5-otp-27 ASDF_ERLANG_VERSION=27.3.4.9 FABLEBOOK_FLOOR=1 MIX_ENV=test asdf exec mix test test/catalog_reload_test.exs --warnings-as-errors) && bin/verify_operator_host_prod` | `catalog_reload_test.exs` created by this task | Pass — core/floor reload and regression suites; production boundary |
| 10-01-02 | 1 | CORE-04, REG-01 | T-10-01, T-10-02 | Compiled namespace identities and stable route aliases resolve deterministically; route patches reuse the mounted Catalog. | Catalog unit and connected host integration | `mix test test/fablebook/catalog_test.exs --warnings-as-errors && (cd hosts/operator && env MIX_ENV=test mix test test/catalog_reload_test.exs --warnings-as-errors) && (cd hosts/operator && env MIX_ENV=test mix test test/bundle_test.exs test/operator_host_test.exs --warnings-as-errors)` | Catalog test created by this task; reload test from 10-01-01; host/bundle tests already exist | Pass — core/floor catalog tests and 34-test host suites |
| 10-01-03 | 1 | PERF-01 | T-10-03 | Real 500/5,000 Scenario Catalogs meet median and ratio limits, and scoped tracing detects no `Elixir.Code` calls plus catches a positive control. | Performance and trace contract | `mix test test/fablebook/catalog_performance_test.exs --warnings-as-errors` | Performance test created by this task | Pass — core/floor medians and Code-call sensitivity control |
| 10-02-01 | 2 | CORE-01, CORE-02, CORE-03 (citation shape), REG-01 | T-10-04, T-10-05 | Typed Story declarations compile; single and multi-job citation shapes pass, malformed members fail at source, and existing Book identities remain usable. | Compile/unit and host regression | Core/floor `story_test.exs`; core/floor reload, bundle, and operator-host suites; `bin/verify_operator_host_prod` | Story test created by this task; Plan 10-01 fixture sources updated to use typed Story subjects | Pass — 4 Story tests, 34 host/reload/bundle tests, Catalog/performance 6 and 10 tests in core/floor respectively; production boundary passed |
| 10-02-02 | 2 | CORE-01, CORE-03 (shape only), CORE-07, TEL-03 | T-10-04 | Page-only Books return their Page without a subject or Scenario; subject validation and duplicate ownership fail deterministically before reload publication. | Compile integration, diagnostics, reload | `mix test test/fablebook/story_test.exs --warnings-as-errors && (cd hosts/operator && env MIX_ENV=test mix test test/catalog_reload_test.exs --warnings-as-errors)` | Story test extended by this task; reload test from 10-01-01 | Pass — Story/Catalog/performance contracts passed in core/floor; full 39-test host suites include real compiler and connected reload checks |
| 10-02-03 | 2 | CORE-02, REG-01 | T-10-05 | Data and template Scenarios render through Canvas; plain text escapes, rich slots retain order, and fixed bundle output remains stable. | Rendering integration and regression | `mix test test/fablebook/story_test.exs --warnings-as-errors && (cd hosts/operator && env MIX_ENV=test mix test test/bundle_test.exs test/operator_host_test.exs --warnings-as-errors)` | Story test extended by this task; host/bundle tests already exist | Pass — Story/Catalog/performance contracts and full 39-test host suites passed in core/floor; production boundary passed both lanes |
| 10-03-01 | 2 | CORE-05, REG-01 | T-10-06 | One adapter reads real Phoenix declarations and keeps the fixed bundle contract independent. | Component contract and regression | `mix test test/fablebook/component_info_test.exs --warnings-as-errors && (cd hosts/operator && env MIX_ENV=test mix test test/bundle_test.exs test/operator_host_test.exs --warnings-as-errors)` | ComponentInfo test created by this task; host/bundle tests already exist | Pass — 8 adapter tests and 39 host/reload/bundle tests in core and floor; fixed bundle golden unchanged |
| 10-03-02 | 2 | CORE-05, COMPAT-01 | T-10-06 | Candidate precedence uses declaration-backed values only; reflection failures remain component-scoped and safe. | Component contract and injected failures | `mix test test/fablebook/component_info_test.exs --warnings-as-errors` | ComponentInfo test extended by this task | Pass — 8 adapter tests in core and floor, including default/examples/values, false/nil, failure tags, exact component fallback scope, malformed reflection and fallback bounds |
| 10-03-03 | 2 | COMPAT-01 | T-10-07 | The same contract runs on actual core/latest, floor, and isolated upstream LiveView; canary records SHA and generator, repository pins remain unchanged. | Core/floor lanes, canary, CI-shape contract | `bin/lane core test test/fablebook/component_info_test.exs --warnings-as-errors && bin/lane floor test test/fablebook/component_info_test.exs --warnings-as-errors && bin/verify_component_info_canary && mix test test/contract/ci_shape_test.exs` | Canary helper created by this task; ComponentInfo and CI-shape tests exist by dependency | Pass — 8 core, 8 floor, and 8 upstream tests; LiveView SHA `2dd7db68925b48cbb2f15accd2af179d266aa719`, phx_new 1.8.17; repository locks unchanged |
| 10-04-01 | 3 | CORE-04, CORE-05, CORE-06, REG-01 | T-10-10 | The real Book shows ordered tiers, Sections, separate Foundations, grouped stable Scenario links, and read-only Unstoried rows. | Host UI and bundle integration | `(cd hosts/operator && env MIX_ENV=test mix test test/catalog_ui_test.exs --warnings-as-errors) && (cd hosts/operator && env MIX_ENV=test mix test test/bundle_test.exs test/operator_host_test.exs --warnings-as-errors)` | UI test created by this task; host/bundle tests already exist | Pass — 8 UI tests plus 33 host/bundle tests in core and floor; production boundary passed |
| 10-04-02 | 3 | CORE-05, CORE-06, TEL-02, REG-01 | T-10-08, T-10-09 | Empty states and stale selections use exact guidance; a failure fallback only affects its own component and socket and rejects stale or forged input. | Connected host UI and reload integration | `(cd hosts/operator && env MIX_ENV=test mix test test/catalog_ui_test.exs --warnings-as-errors) && (cd hosts/operator && env MIX_ENV=test mix test test/catalog_reload_test.exs --warnings-as-errors)` | UI test extended by this task; reload test from 10-01-01 | Pass — 8 UI and 6 reload tests in core and floor; connected form change updates one of two LiveViews; forged/stale events and reload clearing pass |
| 10-04-03 | 3 | CORE-04, CORE-06, COMPAT-01, REG-01 | T-10-10 | Fresh core browser evidence covers current layout, keyboard, overflow, route continuity and failure states; floor coverage remains listener-free. | Browser review, host regression, production boundary | `(cd hosts/operator && env MIX_ENV=test mix test test/catalog_ui_test.exs --warnings-as-errors) && (cd hosts/operator && env MIX_ENV=test mix test test/bundle_test.exs test/operator_host_test.exs --warnings-as-errors) && bin/verify_operator_host_prod` | UI test from 10-04-01; existing host/bundle and production checks; human receipt in `10-BROWSER-REVIEW.md` | Original live layout/keyboard/route measurements are recorded. Final heading and typography corrections pass markup/CSS tests; a fresh browser launch failed in the restricted workspace, so current screenshots and keyboard recapture remain unavailable. The 48-test host suite and production boundary pass in both lanes. |
| 10-05-01 | 4 | TEL-01, TEL-03, REG-01 | T-10-11, T-10-12 | A Catalog load emits one ordered start/stop pair with a matching safe ID; reader failures become typed results and route patches do not rebuild. | Telemetry/error contracts and connected reload | `mix test test/fablebook/telemetry_test.exs test/fablebook/error_test.exs --warnings-as-errors && (cd hosts/operator && env MIX_ENV=test mix test test/catalog_reload_test.exs --warnings-as-errors)` | Telemetry and error tests created by this task; reload test from 10-01-01 | Local pass — 13 telemetry/error/performance tests and 7 reload tests in core and floor; exact-candidate hosted gates pending |
| 10-05-02 | 4 | TEL-01, TEL-02, PERF-01, COMPAT-01, REG-01 | T-10-11, T-10-12, T-10-13 | Independent traces compare the full scoped Fablebook namespace with the exact Catalog start/stop set, exercise wrong-prefix sensitivity, and check privacy, outcomes and build counts; remaining project gates stay green. | Integrated telemetry, performance, host, production and CI | `mix test test/fablebook/telemetry_test.exs test/fablebook/error_test.exs test/fablebook/catalog_performance_test.exs --warnings-as-errors && (cd hosts/operator && env MIX_ENV=test mix test test/catalog_reload_test.exs --warnings-as-errors) && (cd hosts/operator && env MIX_ENV=test mix test test/bundle_test.exs test/operator_host_test.exs --warnings-as-errors) && bin/verify_operator_host_prod && mix ci` | Tests/helpers from prior tasks; existing host/bundle and production checks | Final local candidate `a636b7f`: core `mix ci` 506 passed / 10 excluded; floor suite 516 passed / 7 excluded; 48 host tests passed in each lane; production boundary passed in core and floor. The local upstream canary and hosted dispatch on `db3f` remain historical; exact-head PR CI and canary are required after the pending candidate push. The `test/contract/` guard file remains unchanged. |

## Manual-Only Verification

| Behavior | Requirement | Why manual | Instructions |
|----------|-------------|------------|--------------|
| Current local browser review of changed navigation and states | CORE-04, CORE-05, CORE-06, REG-01 | Markup tests cannot establish current layout, text zoom, keyboard interaction, overflow, or visible recovery guidance. | Follow task 10-04-03 in the core/dev host only. Record the exact checkout, loaded Phoenix/LiveView versions, route, port, and evidence in `10-BROWSER-REVIEW.md`. Inspect 320, 375, 768 and 1280px widths; actual 200% zoom or a measured text-size simulation; keyboard order and native activation; focus visibility; page overflow and long labels; empty and reflection-failure states; stale URL; grouped and direct links; selection cues; and Canvas guidance. Floor runs stay listener-free. Close the task-owned process and temporary profile. |

## Validation Sign-Off

- [ ] All 14 task commands are run at their task boundary and results recorded.
- [ ] No task skips focused verification; later plans repeat reload, performance, and regression checks where their surfaces change.
- [ ] Core/latest, floor, and exact-SHA upstream canary results are independently identified.
- [ ] Browser receipt includes the final candidate's current interaction and layout evidence; latest capture attempt is documented, but no browser launched in this restricted workspace.
- [ ] Exact reviewed-head hosted CI receipt is green; preserve the local `act` no-retry stop.
- [ ] Focused feedback latency is measured; no watch-mode commands are used.
- [ ] Set `nyquist_compliant: true` only after required automated and manual evidence is complete.

**Approval:** pending

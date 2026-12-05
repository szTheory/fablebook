---
phase: "12"
slug: "controls-and-url-state"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-04"
---

# Phase 12 — Validation Strategy

> Phase validation strategy and evidence. All planned task selectors ran, and the validation audit below found no coverage gaps.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit, StreamData properties, Phoenix LiveViewTest, and Muex mutation testing |
| **Config file** | `mix.exs`, `test/test_helper.exs`, `test/mutation_floor.exs` |
| **Quick run command** | Focused `mix test` selectors for the changed Cast, URLState, LiveView, and contract-boundary tests; exact selectors are assigned in the plans |
| **Full suite command** | `mix ci` plus the required hosted core and floor CI lanes |
| **Estimated runtime** | Focused selectors target under 30 seconds; full CI is roughly 10–14 minutes based on `.planning/CI-PERFORMANCE.md` |

## Sampling Rate

- **After every task commit:** Run the plan's focused ExUnit selector for the changed boundary; run required format, compile, lint, security, and mutation checks when their owning task changes those artifacts.
- **After every plan wave:** Run the plan's complete local validation command and review the exact diff for contract-test separation.
- **Before `$gsd-verify-work`:** Required CI must be green for the exact reviewed PR head; local results do not replace hosted receipts.
- **Max feedback latency:** 30 seconds for focused tests; full CI is an explicit end-of-wave and delivery check.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Exact focused selector/command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|------------------------------|-------------|--------|
| 12-01-T1 | 12-01 | 1 | CTRL-01, CTRL-03 | T-12-01 | A declared binary control name is resolved against compiled metadata; only accepted string values reach URL and Canvas. | unit + connected LiveView tracer | `cd hosts/operator && env MIX_ENV=test mix test test/controls_tracer_test.exs` | ✅ | ✅ green |
| 12-01-T2 | 12-01 | 1 | CTRL-01 | T-12-01, T-12-02 | All declared types enforce UTF-8 byte limits and typed errors; invalid drafts remain separate from accepted Canvas/URL state. | unit/property + LiveView | `bin/lane core test test/fablebook/controls/cast_test.exs` | ✅ | ✅ green |
| 12-01-T2 | 12-01 | 1 | CTRL-01 | T-12-01, T-12-02 | The selected compiled Scenario alone receives accessible controls; empty and invalid states retain the approved Canvas behavior. | connected LiveView + responsive contract | `cd hosts/operator && env MIX_ENV=test mix test test/controls_control_test.exs` | ✅ | ✅ green |
| 12-02-T1 | 12-02 | 2 | CTRL-03, SEC-01 | T-12-03, T-12-04 | Fixed URL keys remain canonical; malformed, duplicate, invalid UTF-8, partial, non-finite, and over-limit `o` values are typed and atomic. | unit/property | `bin/lane core test test/fablebook/url_state_test.exs` | ✅ | ✅ green |
| 12-02-T2 | 12-02 | 2 | CTRL-03, SEC-01 | T-12-03, T-12-04, T-12-05 | Real `handle_params/3` keeps the base Scenario on invalid URL state, escapes hostile text, and restores exact valid state through history. | connected LiveView + history | `cd hosts/operator && env MIX_ENV=test mix test test/controls_url_test.exs test/controls_control_test.exs test/controls_tracer_test.exs test/catalog_ui_test.exs test/catalog_reload_test.exs` | ✅ | ✅ green |
| 12-03-T1 | 12-03 | 3 | CTRL-06 | T-12-06 | The fixed serializer emits only accepted typed values or compiled presets and safely escapes source literals. | unit | `bin/lane core test test/fablebook/controls/draft_scenario_test.exs` | ✅ | ✅ green |
| 12-03-T2 | 12-03 | 3 | CTRL-06, SEC-01 | T-12-06, T-12-07 | Invalid draft text is excluded and clipboard feedback is accessible; copy source has no calls to the test's listed side-effect modules, and the scoped browser hook has none of its listed storage/network/download APIs. | connected LiveView + scoped side-effect contract | `cd hosts/operator && env MIX_ENV=test mix test test/controls_copy_test.exs` | ✅ | ✅ green |
| 12-03-T3 | 12-03 | 3 | CTRL-06 | T-12-07 | The entire generated source remains selectable within its labelled code block without truncation or page widening. | LiveView markup + style contract | `cd hosts/operator && env MIX_ENV=test mix test test/controls_copy_test.exs` | ✅ | ✅ green |
| 12-04-T1 | 12-04 | 4 | SEC-01 | T-12-08 | Warmed real callback/control paths preserve atom count; XSS stays escaped; Credo-ban removal negative controls fail. | StreamData property + new contract | `bin/lane floor test --warnings-as-errors --include prod_guard`; focused contract selector passed 82 tests | ✅ | ✅ green |
| 12-04-T1 | 12-04 | 4 | SEC-01 | T-12-08 | Connected host URL/control payloads cannot crash or create atoms and never render XSS as markup. | connected LiveView security | `hosts/operator/test/controls_security_test.exs` on core and floor selectors (38 each) | ✅ | ✅ green |
| 12-04-T2 | 12-04 | 4 | SEC-01 | T-12-09, T-12-SC | Each module has an independent 80% floor; Muex runs only weekly, by dispatch, or on release-please and fails the release gate below floor. | mutation testing + CI lane | `MIX_ENV=test elixir test/mutation_floor.exs` | ✅ | ✅ green |

## SEC-01 Evidence and Mutation Floors

SEC-01 has local boundary, Credo, and mutation evidence; its canonical status remains Pending until phase verification and hosted delivery pass. SEC-04 remains Pending and outside this phase.

| Module | Source selector | Initial floor | Scheduled invocation | Failure consequence |
|--------|-----------------|---------------|-----------------------|---------------------|
| `Fablebook.Controls.Cast` | `lib/fablebook/controls/cast.ex` | 80% minimum; may only increase | Weekly schedule, workflow dispatch, and release-please PR through `MIX_ENV=test elixir test/mutation_floor.exs` | Floor breach fails release-please nightly gate; ordinary PR jobs do not run Muex. |
| `Fablebook.URLState` | `lib/fablebook/url_state.ex` | 80% minimum; may only increase | Weekly schedule, workflow dispatch, and release-please PR through `MIX_ENV=test elixir test/mutation_floor.exs` | Floor breach fails release-please nightly gate; ordinary PR jobs do not run Muex. |

## Wave 0 Requirements

- [x] Add the planned focused tests for Cast, URLState, the real `BookLive.handle_params/3` path, control events, safe copy, and SEC-01 negative controls.
- [x] Keep `test/contract/**` changes separate from implementation changes in accordance with ADR 0021.
- [x] Add independent Cast and URLState Muex floors at 80% or higher; future changes may only increase them.
- [x] Preserve weekly/dispatch/release-only Muex execution and the ordinary-PR no-Muex boundary.

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Responsive Inspector and selected Canvas/media at 320px, 375px, 768px, 1279px, and 1280px, plus 200% text zoom | CTRL-01, CTRL-03, CTRL-06 | Browser bridge hung, CUA host unavailable, and local headless Chrome exited before capture | Open `/admin/dev/fablebook/book/operator/journey/scenario_controls?scenario=primary`; check no horizontal overflow, keep controls and selected Canvas reachable, and confirm any Canvas media stays visible. |

## Validation Sign-Off

- [x] All tasks have an automated verification command or a documented Wave 0 dependency
- [x] Sampling continuity: no 3 consecutive tasks without automated verification
- [x] Wave 0 covers all missing test references
- [x] No watch-mode flags
- [x] Focused feedback latency is at most 30 seconds
- [x] `nyquist_compliant: true` set after validation audit

**Approval:** automated coverage audit passed 2026-12-04; responsive viewport review remains a UAT backstop.

## Validation Audit 2026-12-04

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |

Follow-up 2026-12-04: the existing copy selector rejects direct or aliased calls to the explicit module list in the test: File and Erlang file modules; Repo/Ecto and database drivers; System/Port; HTTP clients; sockets; ETS/persistent_term; Agent/GenServer/Task; and every direct or aliased `Phoenix.PubSub` call except the existing `subscribe`. Its browser checks are scoped to `FablebookCopyScenario` and reject the named storage, network, cookie, Cache Storage, service worker, popup, and download APIs while allowing clipboard writes. The selector passed 6 tests. This is a regression guard for those listed APIs, not a general sandbox. The responsive Canvas/media viewport backstop remains manual.

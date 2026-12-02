---
phase: 10-story-model-and-catalog
plan: "01"
status: halted
subsystem: operator-host
tags: [phoenix, liveview, catalog, reload]
requires: [phase-8, phase-9]
provides: [signed-channel-transport-failure-receipt]
affects: [10-02, 10-03, 10-04, 10-05]
key-files:
  created: [".planning/phases/10-story-model-and-catalog/10-01-RELOAD-PROBE.exs"]
  modified: []
key-decisions:
  - "Stop at the documented ChannelTest transport boundary and keep dependent implementation closed."
duration: 5 min
completed: 2026-12-01
actuals:
  tokens: 1137
  tasks: 0
  commits: 0
  plan_head_before: b7f21a8d3ee30e85b45dfcb7b71eb777c8ed744a
  plan_head_after: b7f21a8d3ee30e85b45dfcb7b71eb777c8ed744a
---

# Phase 10 Plan 01 — Connected Book reload stopped at channel join

Both pinned lanes rendered the operator Book over the real endpoint and mounted its signed LiveView. Phoenix's documented ChannelTest join helper then terminated the connected process. No observing client survived to exercise a changed compile. The correlation between a validated compile and exactly one refresh remains unproven. All three tasks are unfinished and Plan 10-02 stays blocked.

## Reproduction and observed result

The [archived ExUnit probe](10-01-RELOAD-PROBE.exs) ran as `hosts/operator/test/catalog_reload_test.exs` on the reviewed checkout. The test copied the host and Fablebook into its own temporary directory, used task-owned build output and the lane's existing locked dependencies, and started the copied application with `MIX_ENV=test` and `server: false`. Each child VM checked its loaded Phoenix and LiveView versions and the selected lock filename. It fetched `/admin/dev/fablebook/book/operator`, read the root ID and signed session/static tokens, connected with the HTTP session, and joined the matching `lv:` topic. The test used no HTTP listener or browser.

| Lane | Invocation from the operator host | Observed result |
| --- | --- | --- |
| Core, Elixir 1.20.4 / OTP 29, Phoenix 1.8.17 / LiveView 1.2.14 | `env -u FABLEBOOK_FLOOR MIX_ENV=test mix test test/catalog_reload_test.exs --warnings-as-errors` | HTTP 200, socket connected, BookLive mounted and handled the Book URL. The subsequent socket lookup killed the channel. Exit 2. |
| Floor, Elixir 1.18.5 / OTP 27, Phoenix 1.8.17 / LiveView 1.2.9 | `env MIX_HOME="$HOME/.mix" ASDF_ELIXIR_VERSION=1.18.5-otp-27 ASDF_ERLANG_VERSION=27.3.4.9 FABLEBOOK_FLOOR=1 MIX_ENV=test asdf exec mix test test/catalog_reload_test.exs --warnings-as-errors` | The VM selected `mix.floor.lock` and reached the same HTTP, socket, mount and failure points. Exit 2. The initial shell invocation could not find Hex. Selecting the existing Mix home supplied it without an install. |
| Existing core host and bundle tests | `env -u FABLEBOOK_FLOOR MIX_ENV=test mix test test/bundle_test.exs test/operator_host_test.exs --warnings-as-errors` | Passed all 33 tests. These cover the delivered operator host and fixed bundle. |

After a successful protocol join, `Phoenix.ChannelTest.join/4` links the new PID and calls `Phoenix.Channel.Server.socket(pid)`. The resulting `GenServer.call(pid, :socket)` reaches `Phoenix.LiveView.Channel.handle_call/3`, which delegates the unrecognized request to the view. Both VMs reported `UndefinedFunctionError: Fablebook.BookLive.handle_call/3 is undefined or private`. The helper never returned a client socket for the first live patch.

The evidence-led correction considered was using the helper's underlying `Phoenix.Channel.Server.join/4` directly. Both installed Phoenix copies mark that module `@moduledoc false`. The supported-transport constraint ruled it out before execution. The experiment reached no Story addition, deletion, compiler callbacks, membership measurement, validator rejection or refresh count. The transport failure is a fixture failure under the TDD rules and supplies no RED evidence for product implementation.

## Handoff

Execution preflight routed to v0.9 Phase 10. Local main was 14 planning commits ahead of remote main `4c4222648c8eb3e74ce35111cefcd205d00445d5`. The sequential candidate branch `phase/10-story-model-and-catalog` began at the reviewed local head, with unchanged operator and library source. The Phase 8 and 9 merge receipts are ancestors of that head. The final evidence commit is separate from the zero implementation commits measured above.

The owner decides whether to authorize a revised listener-free transport experiment. A revised plan should identify a documented socket transport API and prove the signed join, patch and stable PID on floor before spending another reload attempt. Catalog discovery, performance measurements, Story authoring and UI implementation remain gated. The guard aggregate stays open, the Walking Skeleton blocked, guard implementation unauthorized, R9 denied and unconsumed, and SEC-01/04 pending. The local `act` no-retry stop remains in effect.

## Self-check

Both test invocations exited. Their temporary project copies and ExUnit directories were removed. A process check found no remaining probe process. The reproduced failure is archived outside default test discovery. Product source, dependencies, both locks and the Phase 8/9 receipts match the reviewed baseline.

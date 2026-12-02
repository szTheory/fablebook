# Plan 10-01 Reload Boundary Probe

**Date:** 2026-12-01 (America/New_York)
**Checkout:** `~/projects/fablebook`, branch `phase/10-story-model-and-catalog`, `HEAD` `1d85d0100b4ce95d90bbc5a9de7c052889e91a01`
**Remote freshness:** the latest confirmed GitHub `main` and local `origin/main` are `4c4222648c8eb3e74ce35111cefcd205d00445d5`; current `HEAD` is its descendant.
**Scope:** the owner-approved test-only LazyHTML dependency and one isolated compiler-boundary probe. No product runtime files were changed for this probe.

## Dependency and compatibility evidence

- `hosts/operator/mix.exs` declares `{:lazy_html, "~> 0.1.0", only: :test}`. Both `hosts/operator/mix.lock` and the new `hosts/operator/mix.floor.lock` add `lazy_html 0.1.16`, `cc_precompiler 0.1.11`, `elixir_make 0.10.1`, and `fine 0.2.0`. Existing Phoenix and LiveView versions did not move.
- The floor host lock was seeded from the unchanged root `mix.floor.lock`; the operator host selects its own floor lock when `FABLEBOOK_FLOOR=1`. The root `mix.lock` and `mix.floor.lock` have no working-tree diff. Root floor-lock SHA-256: `2bd4044506029bdf311e1cb8d1103d3c503433bc01d8e151d6d5b33ad7cf8a48`.
- A task-owned isolated probe invoked the documented LiveView test client in both lanes with `server: false`; one connected `BookLive` view returned and rendered while no HTTP listener was started. The core lane used Elixir 1.20.4 / OTP 29 with LiveView 1.2.14. Floor used Elixir 1.18.5 / OTP 27.3.4.9 with LiveView 1.2.9 and the host floor lock.
- The existing workspace regression command `MIX_ENV=test mix test test/bundle_test.exs test/operator_host_test.exs --warnings-as-errors` passed 33 tests in core and 33 in floor.

## Compiler boundary observation

The task-owned tracer created ordinary `.ex` Story fixtures under the operator Book namespace and invoked the public `Mix.Task.run("compile", ["--return-errors"])` path with the same connected LiveView held throughout. A temporary callback registered through public `Mix.Task.Compiler.after_compiler/2` after `:app` compared trusted compiled module membership and beam digests, then broadcast only on an accepted real difference.

Both lanes observed the same order and outcomes:

| Experiment | Compiler result | Test-only refresh notifications |
|---|---|---:|
| Add a Story | `:erlang :noop` → `:elixir :ok` → `:app :ok` | 1 |
| No-op | all stages `:noop` | 0 |
| Syntax error | `:elixir :error`; no final stage | 0 |
| Final validation rejection | `:elixir :ok` → final hook `:error` | 0 |
| Corrected candidate | successful changed beam | 1 |
| Remove the Story | successful compile; removed beam excluded | 1 |
| Compile with the completion signal withheld | successful compile, no adapter callback | 0 |

The same LiveView PID remained alive and rendered after addition and removal. The failed compile did not reach the final hook; the deliberate rejection changed the final hook result to `:error`. The trace passed in both core and floor.

## Boundary and remaining work

This probe establishes that the supported Mix compiler callback can provide a stable final success/rejection boundary and distinguish added, changed, and removed compiled Story modules while the documented test client remains connected. It did **not** exercise `Phoenix.CodeReloader.reload!/2`: the project’s listener-free test configuration has `server: false`, so Phoenix does not start its CodeReloader server. It also did not wire the test-only broadcast into `BookLive`, prove visible navigation updates, or preserve a selected newly added/deleted Story URL. Those are still required in the checked-in Plan 10-01 integration test before any later plan proceeds.

No new service, HTTP listener, watcher, polling loop, runtime dependency, root lock change, guard change, release or deployment was made. The original stop and public-client receipts remain historical records.

## Checked-in integration closure

**Completed:** 2026-12-01 (America/New_York)
**Checkout:** `~/projects/fablebook`, branch `phase/10-story-model-and-catalog`, `HEAD` `1d85d0100b4ce95d90bbc5a9de7c052889e91a01`
**Latest main:** `4c4222648c8eb3e74ce35111cefcd205d00445d5`; `HEAD` is its descendant.

The checked-in adapter is now wired through the host's development reloader and existing endpoint PubSub. Each connected `BookLive` holds one Catalog and its accepted membership. A compiler callback first observes successful `:elixir` completion, then validates final `:app` output; it broadcasts only when compiled Story membership or BEAM digests changed and the candidate Catalog is valid. The `BookReload` module is compile-time excluded when development routes are disabled, including production.

The real connected `Phoenix.LiveViewTest.live/1` test keeps one LiveView PID while it adds, selects, changes, and removes a nested Story. The canonical nested path uses `%2F`; the actual host router decodes it to the same qualified Story ID. Removal while selected preserves the encoded URL, surviving navigation, and unavailable guidance.

Per-view `Catalog.build/1` trace results on both core and floor:

| Event | Builds in held LiveView |
|---|---:|
| Successful changed add | 1 |
| Duplicate delivery of the already accepted membership generation | 0 |
| Route patch, including selection of the added nested Story | 0 |
| Withheld completion signal | 0 |
| Removal of a Story whose completion was withheld | 0 |
| Successful no-op compile | 0 |
| Syntax error | 0 |
| Final candidate validation rejection | 0 |
| Corrected successful candidate | 1 |
| Second route patch | 0 |
| Removal while selected | 1 |

The duplicate-generation case deliberately re-delivers the payload from a real accepted generation to test idempotency; it does not stand in for compiler-triggered behavior. The same view PID remains alive through every case.

## Final validation

- Root core and floor Catalog tests passed 6/6 each. The 5,000-Scenario median was 1,161µs in core and 1,200µs on floor; ratios to the 500-Scenario medians were 11.73 and 9.16. Both traces reported zero `Elixir.Code` calls and detected the positive control.
- Host reload plus existing bundle/host regressions passed 34/34 in core and 34/34 on floor, with warnings treated as errors.
- `bin/verify_operator_host_prod` passed: fixed operator IDs match in dev/test, development Book/reload code and routes stay out of production, and the test environment remains listener-free.
- Root core `mix.lock` SHA-256 remains `65046e697b1196bb6edea44ea4def4ea96c6e413176cf27e303c3205c1ecffc2`; root floor `mix.floor.lock` remains `2bd4044506029bdf311e1cb8d1103d3c503433bc01d8e151d6d5b33ad7cf8a48`. The only dependency change remains the approved host test-only LazyHTML package and its three build dependencies in the host-scoped locks.
- `bin/planning_health --stage execute --phase 10`, format checks for touched source/test files, `bash -n bin/verify_operator_host_prod`, and `git diff --check` passed.

The floor resolver continued to report the already-recorded `phoenix_live_view 1.2.9` and `plug 1.20.3` advisories. Their pins and the SEC-01/SEC-04 pending statuses remain unchanged. The plan's `PERF-01 / unclassified` edge assumption remains carried to phase verification; the measured timing and trace gates themselves pass.

## Follow-up: public request-triggered reload path

**Completed:** 2026-12-02 (America/New_York)
**Checkout:** `~/projects/fablebook`, branch `phase/10-story-model-and-catalog`, `HEAD` `1d85d0100b4ce95d90bbc5a9de7c052889e91a01`
**Latest main:** `4c4222648c8eb3e74ce35111cefcd205d00445d5`; `HEAD` is its descendant.

The earlier statement that no public request-triggered CodeReloader path was exercised remains accurate for the 2026-12-01 evidence above. The checked-in test now enables `code_reloader` in test, retains `server: false`, and uses Phoenix's standard `Phoenix.CodeReloader` Mix listener in dev/test. `Phoenix.ConnTest` requests enter the endpoint's public CodeReloader plug; no HTTP listener or external network request is involved.

In core and floor, one held LiveView remained alive through accepted Story addition, no-op, corrected candidate and removal. Accepted changed membership caused one Catalog build. No-op, syntax failure, metadata rejection and the deliberately withheld completion signal caused zero builds. The test also confirmed the CodeReloader endpoint setting is enabled while the server setting remains false. The host reload/bundle/operator suites passed 39 tests per lane with warnings treated as errors, and `bin/verify_operator_host_prod` passed in both lanes. No root lock or production runtime dependency changed.

This closes the public request-triggered reload gap recorded in the original boundary section. The independent LiveView-main ComponentInfo canary, UI/browser review, telemetry contracts, and phase-level verification remain future Plan 10-03 through 10-05 work.

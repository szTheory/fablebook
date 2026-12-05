# CI efficiency fan-out: synthesis (2026-12-05)

**Status:** recommendation, not authorization. Nothing here changes a gate. Lenses: ExUnit suite, job graph, caching and compile, ecosystem primary sources, governance (adversarial). Measured on hosted runs 47552217328, 47552264790 and earlier; profiling was local and under load, so treat local numbers as ratios.

## Where the time is

Critical path is `max(core, floor)` at 10 to 14.5 minutes. Everything else finishes in under a minute (dialyzer ~28 s, security ~30 s, ci-gate ~3 s). ExUnit is 531 s (core) and 654 s (floor); setup, compile, credo and docs together are under 60 s. The suite is ~95% serial: async modules ~36 s, sync modules ~495 to 620 s on one core of a four-core public runner.

One file dominates: `test/contract/tier_sweep_test.exs` (20,202 lines, one module, 73 tests) is 54% of a serial run (~340 s). About 15 tests take 10 to 56 s each, largely because `DebuggerSettings.assert_function_dispositions!/4` re-derives the same ownership and remainder inventory from the same graph at about 20 call sites.

## Recommendations, ranked by critical-path saving

1. **Memoize the pure derivations inside tier_sweep (test-support only).** Key the cache on the real inputs (lane, graph identity, records, receipt lines); negative controls (omitted roots, wrong lane, altered graph) must bypass it. A crude experiment cut an 11-test subset from 240 s to 88 s. Estimated 100 to 170 s per lane, unverified on hosted runners. This is the open "Tier-sweep derived data" item in CI-PERFORMANCE.md. Test-only PR (ADR 0021). 1 to 2 days.
2. **Split `TierSweepTest` into 3 to 4 modules, then partition both lanes with `mix test --partitions N` as a matrix.** ExUnit cannot parallelise inside a module, and `--partitions` assigns whole files round-robin, so partitions alone gain about 1.5 minutes (tier_sweep stays in one partition). After the split, estimated critical path 6 to 8 minutes (saving 3 to 5), unmeasured. Each new module pays about 22 s of graph build, in parallel. Public-repo standard runners are free (4 vCPU), so the cost is runner minutes, not money. Sequence as two PRs because ADR 0021 forbids `test/contract/**` and `.github/**` in one PR:
   - PR 1, test-only: split the file; loosen the `core_mix_ci` pin to accept trailing args; pin the matrix to `1..N` so a dropped leg cannot skip tests.
   - PR 2: the workflow matrix. It needs about +5 lines per lane, so it only fits after plan 14-04 brings `ci.yml` to <= 235 lines. Keep `run: mix ci` and the exact `test --warnings-as-errors --include prod_guard --include release` alias string; gate setup-heavy host steps to partition 1. Both lanes must be partitioned or the critical path moves to the other lane. Name matrix legs so the agent-merge rule's `core` and `floor` still resolve.
3. **Plan 14-04 as already planned** (fold the operator-host steps into one script, <= 235 lines, `hosts/vanilla` compile in core, core timeout 15 to 20). It is the prerequisite for item 2 and removes duplication; it does not move the critical path by itself. A later `host` job running in parallel could save ~50 to 60 s per lane (needs ADR 0017 job-set amendment).

## Low value, do not bother now

- Cache `_build` from PR runs: saves 35 to 45 s only on the second push of a lock-changing PR; needs an ADR 0017 amendment (owner).
- Operator-host deps cache: ~8 to 15 s per lane, marginal, after 14-04.
- Floor's duplicate `mix compile --warnings-as-errors`: ~4 s; unverified that it is safe.
- `MIX_OS_DEPS_COMPILE_PARTITION_COUNT`: Elixir 1.19+, ignored by the 1.18 floor, no-op on cache hits.

## Rejected or forbidden

- `paths:` filters or skipping lanes on docs-only changes (ADR 0017; the gate treats `skipped` as failure).
- Moving any `mix ci` content to nightly, lowering StreamData `max_runs` below 100, dropping `--include prod_guard/release`, adding test excludes (all lower a gate; need an owner-signed DECISION citing an INT id).
- Larger or paid runners, third-party cache volumes, `--failed` reruns, `module_definition: :interpreted`, timing-based test splitters.
- Flipping `TierSweepTest` to `async: true`: its `setup_all` writes legacy evidence aliases into the live `.planning` tree.
- Reducing the 60 MB inventory stdout: the receipts are extracted from the log.

## Nightly note

Muex floors run weekly (Monday cron), on dispatch and on release-please PRs, not daily. Two latent hosted defects were found and fixed in Phase 14 PR A (CI cleared for the mutant subprocess; tokenizer test module gets a 2 s timeout so the infinite-loop mutant is killed deterministically). The 30-minute timeout is unmeasured on hosted runners: measure the first green run, then raise the literal only if it exceeds about 20 minutes. A flaky nightly files `quality-regression`, which blocks releases, so fix flakes deterministically; never change how timeouts are scored.

## Evidence required when this is executed

Several exact-head hosted runs before and after (run-to-run variance is about 2 to 3 minutes); final-head green; no `[ci skip]`; record the measured critical path in CI-PERFORMANCE.md batched with the substantive PR.

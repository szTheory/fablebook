# Next milestone recommendation after v0.13

**Date:** 2026-12-05
**Status:** Selected by the owner for v0.14 on 2026-12-05 ([INT-20261205-05](../intent/sources/2026-12-05-05-approve-ci-critical-path.md)).
**Checkout:** `~/projects/fablebook`, `main` synchronized with `origin/main` at `12f6095`; milestone start work is on `gsd/v0.14-ci-critical-path`.

## Recommendation

Activate **CI Critical Path** as v0.14, global Phases 15 to 17. Shorten the hosted critical path, which is `max(core, floor)` at 10 to 14.5 minutes, without lowering any gate: memoize the repeated derivations in the tier-sweep tests, split the 20,202-line `TierSweepTest` module, then partition both lanes with `mix test --partitions` as a matrix. It needs no browser lane, no new dependency and no release, and it keeps `ci.yml` at or below 250 lines.

This reuses the [CI efficiency fan-out](2026-12-05-ci-efficiency-fanout.md) from earlier today (ExUnit suite, job graph, caching, ecosystem primary sources and an adversarial governance lens) instead of repeating it. It is the only candidate with no open owner gate: Canvas containment still waits on Q8 and Q23.

## Evidence reconciliation

| Finding | Status | Evidence |
|---|---|---|
| v0.13 is archived and no milestone was active | Changed from the 2026-12-05 "Active" row | [v0.13 closeout](../milestones/v0.13-CLOSEOUT.md) |
| `test/contract/tier_sweep_test.exs` is 20,202 lines and about 54% of a serial run; `DebuggerSettings.assert_function_dispositions!/4` is re-derived at about 20 call sites | Still valid | fan-out; `test/support/debugger_settings.ex` |
| `ci.yml` is 230 of 250 lines after v0.13 plan 14-04 (was 246) | Changed | `.github/workflows/ci.yml`, [v0.13 closeout](../milestones/v0.13-CLOSEOUT.md) |
| The floor job took 14m55s against its 15-minute timeout on docs-only PR #136; earlier samples were 10m58s to 12m57s | New | PR #136 checks; `ci.yml:87` |
| `ci_shape_test.exs` pins `core` to the literal step `run: mix ci` (`core_mix_ci`) | Still valid | `test/contract/ci_shape_test.exs:394` |
| Flipping `TierSweepTest` to `async: true` is unsafe because its `setup_all` writes legacy evidence aliases into the live `.planning` tree | Still valid | fan-out |
| Release PR #21 is open and quality-regression issue #89 is open | Still valid | `gh pr view 21`, `gh issue view 89` |
| Canvas containment waits on Q8 and Q23 | Still valid | [v0.13 recommendation](2026-12-05-next-milestone-recommendation.md) |

## Bounded scope

- **Phase 15, test-only:** record a baseline of exact-head `core` and `floor` durations (including the 14m55s sample) and memoize the pure derivations in `test/support`, keyed on the real inputs, with negative controls (omitted roots, wrong lane, altered graph) that bypass the cache.
- **Phase 16, test-only:** split `TierSweepTest` into 3 or 4 modules with no test deleted or weakened, and teach the `core_mix_ci` pin to accept the partition-ready form while still rejecting wrong ones.
- **Phase 17, `.github` only:** partition both lanes as a matrix with legs pinned to `1..N`, keep `mix ci` and the exact floor `mix test` alias semantics, decide the floor timeout literal from the measurements, and record the measured critical path before and after.

**Keep out:** `paths:` filters or skipping lanes, moving any `mix ci` content to nightly, lowering StreamData `max_runs`, dropping `--include prod_guard` or `--include release`, adding test excludes, larger or paid runners, third-party cache volumes, `--failed` reruns, `async: true` for `TierSweepTest`, new dependencies, Canvas containment, the installer, any browser lane, and every release, tag, Hex-publish or deployment step.

## Rolling direction (directional, not authorization)

- **Near:** v0.14 CI Critical Path.
- **Mid:** Canvas containment core (about 3 no-browser plans) after Q8 and Q23 are answered, tested against `hosts/vanilla`; then wider bundle selectors and a Manifest-driven `llms.txt`; then the Doctor core, installer core and real-host fidelity as their prerequisites pass.
- **Later:** Globals and hot reload, Workbench UX, canon, Checks and visual regression, adopter dogfood after the adopter hosts clear the LiveView floor, and the C1 to C10 clearance.

## Owner gates recorded, not acted on

- Merging release PR #21, any tag push, a Hex publish or a version bump; clearing issue #89.
- Q2 and Q22 (adopter LiveView upgrades), Q17 (installer and the Tailwind config), and Q8 and Q23 (Canvas shape and sandbox wording).
- The Monday 2026-12-07 weekly Muex run, which has not been observed yet.
- Whether to push the local `v0.13` tag.

## Sources

The five lens reports of the [CI efficiency fan-out](2026-12-05-ci-efficiency-fanout.md), which cite the ExUnit `--partitions` documentation, GitHub Actions matrix and runner documentation, and the hosted run history (runs 47552217328, 47552264790 and earlier). Not run: a hosted partitioned run, and any measurement of the partition matrix on a public-repo runner.

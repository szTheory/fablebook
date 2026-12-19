---
id: SEED-261209-ci1
status: dormant
planted: 2026-12-09
planted_during: v0.15 closeout, observed on hosted run 48440368958 and three green main runs
trigger_when: When a milestone is scoped around CI time again, when the hosted critical path regresses past the 293 to 321 s baseline range, or when floor leg 1 or 4 gets within 1.5x of its 10-minute literal.
scope: Small to medium. Candidate 1 is a local analysis plus a test-file rename or split; candidates 2 and 3 touch `ci.yml` and the `ci_shape_test` pin (ADR 0021 ordering applies); candidates 4 and 5 need an ADR 0017 amendment from the Owner.
audit_acknowledged:
  milestone: v0.16
  at: 2026-12-09
  status: dormant
---

# SEED-261209-ci1: Balance the partition legs and stop repeating per-leg work

## Why This Matters

v0.15 added a fast `lint` job but the critical path did not move (median 319 s), because the slowest partition leg sets it. Step timings from three green `main` runs (48437416490, 48435287088, 48427235940) show the legs are far from even.

| Leg | Test step, three runs (s) |
|---|---|
| floor 1 | 179, 254, 230 |
| floor 2 | 124, 90, 93 |
| floor 3 | 140, 132, 180 (plus a 60 s host check) |
| floor 4 | 191, 241, 250 |
| core 1 | 156, 171, 232 |
| core 2 | 134, 92, 129 (plus a 48 s vanilla host check on one run) |
| core 3 | 148, 197, 146 (plus a 59 s host check) |
| core 4 | 187, 201, 195 |

**2026-12-19 re-measurement** (v0.17 Phase 24 PR run 50551138676, `main` baseline run 50532305222):

| Leg | 2026-12-19 PR run (s) | 2026-12-19 main run (s) |
|---|---|---|
| floor 1 | 347 | 278 |
| floor 2 | 151 | 136 |
| floor 3 | 284 | 345 |
| floor 4 | 178 | 328 |
| core 1 | 299 | 180 |
| core 2 | 163 | 158 |
| core 3 | 265 | 314 |
| core 4 | 195 | 196 |

The spread is now roughly 136 to 347 s, and the slowest leg alternates between runs rather than staying fixed — consistent with a stable hash assignment plus per-run variance in the slowest modules. The critical path is still set by one partition leg, so candidates 1–3 remain the lever.

Also measured on 2026-12-19: `lint` 39 s, `security` 26 s, `dialyzer` 26 s (warm cache). The heavy jobs carry no `needs: [lint]`, so a formatting-only failure still burns the full partition path (~347 s) before the run turns red. A `needs: [lint]` gate would cap that at ~39 s at the cost of ~39 s on every green run; a cheaper variant gates only `e2e` and `dialyzer`. Evaluate with a measured run before changing the shape.

The skew is stable across runs, so it is a property of how ExUnit assigns modules (a hash of the module name), not noise. Total leg time is about 140 to 315 s, so two legs finish well before the slowest one.

## Candidates, ranked by expected value

1. **Rebalance by module name, locally first.** Compute `:erlang.phash2(module, 4)` for every test module, weight by the per-file times in the Phase 19 profile (`.planning/phases/19-*/evidence/slowest-*.tsv`, now under `milestones/v0.15-phases/`), and find a rename or split of the one or two heaviest modules that evens the legs. A perfect split of the first run's floor test time (634 s plus the 60 s host check) is about 175 s per leg, against 250 s on the slowest floor leg in the later runs, so up to roughly 15 to 75 s off the critical path. Test-only change; needs no ADR. Re-check after any module rename because the hash moves.
2. **Run each non-test step once.** The `mix ci` alias runs `format`, `deps.unlock --check-unused`, `compile --force`, `credo --strict`, `xref` and `docs --warnings-as-errors` on all four core legs. `lint` already runs four of them. Moving `deps.unlock --check-unused` and `docs --warnings-as-errors` into `lint` and giving the core legs a test-only command removes about 20 to 40 s per core leg and the 37 s of duplicated runner time recorded in v0.15. Needs a `ci_shape_test` pin PR first, then a `.github`-only PR (ADR 0021), and `mix ci` stays whole for local use.
3. **Floor compiles twice.** Floor legs run `mix compile --warnings-as-errors` and then `mix compile --no-optional-deps --warnings-as-errors --force` (15 to 18 s each, four times). The second compile checks the no-optional-deps build once; running it on leg 1 only keeps the gate and saves about 15 s on three legs. Check the shape pin first.
4. **Host checks off the partition legs.** Floor leg 3 carries a 60 s operator host check and core legs 2 and 3 carry host checks, so those legs hold fewer tests to compensate. A parallel `host` job removes the compensation and lets candidate 1 balance pure test time. This is already named as out of scope in the ADR 0017 amendment wording, so it needs an Owner decision.
5. **Dependency and `_build` cache on PR runs.** About 40 to 60 s per leg is setup outside the test step (total minus test step), repeated eight times. The existing cache is restored per lane but PR runs do not save it. Needs the same ADR 0017 amendment.

## Considered and not recommended

- `paths:` filters or skipping lanes for `.planning`-only PRs (this closeout PR runs the full suite). Banned by ADR 0017.
- `fail-fast: true` on the matrices: it saves runner minutes after a failure but hides which other legs fail, and it does not change time to first failure for the leg that fails.
- More partitions without rebalancing: each extra leg repeats the 40 to 60 s setup, so the gain shrinks quickly.

## Cross-project mechanisms evaluated (2026-12-19)

Two read-only scans covered the owner's actively developed projects (Elixir: threadline, mailglass, scrypath, sigra, rendro, rindle, chimeway, crosswake; non-Elixir: gsd-core, gabbaboy, schway, cogmaster, muhtari, nesturbator, playstead, libfuturo). Ranked by expected value for Fablebook:

1. **Docs/planning classification with step-level gating.** A fail-open `changes` job classifies the PR diff; heavy *steps* gate on `if:`, not whole jobs, because `ci-gate` requires `result == "success"` and a job-level skip would fail it. Planning-only PRs currently pay 9–11 minutes for both suites. `.planning/**` is not docs-only here (ExUnit validates planning prose), so classify it as code or run the planning contract subset as the cheap step. Needs an ADR 0017 amendment plus a `ci_shape_test` PR first (ADR 0021).
2. **Stop re-running lint in every core shard.** `lint` runs format/credo/compile/xref, then each of the four `core` legs runs `mix ci`, which runs the same four again. Split the alias into `ci.lint` and `ci.test`; keep `mix ci` as the union for local parity. The `mix ci` invocation is pinned by `ci_shape_test`, so the pin PR ships first.
3. **Gate `e2e` behind `lint`; `fail-fast` on PRs only.** A formatting red currently burns the full partition path (~347 s). Gating `e2e` (and optionally `dialyzer`) on `lint` caps that at ~39 s. Keep `fail-fast: false` on push so a merge still yields every leg.
4. **Cost-balanced partitioning plus a completeness guard.** Matches candidates 1–2 above. The guard (schway's `shard-completeness` shape) fails the run unless every partition reported and no test was dropped or doubled; it is what makes a rebalance safe.
5. **Per-run observability summary.** Append cache hit/miss, toolchain, scheduler count and `mix test --slowest 10` to `$GITHUB_STEP_SUMMARY`, and extend `bin/ci_health` to persist per-job wall clock against `timeout-minutes`. Turns the owner's standing review duty into a measured artifact.
6. **Fail-open mergeability preflight.** A ~2-minute unconditional job that no-ops on non-PR events; a conflicted PR currently provisions the whole matrix. Needs `pull-requests: read`.
7. **Duplicated per-leg work.** `bin/verify_root_dependency_boundary` runs on all four core legs; `bin/verify_ci_hosts` is already partition-dispatched. Gate the first to one partition.

Anti-patterns confirmed across projects: workflow-level `paths:` on a required check (PR hangs "Expected — Waiting"); splitting the deps/`_build` cache or adding a serial producer stage (chimeway 373 s → 648 s, reverted); caching the Hex registry ETS (`:badfile`); gratuitous `needs:` edges that serialize independent lanes; unconditional `cancel-in-progress` on main/release; auto-retry as a flake fix; and rewriting a contract test to bless a replacement topology (directly relevant to ADR 0021).

## Guardrails

Every gate, lane, coverage level, Muex floor and negative control stays. Record before and after exact-head runs in `CI-PERFORMANCE.md` and state any regression plainly, as v0.15 did.

## Next step

When surfaced, start with candidate 1 as a local, test-only analysis (no CI minutes), then candidates 2 and 3 as one pin PR plus one `.github` PR.

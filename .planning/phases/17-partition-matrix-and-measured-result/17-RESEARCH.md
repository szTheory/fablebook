# Phase 17: Partition matrix and measured result - Research

**Researched:** 2026-12-05 (branch `gsd/phase-17-partition-matrix`, main at `e68f0d9`)
**Domain:** GitHub Actions matrix over `mix test --partitions N`, CI critical-path measurement
**Confidence:** HIGH for mechanics and the pin; MEDIUM for leg-time predictions (the non-tier-sweep per-file split is a proxy; the first hosted run measures it)

Tags: [V] verified this session (command or file named), [I] inferred from verified data, [A] assumed from training knowledge.

<user_constraints>
## User Constraints (from 17-CONTEXT.md, copied)

### Locked decisions
- Both lanes are partitioned with the same N, chosen from measured per-file times and setup cost (hypothesis N = 4). Job ids stay `core`, `floor`, `ci-gate`; `ci-gate` fails on any failed, cancelled or skipped leg. Only the ruleset-required check is `ci-gate`; branch protection is not changed from here.
- Setup-heavy host steps run once per lane via `if:` on non-test steps only (the pin forbids `if:` on test steps and a job-level `if:`). `ci.yml` stays at or below 250 lines, exactly 3 workflows, SHA-pinned actions, literal `timeout-minutes` on every job.
- Timeouts come from measured legs with headroom, never raised to hide a slow leg.
- Evidence: at least three exact-head after-runs on the final head, recorded in `CI-PERFORMANCE.md`; if the median saving is under two minutes, say so, name the next bottleneck, and stop.
- One PR touching `.github/workflows/ci.yml` and planning files only, then a closeout PR. No test edit (`ci_shape_test.exs` passes unedited).

### Claude's Discretion
Exact N, step consolidation, leg timeouts, artifact upload of per-leg timings, how after-samples are collected.

### Deferred
Deterministic proxies for the wall-clock `RedactTest`/`CatalogPerformanceTest`; memoizing `verify_receipt_lines!`; a separate fast `lint` job; trimming tests.
</user_constraints>

<phase_requirements>
| ID | Research support |
|----|------------------|
| CIPATH-04 | Sections 2 to 6: N=4, exact YAML (241 lines), gate semantics, host-step gating, union argument |
| CIPATH-05 | Section 7: rerun-based after-samples, critical-path definition, comparison and stop rule |
</phase_requirements>

## Summary

Use **N = 4 for both lanes**. One matrix leg is its own runner, so the 4 tier-sweep modules (graph cost shared per VM) are the only large atoms: N=4 puts them on legs 1 to 4 and predicts core about 3:30 and floor about 4:30 per slowest leg, against 11:21 (floor) and 10:52 (core) baseline medians and 11:26 / 11:17 on the unpartitioned split heads. N=5 or 6 buys 10 to 25 s for 25 to 50 percent more runner minutes; N=3 costs 50 to 70 s.

The one non-obvious finding: do **not** gate the host checks on `partition == 1`. At N=4 leg 1 holds `tier_sweep_exclusions` (the heaviest module), so putting 90 to 100 s of host checks there makes it the critical leg (core about 282 s vs about 208 s; floor about 329 s vs about 271 s). The pin allows any `if:` on a non-test step [V: `test/contract/ci_shape_test.exs:620-626`, the `:step_if` check inspects only matching test steps]. Gate the operator group on leg 3 and the vanilla host on leg 2 (lightest legs in the model); the first hosted run retunes the digits.

`ci-gate`, `ci-health`, `nightly`, `bin/ci_health`, release-please and hex-publish need **no change**. The one code file to change is `ci.yml`. A draft `ci.yml` (241 lines) passes all 134 pin tests unedited and actionlint [V: ran both on a scratch copy; section 3].

**Primary recommendation:** Matrix `partition: [1, 2, 3, 4]` on both lanes, `fail-fast: false`, `timeout-minutes: 10` on both, host groups consolidated into two gated scripts, no in-CI union check, three after-samples by `gh run rerun` of the final PR run.

## Architectural Responsibility Map

| Capability | Primary tier | Rationale |
|------------|--------------|-----------|
| File-to-leg assignment | ExUnit/Mix (`filter_by_partition`) | Sorted index modulo N; not changeable without editing tests |
| Leg fan-out, once-per-lane checks | GitHub Actions workflow (`ci.yml`) | Only `.github/**` may change this phase |
| Fail on any bad leg | `ci-gate` aggregate (existing script) | `needs.<job>.result` aggregates a matrix |
| Timing record | `.planning/CI-PERFORMANCE.md` + `gh run view` | Evidence is hosted run data |

## 1. Per-job time anatomy today [V: `gh run view <id> --json jobs`, steps of 3 s or more; logs via `gh api .../jobs/<id>/logs`]

| Run (head) | Job | Total | checkout | setup | host checks | lint in `mix ci` / compiles | test | other |
|---|---|---|---|---|---|---|---|---|
| 47605587707 (`82de90b4`, split, no matrix) | core | 562 s | 7 | 11 (+3 cache) | operator 53 + vanilla 33 | lint 14 | ExUnit 427.6 (step 443) | about 12 s of sub-3 s steps |
| 47605587707 | floor | 677 s | 4 | 10 | operator (floor pins) 64 | compiles 11 + 15 | ExUnit 549.7 (step 561) | about 12 s |
| 47604368745 (`11154e94`) | core / floor | 610 / 686 s | | | | | step 487 / 571 | gate done 11:36 after creation |
| 47577640215 (`ac0c2366`, memo only) | core / floor | 536 / 534 s | | | | | step 414 / 448 | gate 9:06 |

- Core lint inside `mix ci` (format, unlock, forced compile, credo, xref, docs) is 14 s: log 03:56:36.9 `Run mix ci` to 03:56:51.1 `Running ExUnit` [V: core job log]. Test is almost all sync time: "427.6 seconds (34.4s async, 393.2s sync)", floor "549.7 seconds (28.6s async, 521.1s sync)", ExUnit `max_cases: 8` so 4 vCPUs [V logs; the runner size is [I]].
- **Fixed setup every leg repeats:** core about 41 to 43 s (7 + 11 + 3 + 14 lint + boot + about 4); floor about 56 s (4 + 10 + 26 compiles + 11 test-step overhead + about 5), modeled conservatively at 72.
- **Run once per lane (movable):** core operator check 53 to 55 s, vanilla 33 to 36 s, brand/hex.audit/self-tests about 8 s (about 95 s total); floor operator check 64 to 66 s plus installs.
- Tier-sweep time on one VM: graph build about 22 s once (memoized in-VM), four modules about 290 s without the graph, `tier_sweep_test.exs` 13 s [V: `16-PARITY.md`, `evidence/README.md`, `16-RESEARCH.md:115` 22 s hosted, 3.5 GB peak per VM]. Floor runs the same code about 1.29 times slower (549.7 / 427.6; `16-RESEARCH.md` tier modules 187.0 / 141.9 = 1.32).

## 2. Choosing N

**Assignment rule [V]:** `for {file, index} <- Enum.with_index(Enum.sort(files)), rem(index, total) == partition - 1` in `Mix.Tasks.Test.filter_by_partition`, `~/.asdf/installs/elixir/1.20.4-otp-29/lib/mix/lib/mix/tasks/test.ex:1035-1051` and the identical block at `1.18.5-otp-27/.../test.ex:817-833`. The partition env var is read only from `MIX_TEST_PARTITION`; the count is only the `--partitions` flag. 57 test files today; tier-sweep sorted indices: acceptance 18, debugger_remainder 19, exclusions 20, saved_settings 21, `tier_sweep_test` 22 [V: `16-PARITY.md`, re-derived with `find test -name '*_test.exs' | sort`].

**Model [I]:** leg time = fixed + ExUnit share. Tier-sweep modules (graph excluded): acceptance 45.9, debugger_remainder 68.3, exclusions 92.3, saved_settings 70.4, `tier_sweep_test` 13.0 s, plus 22 s graph per leg that holds any of them. The other 52 files get the residual (core 115.6 s) spread by test count (`suite-counts-before.tsv`, 946 tests). The model reproduces the unpartitioned core job (566 s vs 562 s measured) and floor (694 vs 677 s). Per-file times for non-tier files do not exist anywhere (no `--slowest` output in the repo or scratchpad); the count proxy is the weak point and the reason leg placement is retuned after the first run. Floor multiplies by 1.286.

ExUnit time per leg (s), with N=1 as check; critical leg = fixed + ExUnit + any host group:

| N | core ExUnit by leg | floor ExUnit by leg | core critical (hosts balanced) | floor critical (hosts balanced) |
|---|---|---|---|---|
| 1 | 428 | 550 | 566 (measured 562) | 694 (measured 677) |
| 2 | 221, 229 | 284, 294 | about 359 | about 428 |
| 3 | 167, 153, 151 | 215, 197, 194 | about 249 | about 332 |
| **4** | **144, 117, 99, 134** | **185, 151, 127, 172** | **about 197 to 208** | **about 265 to 271** |
| 5 | 137, 125, 41, 99, 113 | 177, 161, 53, 128, 145 | about 180 | about 249 |
| 6 | 76, 118, 131, 113, 58, 20 | 98, 151, 168, 146, 74, 26 | about 174 | about 240 |

- Sensitivity: scaling the tier-sweep share by 1.2 (rest smaller) moves N=4 critical times by under 10 s [I]. Diminishing returns beyond 4: the floor lower bound is the exclusions leg, 92.3 + 22 s graph at 1.29x plus 72 s fixed, about 220 s, regardless of N.
- N=4 puts the four large modules on four distinct legs (acceptance + `tier_sweep_test` on 3, debugger_remainder 4, exclusions 1, saved_settings 2) [V: `16-PARITY.md` Partition simulation table]. N=5 puts all five on distinct legs but each of those pays its own 22 s graph, which is why it barely helps.
- Floor is slower on every leg: critical about 265 to 271 s vs core about 200 to 208 s. Floor, not core, is the critical path.
- Runner minutes (free for a public repo, [I]): about 21 now, about 28 at N=4 (+4 x 41 to 72 s fixed), so about +35 percent minutes for about -60 percent wall clock.

**Timeouts (literal):** `timeout-minutes: 10` on both `core` and `floor`. That is 2.2x the modeled floor critical leg and 1.6x its worst plausible case if the historical 1.31 max/median spread (14:55 vs 11:21, CIPATH-01 table, `CI-PERFORMANCE.md:49-54`) applied per leg. It is below the unpartitioned job time (562 to 694 s), so a badly skewed leg goes red rather than hiding. The timeout applies per matrix leg [A: GitHub semantics]. The old literals (core 20, floor 15) are removed with the matrix, which makes the CIPATH-01 "5 s of headroom" verdict moot; record that. Keep the rule in the closeout: timeout at least 2x the maximum measured leg; if any leg exceeds 7 minutes in the after-runs, stop and re-plan instead of raising it.

## 3. Exact YAML and line budget

Verified by running the real `test/contract/ci_shape_test.exs` (unedited) against the draft in a scratch project, `134 tests passed`, and `actionlint` (clean), with `ci.yml` at **241 lines** (230 + 11; limit 250). Jobs other than `core`/`floor` unchanged. `name:` is left unset so GitHub names legs `core (1)` to `core (4)` and `floor (1)` to `floor (4)` [A: default matrix job naming; confirm the real names from the first run before any branch-protection or doc text]; `name: core (${{ matrix.partition }})` adds one line per lane if explicit naming is preferred (243 lines), and the pin accepts both.

```yaml
  core:
    runs-on: ubuntu-24.04
    timeout-minutes: 10
    strategy:
      fail-fast: false
      matrix:
        partition: [1, 2, 3, 4]
    env:
      MIX_ENV: test
      MIX_TEST_PARTITION: ${{ matrix.partition }}
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          fetch-depth: 0
          filter: blob:none
          persist-credentials: false
      - name: Check root dependency policy and changes
        run: bin/verify_root_dependency_boundary
      - uses: ./.github/actions/setup
      - if: matrix.partition == 3
        uses: actions/cache@55cc8345863c7cc4c66a329aec7e433d2d1c52a9 # v6.1.0
        with:
          path: .cache/brand_sources
          key: brand-sources-${{ hashFiles('brand_sources.lock.json') }}
      - if: matrix.partition == 3
        name: Check the brand sources and the operator host
        run: |
          bin/fetch_brand_sources --self-test
          bin/verify_logistify_source --self-test
          bin/fetch_brand_sources
          bin/verify_logistify_source --check-pinned
          (cd hosts/operator && env MIX_ENV=dev mix deps.get --check-locked && env MIX_ENV=dev mix hex.audit)
          bin/verify_operator_host
      - if: matrix.partition == 2
        name: Check the vanilla host
        run: bin/verify_vanilla_host
      - run: mix ci --partitions 4

  floor:
    # same header; env adds FABLEBOOK_FLOOR: '1' and the same MIX_TEST_PARTITION line
    steps:
      # checkout, boundary check, `./.github/actions/setup` with `lane: floor` unchanged
      - if: matrix.partition == 3      # brand cache step, as in core
      - if: matrix.partition == 3
        name: Check the operator host against floor pins
        run: |
          bin/fetch_brand_sources
          bin/verify_logistify_source --check-pinned
          (cd hosts/operator && env -u FABLEBOOK_FLOOR MIX_ENV=dev mix deps.get --check-locked)
          (cd hosts/operator && env MIX_ENV=test mix deps.get --check-locked)
          bin/verify_operator_host
      - run: mix compile --warnings-as-errors
      - run: mix compile --no-optional-deps --warnings-as-errors --force
      - run: mix test --warnings-as-errors --include prod_guard --partitions 4
```

(The scratch draft and its test copy live in the session scratchpad `pin/` directory; the planner should regenerate the real file, not copy from there.)

**Per-step gating decision (coverage and environment effect):**
- Root dependency boundary (all legs): needs the full checkout, writes nothing, about 1 s; keep on every leg (also the pin requires `fetch-depth: 0` on core, [V: `ci_shape_test.exs:629-632`]).
- Brand-sources cache, `fetch_brand_sources`, both `verify_logistify_source` calls: only `hosts/operator` consumes `.cache/brand_sources` [V: `grep -rl "\.cache"` finds `hosts/operator/test/*`, `bin/fetch_brand_sources`, `bin/verify_logistify_source`, the action and `ci.yml`; no file under root `test/`, `lib/` or `mix.exs`]. Gate with the operator group; no root-test coverage lost.
- Operator host install, `hex.audit`, `bin/verify_operator_host`, floor-pin installs: separate Mix project under `hosts/operator` with its own `deps`/`_build`; root tests read only host source text (`install_docs_test`, `markup_test`, `redact_test`, `tarball_test` read paths, no build) [V grep of `hosts/` in `test/`]. Gate; once per lane per run.
- `bin/verify_vanilla_host` (core only): independent project; gate.
- **Keep on every leg:** the floor `mix compile --warnings-as-errors` and `--no-optional-deps --force` (they decide the `_build` state the following `mix test` runs against, 26 s per leg) and core's whole `mix ci` lint (14 s). Moving them off non-1 legs would change the test environment and needs a measurement; leave as a deferred option.
- Coverage statement: every check still runs once per lane per run; a skipped gated step on 3 legs is not a skipped job, so `ci-gate` is unaffected.
- Consolidation is line-neutral for core (15 lines before, 15 after) because eight single-purpose steps become one gated script. `set -e` semantics: default `run` shell is `bash -e` [A], so a failing line fails the step; the bypass regex in the pin (`|| true`, `set +e`, `continue-on-error`) is untouched.
- Cache `actions/cache/save` in `.github/actions/setup/action.yml` runs only on `main` with a cache miss; four legs would race to save the same key. The loser logs a "Unable to reserve cache" warning, not an error [A: known `actions/cache` behavior]. Do not fix: `action.yml` is at its 60-line cap (`wc -l` = 60, pin rule `action_lines <= 60`), so any extra input needs a trade-off elsewhere. The brand-sources `actions/cache` (restore + post-save) is gated to leg 3 so it saves from one leg.

## 4. `ci-gate` and every reference to leg names

- **Aggregation [V script, A semantics]:** `ci-gate` runs `echo "$NEEDS" | jq -e ... 'to_entries | all(.value.result == "success" or (.key == "nightly" and .value.result == "skipped" ...))'` (`ci.yml:196-198`). For a matrix job `needs.core.result` is the aggregate: `success` only if every leg succeeded, `failure` if any failed, `cancelled` if any leg was cancelled (including a timeout cancel) [A; confirm with the first run's `needs` JSON]. A fully skipped job reports `skipped` and fails the gate. A leg removed from the matrix produces no signal, which is exactly what the pin guards (`partition: [1, ..., N]` must equal `--partitions N`, enforced by `leg_problems`, `ci_shape_test.exs:612-627`).
- **No gate change is possible or needed:** the pin freezes the gate script text and `needs` set (`gate_script?`, `gate_body_violations`, `ci_shape_test.exs:540-563`; mutation controls at `:71-88`).
- `ci-health` job (`ci.yml:200-230`): runs `bin/ci_health` and the pin test; no leg-name lookup. `bin/ci_health` selects only the job named `ci-gate` (`:70`) and asserts `required checks == ["ci-gate"]` (`:98`); the live ruleset returns `["ci-gate"]` [V: `gh api repos/szTheory/fablebook/rules/branches/main`]. No change. Its p50 > 420 s / p95 > 600 s budget (`:90-92`) is gate time from run creation, which N=4 should finally meet [I].
- `nightly` (`ci.yml:143-184`): no reference to `core`/`floor`. `release-please.yml`, `hex-publish.yml`: no `core`/`ci-gate` lookups; `hex-publish.yml:166` `lane: [latest, floor]` is its own matrix [V grep]. `test/contract/ci_health_test.exs` uses synthetic `core` job fixtures only.

**Files that must change:**

| File | Change |
|------|--------|
| `.github/workflows/ci.yml` | matrix on `core`, `floor`; consolidated gated host scripts; timeouts 10/10; `--partitions 4` on both test steps |
| `docs/adr/0017-ci-cd-layout.md:39` | agent-merge rule: "`core` and `floor` (all 4 legs each, `core (1)` to `core (4)` and `floor (1)` to `floor (4)`, as the first hosted run names them), `dialyzer`, `security` and `ci-gate` are present and passing". Lines 25 and 29-37 (single required check `ci-gate`; "~4 min" targets) stay |
| `.planning/CI-PERFORMANCE.md:58` | recompute query uses `select(.name \| startswith("core") or startswith("floor"))` and states job duration as the max over legs (see section 7) |
| `.planning/REQUIREMENTS.md`, ROADMAP | CIPATH-04/05 checkboxes at closeout |
| `docs/adr/0026-validation-only-security-evidence.md:16` | leave unchanged: phase-scoped to 01.1.1.3.1.3, accepted and historical; if the owner wants it current, note that it names `core`/`floor` as aggregate checks (discretion) |

Not changing: `bin/ci_health`, `.github/actions/setup/action.yml`, `ci_shape_test.exs`, branch-protection settings (ADR 0017:25 stays true).

## 5. Lint duplication, memory, `.planning` race, caches

- `mix ci --partitions N` appends the flag to the **last alias step only** [V: `16-PARITY.md` "Why the count is written in the workflow"; `mix.exs:61-69`]; the six lint steps run on every leg. Cost about 14 s x 4 = 42 runner-seconds, no wall-clock cost on the critical leg, idempotent read-only checks plus a local `doc/` write [I]. Safe. A lint failure shows red on all four legs (louder, not wrong). A separate fast `lint` job stays deferred (needs another job + `ci-gate` needs edit; the pin forbids changing gate needs).
- Memory: peak 3.5 GB per VM with the shared graph [V: `16-RESEARCH.md:115`]; each leg is a separate runner, so it never sums. Hosted `ubuntu-24.04` public runner is 4 vCPU / 16 GB [A; consistent with `max_cases: 8`]. Legs with two tier modules in one VM share the memoized graph, so peak is the same.
- `.planning` alias install race [V: `16-RESEARCH.md:17-18`]: `install_legacy_read_aliases!` writes into the live `.planning` tree of that runner's checkout; each leg has its own checkout, so no cross-leg race. Modules remain `async: false` inside a leg.
- Cross-leg state: module order is already seeded-random in ExUnit, so tests cannot rely on another module having run [I]; no test reads `MIX_TEST_PARTITION` [V: grep of `test/`, `lib/`, `mix.exs`, `bin/`; there is no `config/` dir].

## 6. Union-of-legs integrity

Guarantees that already exist: (1) the pin forces matrix list `[1..N]`, one `MIX_TEST_PARTITION: ${{ matrix.partition }}` line, and `--partitions N` with the same N (`ci_shape_test.exs:612-627`); (2) the Mix rule above, verified in source for 1.18.5 and 1.20.4, partitions the sorted full file set so each file is on exactly one leg; (3) `ci-gate` fails on any non-success leg; (4) Phase 16 proved the union of legs equals the unpartitioned dry run (`cmp`-identical, 1055 tests, N=2,3,4; `16-PARITY.md`).

Recommendation (honest cost judgment under INT-20261205-07): **no standing in-CI union step.** A per-run `--dry-run` comparison would add about 25 to 30 s plus ten workflow lines to guard against a Mix algorithm change that the source shows is stable, and the pin already guards the only plausible local drift (a dropped or mislabeled leg). Instead, produce two cheap one-off receipts at this phase:
1. Local, once on the final head: re-run the Phase 16 simulation for N=4 only (`MIX_TEST_PARTITION=p mix test --partitions 4 --dry-run --include prod_guard --include release --include floor --include core`, four sequential runs about 6 s each) and `cmp` the sorted union to the unpartitioned dry run; record under the phase evidence directory.
2. Hosted, from the after-runs' logs: sum the per-leg `Result:` lines (core prints `Result: N passed (P properties, T tests), E excluded`; floor prints `P properties, T tests, F failures, X excluded`) and compare with the unpartitioned baseline: core `1108 passed (29 properties, 1079 tests), 10 excluded` and floor `29 properties, 1089 tests, 0 failures, 7 excluded` [V: logs of run 47605587707]. The per-leg counts also tell you the real balance.
Add the standing check only if a later phase changes the file layout rule; defer, no ADR.

## 7. Measurement plan for CIPATH-05

- **Triggers [V: `ci.yml:3-15`]:** `pull_request`, `push` to `main`, two schedules, `workflow_dispatch`. A dispatch run also starts `nightly` (about 21 min, 1258 s in run 47604368745's era) and `ci-health`, and `ci-gate` needs `nightly`, so dispatch makes the gate time useless for critical-path comparison; its concurrency group includes `run_id`, so dispatches do not cancel each other. Prefer **`gh run rerun <PR run id>`** (same run, same head, new attempt; `nightly`/`ci-health` stay skipped on a PR event). Record attempt numbers; `bin/ci_health` ignores attempts above 1 (`:60`), so reruns do not pollute its percentile sample [V]. No `[ci skip]`, no empty commit; one normal note commit before the final head, and every earlier run on a stale head is excluded.
- **Collect on the final head, three exact-head samples:** the PR's own run (attempt 1) plus two reruns. For each attempt: `gh run view <id> --attempt <n> --json jobs,createdAt` and compute, per attempt: each leg's `completedAt - startedAt`; `core_max`, `floor_max`; `critical = max(core_max, floor_max)`; the `ci-gate` completion minus `createdAt` (the same quantity `bin/ci_health` uses); step durations per leg (checkout/setup/host/compile/test) and ExUnit `Finished in` per leg from logs (`gh api --allow-escape-sequences repos/.../jobs/<job id>/logs`).
- **Comparison, stated in this order:** (a) CIPATH-01 baseline medians core 10:52, floor 11:21 (n=11, `CI-PERFORMANCE.md:49-52`), critical = floor median 11:21; (b) Phase 16 unpartitioned split heads, 47604368745 (core 10:10, floor 11:26, gate 11:36) and 47605587707 (core 9:22, floor 11:17, gate 11:24); (c) Phase 15 memo-only sample 47577640215 (core 8:56, floor 8:54, gate 9:06), the only head cheaper than the split. Saving = baseline critical minus the after median of `critical` (and of gate time). The baseline run-to-run spread is 2 to 3 minutes, so state the median of three and the range, and do not claim precision finer than that. The matrix also changes the test count basis (split heads add modules), so (b) is the like-for-like code state.
- **Stop rule:** median saving versus (a) under 2:00 means the record says so, names the next bottleneck (from the per-leg step table: the exclusions leg, the 22 s per-leg graph, or fixed setup), and the phase stops at that finding; no gate, lane, job, test or coverage is removed to chase it. Prediction: about 6.5 to 7 minutes saved (floor critical about 4:30 plus gate 5 s versus 11:21), so the 2-minute rule is expected not to trigger [I].
- **Flake handling:** `RedactTest` and `CatalogPerformanceTest` are wall-clock assertions that flaked on hosted runners before (`CI-PERFORMANCE.md:60`, `:64`); do not rerun to hide a failure: a failed attempt is recorded and the cause is named, a green rerun is a new sample only if its head is the final one.
- First-run duties: read real check-run names (`gh run view <id> --json jobs`), read `needs` JSON for `ci-gate`, compute per-leg balance, then (if the leg 3 or leg 2 host group makes it the critical leg by more than about 20 s) retune the two `if:` digits in the same PR before the three after-samples. One retune at most; digits only.

## Standard Stack and don't-hand-roll

No new packages, actions or dependencies (ADR 0018). Reuse: Mix's own `--partitions` + `MIX_TEST_PARTITION`; GitHub's native matrix and `needs` aggregation; `gh run view --json jobs`; `bin/lane` is not needed. Do not hand-roll: a file-splitting script, a union-check job, a timing artifact upload (the per-leg `jobs` JSON already holds step times), or a per-leg cache layer. Package Legitimacy Audit: none, no packages installed.

## Common Pitfalls

1. **Host checks on leg 1** make the heaviest leg the critical path (282 s vs 208 s core; 329 vs 271 floor). Place them on legs 3 and 2 and retune from the first run.
2. **Leg table is a snapshot** (`16-PARITY.md`): adding or renaming a test file sorting before index 22 shifts residues; record measured legs, do not hard-code expectations in docs.
3. **Gate stays green with a missing leg only if the pin is weakened**: never edit the pin in this PR (ADR 0021), and never lower N in the matrix without `--partitions` (rejected by `:partition_list`).
4. **Floor timeout cancelled leg** reports `cancelled`; the gate fails it; do not raise the literal to recover (CONTEXT). Phase 16 run 47590277668 shows the cancel mode.
5. **Stale-head receipts:** any note commit after CI starts invalidates earlier runs (CLAUDE.md); track the final head and rerun that one.
6. **Mixed measurement bases:** compare job duration (queue excluded) with job duration and gate time with gate time; a dispatch run's gate time includes `nightly`.
7. `docs --warnings-as-errors` and `compile --force` repeat on every core leg: expected, not a regression to chase.

## Validation Architecture

| Property | Value |
|----------|-------|
| Framework | ExUnit (Elixir 1.20.4 / OTP 29.1.2 latest lane; 1.18.5 / OTP 27 floor) |
| Pin test | `mix test test/contract/ci_shape_test.exs` (134 tests, passes unedited with the draft) |
| Workflow lint | `actionlint` (present at `/opt/homebrew/bin`; the `security` job runs it plus zizmor) |
| Full suite | hosted CI is the receipt (CLAUDE.md: scoped local checks only) |

| Req | Behavior | Check | Exists |
|-----|----------|-------|--------|
| CIPATH-04 | matrix shape, 1..N, env, names, 250 lines, SHA pins, literal timeouts | `ci_shape_test.exs` | yes |
| CIPATH-04 | shell/syntax of the consolidated scripts | `actionlint` locally; `act` is under a recorded no-retry stop, do not retry | yes |
| CIPATH-04 | union of legs equals unpartitioned set | local one-off dry-run `cmp` + hosted per-leg `Result:` sums (section 6) | one-off |
| CIPATH-05 | critical path and saving | `gh run view --json jobs` on three attempts | evidence file |

Wave 0 gaps: none. Quick local sequence before push: `mix test test/contract/ci_shape_test.exs && actionlint <ci.yml>` (zizmor/actionlint also run in hosted `security`).

## Security Domain

ASVS V1/V14 style only: no new inputs. The `run: |` blocks interpolate no `${{ }}` expressions (only `matrix.partition` as a numeric env value and in `if:`), so no script-injection surface; actions stay SHA-pinned, `permissions: contents: read` stays, `persist-credentials: false` stays. zizmor runs in `security` on the changed file.

## Risks and plan breakdown (3 plans)

| Plan | Scope | Riskiest assumption |
|------|-------|---------------------|
| 17-01 | Edit `ci.yml` (matrix, gated scripts, timeouts, N=4); local pin test, `actionlint`, N=4 dry-run union `cmp`; push the branch and open the PR (standing authorization INT-20261109-01) | The count-proxy leg weights: the host-group legs (3 and 2) may not be the lightest, so the critical leg could be about 20 to 40 s worse than modeled; mitigated by one digit retune |
| 17-02 | Docs in the same PR: ADR 0017:39 agent-merge text with the real leg names read from the first hosted run, `CI-PERFORMANCE.md` recompute query; first-run readout (names, `needs` JSON, per-leg balance); at most one retune commit | `needs.core.result` aggregation and default leg naming behave as documented [A]; if a leg name differs, the ADR text follows the observed name only |
| 17-03 | After-samples (PR run plus two reruns on the final head), `CI-PERFORMANCE.md` record with median and range, stop rule, closeout PR with receipt and learnings | Reruns on one head are not independent of runner conditions, and a wall-clock test (`RedactTest`, `CatalogPerformanceTest`) can flake; the saving claim must carry the 2 to 3 minute variance, and a flake is recorded, not hidden |

Open questions: (1) leg choice 3/2 versus CONTEXT's `matrix.partition == 1` wording: the planner should treat the context text as the "once per lane" requirement and the leg index as discretion (pin-verified); record the owner-visible reason (section 3, pitfall 1). (2) Whether to name legs explicitly (+1 line each) for stable check names; both pass the pin. (3) Optional later: move `compile --no-optional-deps --force` and the credo/docs lint to one leg only if a measurement shows it is the next bottleneck.

## Assumptions Log

| # | Claim | Risk if wrong |
|---|-------|---------------|
| A1 | Non-tier file times are proportional to test count | Host-group leg placement or critical-leg estimate off by tens of seconds; retune from run 1 |
| A2 | Hosted runner is 4 vCPU / 16 GB and the free-plan concurrent-job limit (20) is not hit by about 11 jobs per run | Queue time appears in leg start; shown by `createdAt` vs `startedAt` |
| A3 | `needs.<matrix job>.result` aggregates legs; default leg name is `core (N)` | Gate semantics or ADR names differ; confirmed by run 1 |
| A4 | Duplicate `cache/save` on a `main` miss warns only | Red leg on main push; then add `if:` to the save step (needs an action line trade-off) |
| A5 | `gh run rerun` keeps the head and the PR merge ref | Sample on different content; verify `headSha` and `event` per attempt |

## Sources

[V] Local: `.github/workflows/ci.yml`, `test/contract/ci_shape_test.exs`, `.github/actions/setup/action.yml`, `bin/ci_health`, `bin/verify_*`, `mix.exs:59-71`, `16-PARITY.md`, `16-RESEARCH.md`, `evidence/*.tsv`, `CI-PERFORMANCE.md`, ADR 0017 (lines 25, 33-39), ADR 0026 (line 16), Elixir sources `1.20.4-otp-29` and `1.18.5-otp-27` `lib/mix/lib/mix/tasks/test.ex`. Hosted: `gh run view` JSON and job logs for runs 47604368745, 47605587707, 47577640215, `gh api repos/szTheory/fablebook/rules/branches/main`. Scratch run of the 134-test pin and `actionlint` against the draft.
[A] GitHub Actions matrix/`needs`/cache semantics and runner sizes from training knowledge; not re-fetched this session.

**Valid until:** 2026-12-19 (test-file sort order and leg weights change with any new test file)

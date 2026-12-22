# CI and release efficiency

Owner direction: INT-20261029-08, INT-20261029-09, INT-20261118-01, [INT-20261120-13](intent/sources/2026-11-20-13-automated-verification-and-resource-hygiene.md), [INT-20261125-08](intent/sources/2026-11-25-08-ci-cd-efficiency-and-resource-hygiene.md), and [INT-20261204-06](intent/sources/2026-12-04-06-automation-first-verification-reaffirmed.md). This is the standing home for CI/CD timing reviews, measured opportunities, and resolved performance decisions. Review it after each completed CI or release/CD run; use measured history, preserve quality, and do not trigger a run just to produce a receipt.

## Operating policy

1. After each completed CI run and release/CD run, review job and step durations, the critical path, runner time, repeated setup or work, retries, serialization, and evidence-output volume. Review several comparable runs before treating one slow result as a trend.
2. Improve recurring feedback time only when there is a measured benefit. Keep every supported runtime lane and the same behavior, security, publication, and recovery guarantees. Record a useful result or why no change is justified; do not create a CI run just to write down its URL.
3. Prefer removing duplicate work and avoidable waits. Do not add caches, concurrency, dependencies, trigger skips, or weaker checks by default. Demonstrate that the optimization preserves trust boundaries and coverage before keeping it.
4. Put checks in CI when stable behavior needs protection on recurring changes. Use local or throwaway checks for one-off investigations and historical evidence. A useful check does not automatically belong in CI.
5. Keep workflow timing and quality budgets visible. The scheduled `ci-health` job is the rolling signal; investigate a repeated regression rather than reacting to one noisy run. Batch receipts with the substantive PR and link the measured run there.
6. Before long suites or resource-intensive processes, run the cheapest reliable checks for the changed scope: required planning preflight, artifact/schema/citation validators, lane doctors, and focused tests. Before adding a repeated CI preflight, compare its cost on every passing run with the downstream runner time it could avoid. Keep the full lanes and all coverage after any fast-fail check.
7. Before hosted CI, run as much of the exact affected workflow locally as the environment supports. Prefer the native pinned lane commands; use `act` when architecture, toolchain, services, and required inputs match. Record any part that cannot be reproduced. Local results supplement and never replace required hosted receipts. An existing `act` no-retry stop remains until its cause changes.
8. Give task-owned Docker resources distinctive names such as `fablebook-<task>-<purpose>`, track what the task creates, and remove only those exact resources afterward. Never use broad prune commands. When resource-intensive work ends, confirm its processes have exited, close task-owned database/network connections, and remove temporary artifacts without disturbing unrelated owner resources.

## Hosted Phase 24 e2e lane — 2026-12-19

Owner direction: INT-20261029-08, INT-20261120-13, INT-20261125-08. Evidence: [`24-e2e-receipt.md`](phases/24-canvas-browser-proofs-and-e2e-lane/evidence/24-e2e-receipt.md).

Exact code-head run [50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412) on head `77521a4` (event `pull_request`, conclusion `success`) added the one digest-pinned `e2e` job to `ci-gate.needs`. Durations are job `completedAt` minus `startedAt`; critical path is the larger of the slowest core leg, the slowest floor leg and `e2e`; gate time is `ci-gate` completion minus run creation.

| Measure | Value |
|---|---|
| `e2e` job | 133 s |
| longest non-gate job | floor (1), 363 s |
| critical path | 363 s (floor (1)); `e2e` finished 230 s under it |
| queue (created to first start) | ~24 s |
| gate time | 394 s |
| wall (first start to last finish) | 371 s |

The `e2e` lane is not on the critical path. It runs in parallel under floor (1), so the measured wall time is set by the partition legs, not by the browser proofs. Against the Phase 23 PR receipt (wall 348 s, longest job 299 s) this run is wall 394 s and longest job 363 s; that difference is partition-leg run-to-run variance, and one run per side cannot separate it from the added lane. No speedup is claimed.

Conclusion: no safe CI change is identified. The `e2e` job adds no wall time on this run because it is parallel and 230 s under the critical path; removing or sharding it would duplicate the image pull and host compile for no measured gain. Every gate, lane, job, test and coverage item is preserved; a red `e2e` job still fails `ci-gate`.

## Hosted v0.15 Phase 21 fast lint job and measured result — 2026-12-09

Owner direction: INT-20261206-01 (SUITE-06, SUITE-07), INT-20261209-02 and INT-20261209-03 (probe branches); ADR 0017 (the budgets and gates this phase kept). Evidence TSVs live in `.planning/phases/21-fast-lint-job-and-measured-result/evidence/` (`hosted-attempts.tsv`, `lint-steps.tsv`, `lint-cache.tsv`, `baseline-legs.tsv`, `critical-path.tsv`, `lint-ttf.tsv`, `local-lint.tsv`).

PR #152 (`.github/workflows/ci.yml` only, plus planning) squash-merged as `549c786f8c8ef9b5a8820cf35f48b7e246bf14fb` on reviewed head `8af105bc489a4070b0a9fa295483e7c70bb78930`. It adds a parallel `lint` job (format check, `compile --warnings-as-errors`, `credo --strict`, xref cycles; no `needs`; `timeout-minutes: 10`) and puts it in the `ci-gate` needs. One run, three attempts of the same pull_request run on the same head, all jobs and `ci-gate` green each time: [attempt 1](https://github.com/szTheory/fablebook/actions/runs/48432137344/attempts/1), [attempt 2](https://github.com/szTheory/fablebook/actions/runs/48432137344/attempts/2), [attempt 3](https://github.com/szTheory/fablebook/actions/runs/48432137344/attempts/3). Every attempt was checked: `headSha` `8af105bc`, event `pull_request`, none excluded. The attempts are reruns of one head, so they are not independent samples.

Durations are job `completedAt` minus `startedAt` (queue excluded; queue was 1 to 3 s for every job in every attempt); critical path is the larger of the slowest core leg and the slowest floor leg; gate time is `ci-gate` completion minus the first job's creation.

| Attempt | core 1 / 2 / 3 / 4 | floor 1 / 2 / 3 / 4 | dialyzer | security | lint | critical path | gate time |
|---|---|---|---|---|---|---|---|
| 1 | 180 / 151 / 305 / 251 s | 226 / 173 / 237 / 291 s | 28 s | 29 s | 37 s | 305 s | 312 s |
| 2 | 183 / 144 / 291 / 281 s | 305 / 164 / 319 / 311 s | 30 s | 36 s | 33 s | 319 s | 327 s |
| 3 | 244 / 156 / 299 / 274 s | 226 / 130 / 326 / 247 s | 22 s | 34 s | 38 s | 326 s | 334 s |

Median critical path 319 s (5:19), range 305 to 326 s. Median gate time 327 s (5:27), range 312 to 334 s. Median lint job 37 s, range 33 to 38 s.

Comparison, in order, from `critical-path.tsv`:
- Against the v0.14 median (273 s critical, 277 s gate; range 4:24 to 6:23 over three attempts): critical +46 s, gate +50 s, a `regression` on its face.
- Against the three same-era baselines without a lint job: Phase 19 PR run 48385071553 critical 318 s (its legs queued 30 to 157 s, gate 477 s); Phase 20 PR run 48425204911 critical 321 s, gate 328 s; main `a5ad039` run 48426289461 critical 293 s, gate 300 s. Baseline critical range 293 to 321 s. The median 319 s sits inside it (26 s above the lowest, 2 s below the highest) and the gate median 327 s against 300 and 328 s, so `no measurable change` attributable to the lint job. Attempt 3 (326 s) is 5 s above the slowest baseline and stays in the median.
- The critical path had already drifted above the v0.14 4:33 before the lint job existed (293 to 321 s on main and Phase 20); that drift is pre-existing and is not claimed or fixed here. The lint job's own effect is the difference to the same-era baselines, which is within run-to-run noise.
- Lint finished before the slowest core or floor leg in all three attempts (37 s against 305 to 326 s), so it adds nothing to the critical path.

Lint job (`lint-steps.tsv`, `lint-cache.tsv`): median per-step seconds checkout 6, setup 10, format 1, credo 7, compile 8, xref 0, whole job 37 s. The setup step reported a cache hit on `mix-Linux-X64-OTP-29.1.2-v1.20.4-otp-29-test-495d116eff12af21` in both `lint` and `core (1)` in all three attempts. Only compiled dependencies are cached, so the project compile is cold on every pull request run (7 to 11 s); a cold dependency cache was never observed and its cost is `not measured`.

Time to first failure for a deliberate lint error (`lint-ttf.tsv`): four throwaway draft probe pull requests (#153 to #156) branched from `main` after the merge, each adding one deliberate error, each run cancelled once the `lint` job failed, each PR closed unmerged and its branch deleted. The judged figure is the larger of the push-based seconds (local push clock to lint completion) and the creation-based seconds (run creation to lint completion).

| Probe | Error | Failing step | From run creation | From push (judged) | Lint job |
|---|---|---|---|---|---|
| 1 (#153) | Credo (`IO.inspect/1` in `lib`) | `credo --strict` | 33 s | 45 s | 30 s |
| 2 (#154) | format | `format --check-formatted` | 28 s | 36 s | 24 s |
| 3 (#155) | Credo | `credo --strict` | 31 s | 37 s | 28 s |
| 4 (#156) | Credo | `credo --strict` | 34 s | 40 s | 31 s |

Rule fixed in advance (plan 02): the median over the three Credo probes of the judged time at or below 150 s is `met`. Median 40 s (45, 37, 40), so the verdict on about two minutes is `met`; the format probe took 36 s. Compile and xref were skipped in each probe because the earlier step failed. This is the failure time of the `lint` job itself. The required `ci-gate` check and the run conclusion report only at gate time (about 5 minutes, 312 to 334 s above), because `ci-gate` waits for every needs job, so a pull request's overall check does not turn red any sooner; the earlier signal is the red `lint` job. The four probes ran within four minutes in one runner pool, so they are a small sample and not independent.

Cost: the lint job adds a median 37 s of runner time to every run, about 1.9% of the roughly 1910 runner-seconds of attempt 1 (sum of all job durations), while it runs beside the legs and never on the critical path. Against that, a Credo or format error is shown red at about 40 s instead of after the 8-leg matrix and `ci-gate`. Under Operating policy 6 this is a recurring runner-minutes cost traded for earlier feedback on errors, not a wall-time saving, and no saving is claimed for it.

Findings that shaped the file: shellcheck SC2209 fired four times under actionlint on a bare `MIX_ENV=test` command prefix (read as a command assignment), so the prefix is quoted `MIX_ENV="test"`; and the existing `ci_shape_test` gate-comment control caps the file at 247 lines because inserting the comment lines into the gate step pushes a block-style `with:` variant to 251, so `with:` is flow-style and the seven blank separator lines were removed (243 to 247 lines, cap 250).

Method deviation: the planned probes were to be pushed from the merged pull request's branch. They were branched from `main` after the merge instead, and the local pre-push hook runs the same Credo check, so the deliberate-error heads were pushed with `--no-verify` on throwaway branches only, under the owner's explicit authorization (INT-20261209-03); an earlier push without it was denied and aborted cleanly.

Not run: the post-merge `main` run of `549c786` as a sample; the `nightly` workflow and the manual dispatch path; `act` (recorded ARM64/amd64 setup-beam stop, INT-20261120-13, cause unchanged); cold dependency cache cost; the logs of attempts beyond the step and cache lines extracted; per-leg test result counts (`not-run` in the TSVs).

Policy: no gate, lane, job, test, golden, Muex floor or coverage was removed or lowered; `ci.yml` is 247 lines with three workflows and no `paths` filter; nothing was released, tagged, published or deployed; the four probe pull requests were closed unmerged. `_build` caching from pull request runs stays Owner-gated (ADR 0017 amendment).

Recompute with `gh run view <id> --attempt <n> --json event,conclusion,headSha,createdAt,jobs -q '. as $r | .jobs[] | [$r.event, ($r.headSha[0:8]), .name, .conclusion, .startedAt, .completedAt] | @tsv'`.

## Local v0.15 Phase 20 evidence-based trimming and lint-ready CI shape pin — 2026-12-09

Owner direction: INT-20261206-01 (SUITE-05) and INT-20261209-02. Evidence TSVs live in `.planning/phases/20-evidence-based-test-trimming-and-lint-ready-ci-shape-pin/evidence/` (`trim-decisions.tsv`, `trim-measurements.tsv`, `suite-totals.tsv`, `slowest-core-p20.tsv`, `slowest-floor-p20.tsv`, `parity.tsv`, `muex-floors-local.tsv`, `local-runs.tsv`). Every figure is a local developer-machine observation under host load 8 to 13 from unrelated processes; no hosted figure exists before the exact-head hosted run, which is recorded in the PR description. The tested revision for the p20 rows is `a00fe45`; the base-main rows ran the same machine with `test/` restored from `origin/main` (`fe15efd`) and restored afterwards (no worktree).

### Per-candidate decisions

| Candidate | Phase 19 rank and seconds | Decision | Core wall before to after (median) | Floor wall before to after (median) | CPU (before to after) | Proof | Reason |
|---|---|---|---|---|---|---|---|
| C-hex-publish | core 2 at 34.1 s, floor 3 at 32.0 s | kept (owner review) | 40.39 to 34.33 s; 4 interleaved pairs 66.1 to 50.8 s | 51.11 to 38.66 s | core 3-run 7.6 to 9.74 s (+28%, noisy); core interleaved 10.73 to 10.02 s (-6.6%); floor 9.72 to 9.13 s (-6.1%) | same 61 tests; mutation proofs through the new path | Bounded ordered concurrency (min of schedulers and 4) over the 10 independent fixtures; ancestry (410 ms per call) dominates so the ceiling is about a third. The strict 3-run CPU figure breaches the 10% limit on a noisy host, the controlled pairs show no growth; owner accepted as kept |
| C-intent-corpus | core test 1 at 12.3 s, module 7 at 15.5 s | kept | 17.21 to 4.24 s | 13.44 to 4.29 s | core 19.99 to 5.43 s; floor 15.05 to 5.57 s | 22 tests unchanged plus one equivalence property; mutation proofs | One corpus read per module and a prefilter that skips lines without `INT-` or `ADR`; the prefilter is proven equal to the unfiltered scan by a property |
| C-receipt-footer | core module 4 at 23.6 s, floor 4 at 30.9 s | kept (owner review) | 69.17 to 75.19 s (not separable) | 61.77 to 75.85 s (not separable) | not separable under load | removed test measured 1006 ms core and 612 ms floor (median); mutation proofs | 14 to 13 tests; the standalone bad-footer test duplicated the bad-footer kind test, which now carries `count_mismatches == []`. The 3-run whole-file keep rule is not demonstrable by wall time (about 55 s of shared setup); kept on the per-test evidence |
| C-receipt-construction | same row | unchanged | n/a | n/a | n/a | construction about 10% of the kind tests, at most 15% | Below the 25% bar; the verifier dominating is the point of the control |
| C-graph-digest | core 3 and 4 acceptance tests, about 1 s per warm call | reverted (no edit) | 1.315 s warm call | 1.404 s warm call | none | cost map: `Memo.digest` of the graph 78.3M reductions, 1.25 s, 76% of the call | Every sound key must hash every byte of every graph value; identity keys, an embedded digest or `phash2` alone are unsound, parallel walking only moves CPU |
| C-exclusions-floor | core 3 at 27.8 s, floor 2 at 41.1 s | explained (no edit) | module 108.87 s (two module runs) | module 116.20 s | none | `exclusions-lane-explain.tsv` | Floor-only witnesses (3707 ms) against core-only (2789 ms) explain 918 ms of the 9.85 s top-40 difference; the rest is shared tests inside a 6 s range under load 11 to 13; no covering duplicate named, so nothing deleted |

### Kept unchanged

| Candidate | Phase 19 rank and seconds | Decision | Reason |
|---|---|---|---|
| C-debugger-remainder | core 1 at 41.6 s, floor 1 at 47.4 s | unchanged | Guards test-support and the installed OTP inventory; no-mutation-signal is not evidence to delete it; no covering duplicate is named |
| C-bundle-task-property | core module 8 at 4.2 s, floor 7.6 s | unchanged | A redaction property; listed-not-killing is first-killer attribution only and Muex cannot say it is not the unique killer |
| C-builder-sec04 | core 9 at 3.9 s, floor 10 at 5.5 s | unchanged | builder.ex scored 100 locally; Muex cannot say which file uniquely kills |

### Paired suite wall time (`suite-totals.tsv`, seed 19001)

| lane | base-main | p20 | change | tests total |
|---|---|---|---|---|
| core | 395.7 s (89.4 s async, 306.3 s sync) | 327.3 s (38.5 s async, 288.8 s sync) | -17.3% | 1132 to 1173 (+41) |
| floor | 355.3 s (69.3 s async, 286.0 s sync) | 394.2 s (45.0 s async, 349.2 s sync) | +10.9% | 1148 to 1189 (+41) |

Module seconds before to after (core / floor): HexPublishTest 55.07 to 24.55 s / 42.48 to 28.37 s; IntentTest 18.84 to 2.19 s / 15.96 to 2.48 s; ReceiptMemoTest 25.83 to 23.16 s / 26.22 to 34.96 s; TierSweepExclusionsTest (not edited) 27.83 to 34.81 s / 40.31 to 52.28 s. The two receipt-calling tests: installed-wide acceptance 13.37 to 10.73 s core, 11.29 to 11.16 s floor; saved-settings acceptance 11.81 to 10.68 s core, 7.21 to 7.44 s floor.

Honest net effect: the run-to-run spread on this machine is 3 to 4 percent, and both lane changes are outside it but point in opposite directions. The unedited `TierSweepExclusionsTest` moved by +7.0 s on core and +12.0 s on floor, and the core async phase differs by 51 s with no change, so host load dominates the whole-suite wall time. No net suite wall win is claimed on either lane. The measured effects are at module level (HexPublishTest -30.5 s core and -14.1 s floor, IntentTest -16.7 s core and -13.5 s floor); the footer merge saves about 0.6 to 1 s and is invisible in whole-suite wall time. The suite grows by 41 tests, all in `ci_shape_test.exs` (the lint controls), at about 0.7 s of module time.

### Lint-ready shape pin

`test/contract/ci_shape_test.exs` accepts a well-formed `lint` job in `ci.yml` and the ci-gate `needs`, still accepts today's `ci.yml`, and rejects every wrong form with exactly one rule (17 controls per family, a 250 and 251 line boundary pair and bash and jq gate-behavior controls). Two residuals for Phase 21: an absent lint job is accepted by design, so Phase 21's own acceptance must grep for the `lint` job id; and `ci.yml` is 243 lines with 7 blank separators while a minimal lint job needs 12 lines, so Phase 21 must remove all 7 blank separators (248) and use a `MIX_ENV=test` command prefix instead of a job-level `env:` (2 more lines) to stay at or under 250 without removing a gate.

### Muex floors measured locally (`muex-floors-local.tsv`)

Markup 100.0 (floor 100, 94 mutants), Redact 100.0 (floor 100, 155 mutants) and Publish 82.03 (floor 82, 158 mutants), all complete and all exit 0. Publish clears its floor by 0.03 points. The hosted weekly run of 2026-12-07 stopped at Controls.Cast (48.82 below 80, 52 mutants timed out) before reaching them and stays untriaged.

### Not-run list

Each item below is `not-run`, never `pass`.

- Every hosted figure: the exact-head hosted run and per-leg durations are recorded in the PR description for the exact head.
- Muex floors not measured locally: Fablebook.HTML.Tokenizer (100), Fablebook.Controls.Cast (80), Fablebook.URLState (80); weekly lane only.
- `act` is not re-attempted (recorded ARM64/amd64 setup-beam blocker unchanged, INT-20261120-13).
- Any hosted benefit of the bounded concurrency in HexPublishTest is unmeasured until the exact-head hosted run and its critical path are compared with the Phase 19 hosted run (critical path 5m18s) and the v0.14 median of 4:33.

### Policy

Nothing was skipped, excluded or lowered: no gate, golden, Muex floor, StreamData `max_runs` or negative control changed, no `paths:` filter was added and no lane was skipped.

## Local v0.15 Phase 19 receipt memoization and cost profile — 2026-12-06

Owner direction: INT-20261206-01 (SUITE-03, SUITE-04). Evidence TSVs live in `.planning/phases/19-receipt-memoization-and-cost-profile/evidence/`; every figure below is computed from them. The tested revision for the after rows is `f8db24e` (plan 02's memoized verifier plus its docs commit); the before rows are at `d0013d2`. All figures in this section are local developer-machine observations, one run each; none is a hosted figure except the per-leg table in (c). Reductions are the deterministic comparison (ADR 0015); wall seconds are observations.

### Per-call cost before and after (`receipt-cost.tsv`)

The same committed probe (`receipt-cost-probe.exs`) ran in one VM per lane on the live graph receipt (core 318,464 lines, floor 292,786 lines). Call 1 of an operation is cold in that VM, calls 2 and 3 are warm. The roadmap's 6.6 to 8.7 s per `assert_receipt!` call is the hosted v0.14 audit figure; the local figures below are not hosted figures and are never mixed with it. The local before figures were 6.3 to 6.9 s warm and 11.3 to 13.2 s cold on a busy machine (plan 01); the memoized warm call is 1.07 to 1.54 s.

| lane | operation | call | cold or warm | before (seconds / reductions) | after (seconds / reductions) |
|---|---|---|---|---|---|
| core | `verify_receipt_lines` | 1 | cold | 2.48 s / 138.8M | 1.70 s / 144.3M |
| core | `verify_receipt_lines` | 2 | warm | 2.43 s / 139.0M | 0.18 s / 12.9M |
| core | `verify_receipt_lines` | 3 | warm | 3.47 s / 140.9M | 0.05 s / 12.4M |
| core | `assert_receipt` | 1 | cold | 11.30 s / 605.1M | 2.85 s / 225.5M |
| core | `assert_receipt` | 2 | warm | 6.91 s / 356.8M | 1.30 s / 103.7M |
| core | `assert_receipt` | 3 | warm | 6.29 s / 355.2M | 1.07 s / 102.7M |
| core | `rejected_wrong_lane` | 1 | rejection (never cached) | 3.18 s / 141.0M | 1.28 s / 143.2M |
| core | `rejected_wrong_lane` | 2 | rejection (never cached) | 3.02 s / 140.6M | 1.59 s / 144.9M |
| floor | `verify_receipt_lines` | 1 | cold | 4.09 s / 135.1M | 2.49 s / 135.9M |
| floor | `verify_receipt_lines` | 2 | warm | 1.82 s / 126.4M | 0.06 s / 11.2M |
| floor | `verify_receipt_lines` | 3 | warm | 3.06 s / 129.4M | 0.06 s / 11.2M |
| floor | `assert_receipt` | 1 | cold | 13.21 s / 568.5M | 2.24 s / 206.3M |
| floor | `assert_receipt` | 2 | warm | 6.60 s / 329.9M | 1.16 s / 93.6M |
| floor | `assert_receipt` | 3 | warm | 6.45 s / 329.2M | 1.54 s / 95.5M |
| floor | `rejected_wrong_lane` | 1 | rejection (never cached) | 3.11 s / 131.4M | 1.41 s / 132.2M |
| floor | `rejected_wrong_lane` | 2 | rejection (never cached) | 1.93 s / 126.7M | 1.58 s / 133.6M |

Mean of the two warm `assert_receipt!` calls (2 and 3), the SUITE-03 comparison:

| lane | before seconds | after seconds | ratio | before reductions | after reductions | ratio |
|---|---|---|---|---|---|---|
| core | 6.60 s | 1.19 s | 0.18 | 356.0M | 103.2M | 0.29 |
| floor | 6.53 s | 1.35 s | 0.21 | 329.5M | 94.6M | 0.29 |

Both ratios are well under the 0.5 bound on both lanes. Reading the rows: a hit of `verify_receipt_lines!` costs 11M to 13M reductions (0.05 to 0.18 s) against 126M to 144M for a miss; the cold first `assert_receipt!` call dropped from about 600M reductions to about 210M to 225M. The rejected wrong-lane receipt still costs a full verification each time (131M to 145M reductions, never cached), as intended. The residual warm `assert_receipt!` cost is the ownership fingerprint (a digest of the whole graph, about 1.0 s in the planning-time probe, not re-measured here) plus the hit-path digest of the receipt lines.

### Suite wall time before and after (`suite-totals.tsv`)

Command per lane: `bin/lane <lane> test --slowest 40 --slowest-modules 20 --seed 19001`, run one lane at a time, exit status 0 on both. These are observations, not gates.

| lane | stage | revision | wall | summary |
|---|---|---|---|---|
| core | before | `d0013d2` | 668.3 s (machine was loaded; plan 01 flagged it as unfit for a wall comparison) | 1116 passed (29 properties, 1087 tests), 16 excluded |
| core | after | `f8db24e` | 315.9 s (60.0 s async, 255.8 s sync) | 1130 passed (29 properties, 1101 tests), 16 excluded |
| floor | before | `d0013d2` | 310.4 s | 29 properties, 1103 tests, 0 failures, 9 excluded |
| floor | after | `f8db24e` | 351.7 s (53.6 s async, 298.0 s sync) | 29 properties, 1117 tests, 0 failures, 9 excluded |

Honest net effect: the suite is not faster. Memoization removed most of the work in the two receipt-calling tests (saved-settings receipt acceptance test: floor 20.7 s to 7.8 s, core 38.5 s on the loaded run to 9.0 s; debugger installed-wide acceptance test: floor 19.9 s to 10.3 s, core 32.5 s to 10.0 s), but plan 02's focused file `test/fablebook/receipt_memo_test.exs` adds 14 tests that cost 23.6 s (core) and 30.9 s (floor) of module time; the graph build in its `setup_all` is shared with the other receipt tests in a full run. On the floor lane the module sums are: acceptance module 32.9 s to 24.8 s, saved-settings module 33.4 s to 17.3 s, a saving of 24.2 s, against the new file's 30.9 s, a net of +6.7 s. On core, against the planning-time module figures (acceptance 34.5 s, saved-settings 34.2 s; the before run is unusable), the saving is 27.7 s against 23.6 s, a net of about -4 s, inside the 3 to 4 percent run-to-run spread, so core wall time is reported as no measurable change (315.9 s against the planning-time 310.1 s). The floor wall time rose 41.3 s (13 percent), which is outside the spread; the module sums explain only a small part of it, one run per lane cannot separate load from change, and no cause is claimed. The per-call cost win is real and measured; a suite wall win is not demonstrated and is not claimed.

### Ranked cost profile (`slowest-core-after.tsv`, `slowest-floor-after.tsv`, `hosted-legs.tsv`)

Core, 15 slowest tests (share of the 315.9 s wall):

| # | seconds | share | test | file |
|---|---|---|---|---|
| 1 | 12.3 | 3.9% | test every INT and ADR citation in the real corpus exists and is canonical (Fablebook.Planning.IntentTest) | `test/planning/intent_test.exs:145` |
| 2 | 10.1 | 3.2% | test current remainder functions, roots, branches, guards and exclusions reconcile (Fablebook.Contract.TierSweepDebuggerRemainderTest) | `test/contract/tier_sweep_debugger_remainder_test.exs:820` |
| 3 | 10.0 | 3.2% | test debugger installed-wide acceptance composes the current lane evidence (Fablebook.Contract.TierSweepAcceptanceTest) | `test/contract/tier_sweep_acceptance_test.exs:114` |
| 4 | 9.0 | 2.9% | test saved-settings receipt acceptance binds the live graph to current source and ownership (Fablebook.Contract.TierSweepSavedSettingsTest) | `test/contract/tier_sweep_saved_settings_test.exs:493` |
| 5 | 9.0 | 2.8% | test remainder inventory rejects omitted functions, exports, roots and duplicate identities (Fablebook.Contract.TierSweepDebuggerRemainderTest) | `test/contract/tier_sweep_debugger_remainder_test.exs:717` |
| 6 | 7.9 | 2.5% | test interpreter evaluator, loader and debugged-process dispositions reconcile exact lane sources and ownership (Fablebook.Contract.TierSweepDebuggerRemainderTest) | `test/contract/tier_sweep_debugger_remainder_test.exs:483` |
| 7 | 7.8 | 2.5% | test debugger selected-file audit resolves its exact source, export and tier witness (Fablebook.Contract.TierSweepAcceptanceTest) | `test/contract/tier_sweep_acceptance_test.exs:232` |
| 8 | 5.8 | 1.8% | test saved-settings ownership resolves selected and remainder identities from the live lane (Fablebook.Contract.TierSweepSavedSettingsTest) | `test/contract/tier_sweep_saved_settings_test.exs:374` |
| 9 | 4.9 | 1.6% | test trace and breakpoint routes reconcile exact sources and current owner links (Fablebook.Contract.TierSweepDebuggerRemainderTest) | `test/contract/tier_sweep_debugger_remainder_test.exs:256` |
| 10 | 4.8 | 1.5% | test remainder receipt acceptance binds the fresh graph to complete current dispositions (Fablebook.Contract.TierSweepAcceptanceTest) | `test/contract/tier_sweep_acceptance_test.exs:22` |
| 11 | 4.4 | 1.4% | test a warm assert_receipt! costs less than two cold verifications (Fablebook.ReceiptMemoTest) | `test/fablebook/receipt_memo_test.exs:44` |
| 12 | 4.3 | 1.4% | test a rejection after the success is cached still raises with real work (Fablebook.ReceiptMemoTest) | `test/fablebook/receipt_memo_test.exs:93` |
| 13 | 3.8 | 1.2% | test monitor and file-window source branches include exact defaults and routes (Fablebook.Contract.TierSweepDebuggerRemainderTest) | `test/contract/tier_sweep_debugger_remainder_test.exs:129` |
| 14 | 3.4 | 1.1% | test two lane records reproduce the complete original-identity crosswalk (Fablebook.Contract.TierSweepExclusionsTest) | `test/contract/tier_sweep_exclusions_test.exs:329` |
| 15 | 2.9 | 0.9% | test saved-settings dialog and replay have exact lane source and branch coverage (Fablebook.Contract.TierSweepSavedSettingsTest) | `test/contract/tier_sweep_saved_settings_test.exs:107` |

Core, 10 slowest modules:

| # | seconds | share | module |
|---|---|---|---|
| 1 | 41.6 | 13.2% | `Fablebook.Contract.TierSweepDebuggerRemainderTest` |
| 2 | 34.1 | 10.8% | `Fablebook.Contract.HexPublishTest` |
| 3 | 27.8 | 8.8% | `Fablebook.Contract.TierSweepExclusionsTest` |
| 4 | 23.6 | 7.5% | `Fablebook.ReceiptMemoTest` |
| 5 | 22.9 | 7.3% | `Fablebook.Contract.TierSweepAcceptanceTest` |
| 6 | 18.1 | 5.7% | `Fablebook.Contract.TierSweepSavedSettingsTest` |
| 7 | 15.5 | 4.9% | `Fablebook.Planning.IntentTest` |
| 8 | 4.2 | 1.3% | `Mix.Tasks.Fablebook.BundleTest` |
| 9 | 3.9 | 1.2% | `Fablebook.Bundle.BuilderTest` |
| 10 | 3.8 | 1.2% | `Fablebook.Bundle.RedactTest` |

Floor, 15 slowest tests (share of the 351.7 s wall):

| # | seconds | share | test | file |
|---|---|---|---|---|
| 1 | 11.4 | 3.2% | test current remainder functions, roots, branches, guards and exclusions reconcile (Fablebook.Contract.TierSweepDebuggerRemainderTest) | `test/contract/tier_sweep_debugger_remainder_test.exs:820` |
| 2 | 10.3 | 2.9% | test debugger installed-wide acceptance composes the current lane evidence (Fablebook.Contract.TierSweepAcceptanceTest) | `test/contract/tier_sweep_acceptance_test.exs:114` |
| 3 | 10.0 | 2.8% | test a rejection after the success is cached still raises with real work (Fablebook.ReceiptMemoTest) | `test/fablebook/receipt_memo_test.exs:93` |
| 4 | 8.7 | 2.5% | test remainder inventory rejects omitted functions, exports, roots and duplicate identities (Fablebook.Contract.TierSweepDebuggerRemainderTest) | `test/contract/tier_sweep_debugger_remainder_test.exs:717` |
| 5 | 8.5 | 2.4% | test debugger selected-file audit resolves its exact source, export and tier witness (Fablebook.Contract.TierSweepAcceptanceTest) | `test/contract/tier_sweep_acceptance_test.exs:232` |
| 6 | 8.4 | 2.4% | test interpreter evaluator, loader and debugged-process dispositions reconcile exact lane sources and ownership (Fablebook.Contract.TierSweepDebuggerRemainderTest) | `test/contract/tier_sweep_debugger_remainder_test.exs:483` |
| 7 | 8.2 | 2.3% | test every INT and ADR citation in the real corpus exists and is canonical (Fablebook.Planning.IntentTest) | `test/planning/intent_test.exs:145` |
| 8 | 7.8 | 2.2% | test saved-settings receipt acceptance binds the live graph to current source and ownership (Fablebook.Contract.TierSweepSavedSettingsTest) | `test/contract/tier_sweep_saved_settings_test.exs:493` |
| 9 | 6.3 | 1.8% | test trace and breakpoint routes reconcile exact sources and current owner links (Fablebook.Contract.TierSweepDebuggerRemainderTest) | `test/contract/tier_sweep_debugger_remainder_test.exs:256` |
| 10 | 6.0 | 1.7% | test saved-settings ownership resolves selected and remainder identities from the live lane (Fablebook.Contract.TierSweepSavedSettingsTest) | `test/contract/tier_sweep_saved_settings_test.exs:374` |
| 11 | 5.8 | 1.6% | test one-row tracer preserves EX-010 identity and lane evidence (Fablebook.Contract.TierSweepExclusionsTest) | `test/contract/tier_sweep_exclusions_test.exs:80` |
| 12 | 5.7 | 1.6% | test remainder receipt acceptance binds the fresh graph to complete current dispositions (Fablebook.Contract.TierSweepAcceptanceTest) | `test/contract/tier_sweep_acceptance_test.exs:22` |
| 13 | 5.3 | 1.5% | test a warm assert_receipt! costs less than two cold verifications (Fablebook.ReceiptMemoTest) | `test/fablebook/receipt_memo_test.exs:44` |
| 14 | 5.0 | 1.4% | test CN-004 rejects omitted match, caller, source, mode, and carrier evidence (Fablebook.Contract.TierSweepExclusionsTest) | `test/contract/tier_sweep_exclusions_test.exs:4248` |
| 15 | 4.6 | 1.3% | test monitor and file-window source branches include exact defaults and routes (Fablebook.Contract.TierSweepDebuggerRemainderTest) | `test/contract/tier_sweep_debugger_remainder_test.exs:129` |

Floor, 10 slowest modules:

| # | seconds | share | module |
|---|---|---|---|
| 1 | 47.4 | 13.5% | `Fablebook.Contract.TierSweepDebuggerRemainderTest` |
| 2 | 41.1 | 11.7% | `Fablebook.Contract.TierSweepExclusionsTest` |
| 3 | 32.0 | 9.1% | `Fablebook.Contract.HexPublishTest` |
| 4 | 30.9 | 8.8% | `Fablebook.ReceiptMemoTest` |
| 5 | 24.8 | 7.1% | `Fablebook.Contract.TierSweepAcceptanceTest` |
| 6 | 17.3 | 4.9% | `Fablebook.Contract.TierSweepSavedSettingsTest` |
| 7 | 11.4 | 3.2% | `Fablebook.Planning.IntentTest` |
| 8 | 7.6 | 2.2% | `Mix.Tasks.Fablebook.BundleTest` |
| 9 | 6.3 | 1.8% | `Fablebook.Contract.BannedCallsTest` |
| 10 | 5.5 | 1.6% | `Fablebook.Bundle.BuilderTest` |

Hosted per-leg totals (job completedAt minus startedAt, queue excluded) for the five most recent successful `ci.yml` main push runs before this phase; core and floor run as four legs each and the critical path is the larger of the slowest core leg and the slowest floor leg:

| run | head | core legs | floor legs | core max | floor max | critical path |
|---|---|---|---|---|---|---|
| 47677453709 | `cf6dbccb` | 3:36 / 4:04 / 2:55 / 3:31 | 3:09 / 5:34 / 4:57 / 3:15 | 4:04 | 5:34 | 5:34 |
| 47615135975 | `abeb48c6` | 3:04 / 3:18 / 3:44 / 4:09 | 3:30 / 2:58 / 3:39 / 4:35 | 4:09 | 4:35 | 4:35 |
| 47614472395 | `c01ed163` | 4:11 / 4:03 / 3:07 / 3:25 | 2:53 / 6:11 / 3:50 / 4:20 | 4:11 | 6:11 | 6:11 |
| 47613938060 | `c50f8bfa` | 2:54 / 4:42 / 3:04 / 3:12 | 3:31 / 3:21 / 5:01 / 2:56 | 4:42 | 5:01 | 5:01 |
| 47611243910 | `731fa2db` | 3:24 / 3:08 / 3:08 / 5:12 | 3:27 / 3:40 / 4:59 / 3:44 | 5:12 | 4:59 | 5:12 |

The five-run median critical path is 5:12 against the v0.14 median of 4:33 (Phase 17 partition matrix below); the hosted figures are before this phase's change and do not include it. The hosted exact-head result for this phase is recorded in the Phase 20 PR together with this phase's delivery receipt, so no receipt-only commit follows this PR's CI start.

### Blind-spot review (`muex-blind-spots.tsv`, `muex-survivors.tsv`, `muex-test-files.tsv`)

Method: a local Muex run per lib module, one at a time, through the core lane (`MIX_ENV=test CI= bin/lane core mix muex --files lib/fablebook/bundle/<module>.ex --format json --output <scratch>`), each capped at 20 minutes; reports stayed in scratch (they hold absolute paths). Two flag differences from the weekly job, both forced: `builder.ex` needs `--mirror credo` because a test it runs resolves `credo/checks/banned_calls.ex` relative to its own directory, which the Muex sandbox does not copy (the first attempt stopped with a load error and scored nothing, exit 1); `json.ex` generated no mutations with the default file filter or with `--no-filter` (19 lines), so it is `not-run`, never `pass`.

| module | mutants | killed | survived | equivalent | invalid | timed out | score | mutant time | local wall |
|---|---|---|---|---|---|---|---|---|---|
| `fablebook/bundle/builder.ex` | 90 | 70 | 0 | 13 | 7 | 0 | 100.0% | 332.1 s | about 6 min |
| `fablebook/bundle/entities.ex` | 51 | 33 | 3 | 9 | 6 | 0 | 91.67% | 30.7 s | 31 s |
| `fablebook/bundle/markdown.ex` | 46 | 38 | 0 | 2 | 6 | 0 | 100.0% | 28.2 s | 29 s |
| `fablebook/bundle/contract.ex` | 24 | 12 | 7 | 4 | 1 | 0 | 63.16% | 17.9 s | 19 s |
| `fablebook/bundle/selector.ex` | 37 | 27 | 5 | 3 | 2 | 0 | 84.38% | 26.4 s | 27 s |
| `fablebook/bundle/bounded.ex` | 22 | 15 | 1 | 2 | 3 | 1 | 88.24% | 30.2 s | 31 s |
| `fablebook/bundle/json.ex` | not-run: no mutations generated, even with `--no-filter` | | | | | | | | 1 s |

Survivors by module: entities 3, contract 7, selector 5, bounded 1, builder 0, markdown 0. The most informative survivors, with their lines:

- `entities.ex`: line 130 (swapped arguments of a call), line 150 (`and` to `or`), line 188 (`<=` to `<`, a boundary no test pins).
- `contract.ex` (63.16 percent, the weakest): line 8 (`and` to `or` and the guard replaced by `true`), line 10 (`!=` to `==`), line 53 (a deleted statement); the contract module's own validation branches are under-tested.
- `selector.ex`: line 11 (swapped arguments, guard replaced by `true`), line 24 (guard replaced by `true`), line 65 (`and` to `or`).
- `bounded.ex`: line 7 (`and` to `or`); one mutant timed out.

Attribution caveat: Muex aborts a mutant's run at the first failing test, so `first_killer_of` in `muex-test-files.tsv` names only the first killer, never every test that would kill. The builder run executed the whole suite per mutant (70 mutants, every test file listed), so file presence in `test_files` is not evidence of coverage; a file with 0 first kills is `listed-not-killing` at most.

Classification of the slowest-40 test files (union of both lanes): `tier_sweep_debugger_remainder_test.exs`, `tier_sweep_acceptance_test.exs`, `tier_sweep_exclusions_test.exs`, `tier_sweep_saved_settings_test.exs`, `banned_calls_test.exs` and `receipt_memo_test.exs` are listed for 70 mutants each with 0 first kills and guard test-support or the installed OTP inventory, not `lib/`: `no-mutation-signal`. `intent_test.exs` (2 incidental first kills on builder mutants, scans `.planning/`) is `no-mutation-signal`. `bundle/task_test.exs`, `bundle/builder_test.exs` and `bundle/redact_test.exs` are listed with 0 first kills: `listed-not-killing` (redact_test guards Redact, whose floor is not-run locally). No slowest test file is classified `mutation-covered`; the files that Muex shows killing (`bounded_test`, `contract_test`, `entities_test`, `markdown_test`, `selector_test`) are fast and are not in the slowest 40. `hex_publish_test.exs` has no test in the slowest 40 but is the third-largest module (listed, 0 first kills, `no-mutation-signal`).

Weekly floors for Markup (100), Redact (100), Publish (82), Tokenizer (100), Cast (80) and URLState (80): not-run locally in this plan (the Cast run at planning time scored 83.61 percent, a planning-time observation at an earlier revision, not a Phase 19 receipt). The receipt is the hosted weekly Muex run. `gh run list --workflow ci.yml --event schedule` shows runs on 2026-12-04, 2026-12-05 and 2026-12-06 (ids 47259013747, 47472991676, 47603075243), all concluding success, but those are the daily schedule and the `Run the mutation floors` step was skipped in the one inspected (47603075243); the first weekly floors run (cron `23 5 * * 1`) is Monday 2026-12-07, so no weekly receipt exists yet.

### Candidate trims for Phase 20 (`candidate-trims.tsv`)

Nothing is trimmed, removed or edited in this phase. Each row cites the measured rank and seconds above and one mutation class; a file with `no-mutation-signal` is not a trim candidate on Muex evidence alone and needs property or other evidence in Phase 20.

| candidate | file | rank | seconds | lane share | mutation class | evidence |
|---|---|---|---|---|---|---|
| Tier-sweep debugger remainder module (largest single module) | test/contract/tier_sweep_debugger_remainder_test.exs | core 1; floor 1 | core 41.6; floor 47.4 | core 13.2%; floor 13.5% | no-mutation-signal | Module ms from slowest-core-after.tsv and slowest-floor-after.tsv; 8 of its tests are in the 40 slowest on each lane (core 40.9 s, floor 46.4 s); listed in every Muex mutant's test_files (builder run) with 0 first kills because it guards test-support and the installed OTP inventory, not lib/. Phase 20 needs non-Muex evidence (what each test uniquely rejects) before any trim. |
| Hex publish fixtures (independent mutation fixtures, bounded concurrency candidate) | test/contract/hex_publish_test.exs | core 2; floor 3 | core 34.1; floor 32.0 | core 10.8%; floor 9.1% | no-mutation-signal | Module ms from the after profiles; listed with 0 first kills in muex-test-files.tsv (guards the release workflow, not lib/). No single test reaches the 40 slowest, so the cost is many mid-size fixtures: Phase 20 candidate is running independent fixtures concurrently, not removing any, and needs a measured before and after. |
| Tier-sweep exclusions module (lane-dependent spread) | test/contract/tier_sweep_exclusions_test.exs | core 3; floor 2 | core 27.8; floor 41.1 | core 8.8%; floor 11.7% | no-mutation-signal | Module ms from the after profiles; 8 tests (core 15.0 s) and 9 tests (floor 25.8 s) in the 40 slowest; 0 first kills in muex-test-files.tsv (test-support guard). The 13.3 s lane difference is the evidence to explain before trimming: floor-only EX-010 witnesses. |
| Focused receipt memoization tests added in plan 02 (own cost) | test/fablebook/receipt_memo_test.exs | core 4; floor 4 | core 23.6; floor 30.9 | core 7.5%; floor 8.8% | no-mutation-signal | Module ms from the after profiles; 10 tests (core 22.5 s) and 8 tests (floor 27.9 s) in the 40 slowest; 0 first kills (guards test-support). Its seven altered-receipt tests each re-run the real verifier on purpose (each spends at least half the cold cost) and the one-time graph build is about 40 s standalone. This file consumes roughly what the memoization saved in the two receipt-calling tests, so Phase 20 should look for cheaper construction of the altered receipts, never fewer rejection kinds. |
| Residual ownership fingerprint: Memo.digest of the whole graph inside each warm assert_receipt! | test/support/debugger_settings.ex (assert_receipt!, via the two receipt-calling tests) | core 3 and 4 (installed-wide acceptance 10.0 s, saved-settings receipt acceptance 9.0 s); floor 2 and 8 (10.3 s and 7.8 s) | core 1.19 per warm call; floor 1.35 per warm call | core 0.4% per call | no-mutation-signal | Warm assert_receipt! after memoization is 1.07 to 1.30 s core and 1.16 to 1.54 s floor (receipt-cost.tsv); about 1.0 s of it is the graph digest (planning-time probe, 0.94 to 1.03 s), not re-measured here. The two tests call it once each, so the gain is bounded by about 1 s per test; low value, but it is the next named residual. |
| Planning corpus scan for INT and ADR citations | test/planning/intent_test.exs | core test 1, module 7; floor test 7, module 7 | core test 12.3, module 15.5; floor test 8.2, module 11.4 | core 3.9% test, 4.9% module; floor 2.3% test, 3.2% module | no-mutation-signal | Single slowest test on core after memoization (12.3 s); it scans .planning/, not lib/, so the 2 first kills attributed to it in muex-test-files.tsv are incidental to builder mutants and are not a mutation signal for this test. Phase 20 needs property or fixture evidence for any narrowing (for example, one corpus parse shared by the module's tests). |
| Bundle task property: secret in the environment never reaches either file | test/fablebook/bundle/task_test.exs | core module 8; floor module 8 | core 4.2; floor 7.6 | core 1.3%; floor 2.2% | listed-not-killing | Listed for 70 mutants in muex-test-files.tsv and first killer of 0 (the builder run aborts at the first failure, so other files kill first: this is attribution of the first killer only and does not show the file never kills). Guards Redact, whose Muex floor of 100 is not-run locally and belongs to the hosted weekly run. Keep until that receipt exists. |
| Builder SEC-04 end-to-end redaction property | test/fablebook/bundle/builder_test.exs | core 9; floor 10 | core 3.9; floor 5.5 | core 1.2%; floor 1.6% | listed-not-killing | Module ms from the after profiles; builder.ex scored 100.0% (70 killed, 0 survived of 90) locally, yet builder_test.exs is first killer of 0 because earlier-ordered files kill first (guard_aggregate_metadata_test 10, canary_toolchain_test 26, install_docs_test 13, sweep_evidence_lock_test 8). Muex cannot say which file uniquely kills; not a trim candidate on this evidence. |

### Not run

- Weekly Muex floors for Markup, Redact, Publish, Tokenizer, Cast and URLState: not-run locally; hosted weekly run is the receipt, first observation Monday 2026-12-07.
- `lib/fablebook/bundle/json.ex` Muex run: not-run, no mutations generated.
- Run-to-run spread of the suite wall time: not measured (one run per lane); the 3 to 4 percent figure is the earlier recorded spread.
- A recorded `Memo.digest` timing of the graph after memoization: not re-measured; the 1.0 s figure is the planning-time probe.
- Hosted exact-head CI for this phase: recorded in the Phase 20 PR with this phase's delivery receipt.

## Hosted v0.14 Phase 17 partition matrix — 2026-12-06

PR #142 (`.github/workflows/ci.yml`, ADR 0017, this file) squash-merged as `731fa2db11faeb8de693f03d3b11cf10fa6dc51a` on reviewed head `0dde05bd17c911f521dce3e45d8672b4d7103db7`. `core` and `floor` each run as four legs (`--partitions 4`, timeout 10); the host groups sit on core leg 3 (brand and operator) and core leg 2 (vanilla), floor leg 3 (operator). One run, three attempts of the same pull_request run on the same head, all eight legs and `ci-gate` green each time: [attempt 1](https://github.com/szTheory/fablebook/actions/runs/47607858919/attempts/1), [attempt 2](https://github.com/szTheory/fablebook/actions/runs/47607858919/attempts/2), [attempt 3](https://github.com/szTheory/fablebook/actions/runs/47607858919/attempts/3). Every attempt was checked: `headSha` `0dde05bd`, event `pull_request`, no attempt excluded. Per-leg rows are in `.planning/phases/17-partition-matrix-and-measured-result/evidence/after-legs.tsv`.

Durations are job `completedAt` minus `startedAt` (queue excluded, shown separately); critical path is the larger of the slowest core leg and the slowest floor leg; gate time is `ci-gate` completion minus run creation (job timestamps, so a few seconds off the whole-second figures first noted in the PR).

| Attempt | core 1 / 2 / 3 / 4 | floor 1 / 2 / 3 / 4 | core max | floor max | critical path | gate time | leg spread core / floor |
|---|---|---|---|---|---|---|---|
| 1 | 3:30 / 3:03 / 4:12 / 3:44 | 4:33 / 3:12 / 4:24 / 4:09 | 4:12 | 4:33 | 4:33 | 4:37 | 1:09 / 1:21 |
| 2 | 3:34 / 3:09 / 4:12 / 3:58 | 3:50 / 3:30 / 4:24 / 4:03 | 4:12 | 4:24 | 4:24 | 4:30 | 1:03 / 0:54 |
| 3 | 4:02 / 3:13 / 5:20 / 3:17 | 3:53 / 3:00 / 6:23 / 3:08 | 5:20 | 6:23 | 6:23 | 7:38 | 2:07 / 3:23 |

Median critical path 4:33, range 4:24 to 6:23. Median gate time 4:37, range 4:30 to 7:38. Attempt 3 is the slow sample: floor leg 3 started 71 s after creation (runner queue, excluded from its 6:23) and ran its host group in 1:29 against 0:59 to 1:02 and its test step in 3:50 against 2:33 to 2:38, so a slower host stretched it. It is kept in the range and the median is not moved by it.

Slowest-leg steps (3 s or more), floor leg 3, attempts 1 / 2 / 3: operator host check 59 / 62 / 89 s, `mix test` 153 / 158 / 230 s, the two compiles 14 to 20 s each, setup 10 to 12 s. Floor leg 1 (the heaviest module): `mix test` 224 / 182 / 182 s. Core leg 3: brand and operator host check 62 / 60 / 82 s, `mix ci --partitions 4` 170 / 167 / 216 s.

Comparison, in order:
- (a) CIPATH-01 baseline (n = 11, core median 10:52, floor median 11:21, so critical 11:21): after median critical 4:33, saving 6:48 (best 6:57, worst attempt 4:58). The Phase 16 gate times (11:36, 11:24) against the median gate 4:37 give a gate saving of 6:59 and 6:47.
- (b) Phase 16 unpartitioned heads, the like-for-like code state: runs 47604368745 (core 10:10, floor 11:26, gate 11:36) and 47605587707 (core 9:22, floor 11:17, gate 11:24). Critical 11:26 and 11:17 against 4:33: saving 6:53 and 6:44.
- (c) Phase 15 memoized sample 47577640215 (core 8:56, floor 8:54, gate 9:06): saving 4:23 on the critical path and 4:29 on the gate.
The baseline run-to-run spread is 2 to 3 minutes and this sample is three attempts of one head, so the saving is stated as about 6.5 to 7 minutes against the baseline medians and no finer precision is claimed. The saving is across attempts of one run, not across independent runs.

Result sums (attempt 1, read from the logs): core 29 properties and 1079 tests, floor 29 properties and 1089 tests with 0 failures, equal to the unpartitioned counts. Attempts 2 and 3: leg counts `not-run` (the 50 to 70 MB logs are slow to fetch; every leg passed and the sets are deterministic for one tree). Test tree unchanged since a3d063e.

Timeout headroom: the literal 10 minutes against the longest leg 6:23 is 1.57x, short of the plan's 2x target, though the worst leg is under the 7-minute re-plan limit, no leg timed out and the other 23 legs were at or under 5:20 (1.9x or better, and 2.2x or better outside attempt 3). The target is not met on the worst sample and the literal is left unchanged (a `.github` edit is out of scope here). The old 15-minute `floor` literal and the CIPATH-01 5-second-headroom verdict are moot after the matrix; the unpartitioned floor (562 to 694 s) exceeding the new literal is intended. ADR 0017's PR objectives (p50 at most 7, p95 at most 10 minutes) are met by these gate times as an observation only.

MODELLED against measured: research modelled N = 4 legs at core about 3:30 and floor about 4:30 for the slowest leg, a saving of about 6.5 to 7 minutes. Measured medians of the slowest legs are core 4:12 and floor 4:33 and the median saving is 6:48, so the model held for the floor and was about 40 s optimistic for the core.

The under-2-minute stop rule: the median saving versus the 11:21 baseline is 6:48, which is at least 2:00, so the under-2-minute stop rule did not trigger. Nothing was removed (no gate, lane, job, test or coverage), and nothing was retuned.

The next bottleneck is floor leg 3, the leg that carries the operator host check (about 1 minute of fixed cost) beside a full quarter of the suite, plus runner variance (a 67 to 71 s queue and a slower host in attempt 3). Judgment: further retuning has diminishing returns against the 2 to 3 minute noise; no retune. Recommendations only: a separate fast `lint` job for an early signal; memoize `verify_receipt_lines!`; deterministic proxies for the `RedactTest` and `CatalogPerformanceTest` wall-clock assertions (ADR 0015); trim low-value tests with mutation and property evidence. Unmeasured: the `nightly` workflow and the manual dispatch path are `not-run`; no post-merge `main` run is used as a sample.

Recompute with `gh run view <id> --attempt <n> --json event,conclusion,headSha,createdAt,jobs -q '. as $r | .jobs[] | select(.name | startswith("core") or startswith("floor") or . == "ci-gate") | [$r.event, ($r.headSha[0:8]), .name, .conclusion, .startedAt, .completedAt] | @tsv'`.

## Hosted v0.14 Phase 16 tier-sweep split — 2026-12-06

PR #140 (test-only: `test/support`, `test/contract/tier_sweep_*`, `ci_shape_test.exs`, planning) squash-merged as `a3d063e8cc460fe33bb1bcb634882ecd30513726` on reviewed head `11154e94d84d9d2d5590d401f82831e468ecf8aa`. Exact-head run [47604368745](https://github.com/szTheory/fablebook/actions/runs/47604368745), durations from `gh run view 47604368745 --json jobs` job start to completion, queue excluded: `core` 10:10 (03:39:31 to 03:49:41), `floor` 11:26 (03:39:30 to 03:50:56), security 0:28, dialyzer 0:33, `ci-gate` 0:05. All required checks passed.

Two earlier heads of the same PR taught the cost of the split:

| Head | Run | Result | Lesson |
|------|-----|--------|--------|
| `c9c9c008` | [47590277668](https://github.com/szTheory/fablebook/actions/runs/47590277668) | `core` success 12:26; `floor` cancelled at the 15-minute timeout (test step ran 773 s without finishing) | Each of the four new modules rebuilt the roughly 22 s tier-sweep graph, so the unpartitioned suite gained about 114 s locally. The floor, already at 14:55 in the Phase 15 baseline, no longer fits its timeout without the matrix. Fixed by sharing the graph across modules: `TierSweepSupport.setup_graph` now uses `Memo.fetch(:tier_sweep_graph, &build_graph/0)`; two modules together measured 127.6 s against 160.3 s run alone each. |
| `d7db21a6` | [47595422238](https://github.com/szTheory/fablebook/actions/runs/47595422238) | `floor` success 10:00; `core` failed in 2:15 on a Credo alias suggestion in this PR's own change | `mix credo --strict` was skipped before pushing. A light, skippable `bin/pre_push` hook (format, warnings-as-errors compile, credo, xref cycles, changed test files) now runs the cheap gates first. Fix in `11154e9`. |

Comparison with the Phase 15 after sample (core 8:56, floor 8:54 on a head with memoization and no split): the split without a matrix costs about +1:15 on `core` and +2:30 on `floor` until Phase 17 partitions the lanes. This is one sample against a 2 to 3 minute run-to-run spread, and no batching or saving is claimed. Local per-file core times, cold: acceptance 67.9 s, debugger remainder 90.3 s, exclusions 114.3 s, saved settings 92.4 s, `tier_sweep_test.exs` 13.0 s, sum 377.9 s against 264.3 s before the split.

Floor timeout headroom on this head: 11:26 against the 15-minute literal leaves 3:34. The literal is unchanged (a `.github` change owned by Phase 17); the matrix is the real fix. Local full `mix ci` and the local floor lane were `not-run` on purpose (owner direction INT-20261205-07: scoped local checks, the exact-head hosted run is the receipt). No post-merge `main` push run was used as a second sample.

## Hosted v0.14 Phase 15 baseline and tier-sweep memoization — 2026-12-05

Exact-head `core` and `floor` job durations (job start to completion, queue excluded) from existing hosted runs of #131, #133 to #137 and their `main` push runs. Both jobs concluded `success` in every row.

| Head | Source | Run | core | floor |
|------|--------|-----|------|-------|
| `6df2bbf9` (#131) | PR | [47538762020](https://github.com/szTheory/fablebook/actions/runs/47538762020) | 9:40 | 13:52 |
| `53f61854` (#133) | PR | [47557316300](https://github.com/szTheory/fablebook/actions/runs/47557316300) | 10:25 | 11:23 |
| `26b10e73` (#134) | PR | [47559711502](https://github.com/szTheory/fablebook/actions/runs/47559711502) | 10:19 | 12:57 |
| `63d85098` (#135) | PR | [47562589739](https://github.com/szTheory/fablebook/actions/runs/47562589739) | 11:31 | 10:58 |
| `0748c83b` (#136) | PR | [47566124897](https://github.com/szTheory/fablebook/actions/runs/47566124897) | 11:00 | 14:55 |
| `26e8ae5b` (#137) | PR | [47568871792](https://github.com/szTheory/fablebook/actions/runs/47568871792) | 13:28 | 11:21 |
| `0a40930e` (#131 merge) | main push | [47540157731](https://github.com/szTheory/fablebook/actions/runs/47540157731) | 13:34 | 11:01 |
| `7549ae9b` (#133 merge) | main push | [47559457952](https://github.com/szTheory/fablebook/actions/runs/47559457952) | 12:30 | 11:04 |
| `bd5c577c` (#134 merge) | main push | [47561062261](https://github.com/szTheory/fablebook/actions/runs/47561062261) | 10:30 | 14:05 |
| `c88d2b01` (#135 merge) | main push | [47564600340](https://github.com/szTheory/fablebook/actions/runs/47564600340) | 10:28 | 11:21 |
| `18ed5d86` (#137 merge) | main push | [47570229488](https://github.com/szTheory/fablebook/actions/runs/47570229488) | 10:52 | 10:57 |

| Job | n | min | median | max | mean | `timeout-minutes` | headroom at max | headroom at median |
|-----|---|-----|--------|-----|------|-------------------|-----------------|--------------------|
| core | 11 | 9:40 | 10:52 | 13:34 | 11:18 | 20 | 6:26 | 9:08 |
| floor | 11 | 10:57 | 11:21 | 14:55 | 12:10 | 15 | 0:05 | 3:39 |

Verdict: the 15-minute `floor` timeout (`.github/workflows/ci.yml`, `floor` job) does not have enough headroom. The maximum, PR #136 at 14:55, left 5 seconds (15:00 minus 14:55); two further runs exceeded 13:50 (13:52 and 14:05); the run-to-run spread is 3:58 (14:55 minus 10:57) against 3:39 of median headroom. One slower runner would cancel a green job. The `core` literal of 20 minutes leaves 6:26 at its 13:34 maximum, which is sufficient. The #136 change was docs-only, so the spread is runner variance, not content. This phase changes no `.github/**` literal; Phase 17 sets the timeout from these samples and the post-memoization measurement.

Excluded or extra, not in the statistics: same-head dispatch runs [47557318178](https://github.com/szTheory/fablebook/actions/runs/47557318178) (`53f61854`, core 13:10, floor 10:51) and [47562588960](https://github.com/szTheory/fablebook/actions/runs/47562588960) (`63d85098`, core 10:35, floor 11:06), which repeat a head already sampled; the failed `6df2bbf9` re-run [47550116157](https://github.com/szTheory/fablebook/actions/runs/47550116157); and the `12f60957` main push run [47567626195](https://github.com/szTheory/fablebook/actions/runs/47567626195), whose `core` failed (floor passed in 13:45).

Recompute with `gh run view <id> --json event,conclusion,headSha,jobs -q '. as $r | .jobs[] | select(.name | startswith("core") or startswith("floor")) | [$r.event, ($r.headSha[0:8]), .name, .conclusion, .startedAt, .completedAt] | @tsv'` for each run id above; durations are `completedAt` minus `startedAt`. The statistics were recomputed from those timestamps for this entry; the ten-run values from the research pass matched except that the eleventh row (`18ed5d86`, completed after the research pass) moved the core median from 10:45 to 10:52, the core mean from 11:20 to 11:18, the floor minimum from 10:58 to 10:57, the floor median from 11:22 to 11:21 and the floor mean from 12:17 to 12:10. From the matrix onward a lane's duration is the maximum over its legs, the critical path is the larger of the two lane maxima, and the gate time is `ci-gate` completion minus run creation.

Flake observation (recorded, not acted on): the `core` job of the `main` run 47567626195 failed `Fablebook.Bundle.RedactTest` ("128 KB ... finishes in bounded time", `test/fablebook/bundle/redact_test.exs`) on `assert micros < 3_000_000` at 3_090_429. A wall-clock bound is not a deterministic proxy: ADR 0015 gates on deterministic proxies and tracks tail latency in `bench/` only. Recommendation for a later owner-approved change: replace it with a deterministic proxy such as a scaling ratio between two input sizes. This phase edits no test and does not weaken the bound.

Local memoization profile (`test/contract/tier_sweep_test.exs --trace --slowest 30`, ratios only, one before and one after on a loaded machine, so these are not hosted figures): core whole-file wall time after over before 242.9 s over 313.3 s = 0.775; top-30 sum 133.6 s over 196.8 s = 0.679; inventory computations on real inputs 14 to 1. Floor: no before profile was taken, ratio `not-run`; a single after run took 294.0 s.

Hosted after sample (PR #138, one sample against a 2 to 3 minute run-to-run spread): exact-head run [47577640215](https://github.com/szTheory/fablebook/actions/runs/47577640215) on reviewed head `ac0c2366` took `core` 8:56 and `floor` 8:54, against baseline medians of 10:52 and 11:21 (about 0.82 and 0.78); security 0:34, dialyzer 0:32, ci-gate 0:04. Hosted floor passing the full suite is the receipt for the floor lane, which has no local before profile. The earlier head `265a90b` run [47576004588](https://github.com/szTheory/fablebook/actions/runs/47576004588), attempt 1, failed `core` on `Fablebook.CatalogPerformanceTest` ("500 and 5,000 compiled Scenarios meet the build and Code-call gates", a timing ratio, left 16.09); a new head followed and no rerun was made, so this is a second wall-clock flake on hosted runners besides `Fablebook.Bundle.RedactTest` (run 47567626195). Both belong under ADR 0015's rule that gates use deterministic proxies; they are recorded here as an observation and a recommendation for the Owner, not changed in this phase. Post-merge `main` run [47578523012](https://github.com/szTheory/fablebook/actions/runs/47578523012) is recorded in the Phase 17 comparison. The measured critical-path comparison is Phase 17; no further hosted figure is estimated.

## Hosted Phase 12 dependency-boundary fast-fail — 2026-12-05

PR #120 runs [47454465521](https://github.com/szTheory/fablebook/actions/runs/47454465521) and [47454876761](https://github.com/szTheory/fablebook/actions/runs/47454876761) both stopped in core and floor at the operator-host production-boundary check, before the full suites. The check used to reject every root dependency or lock-file difference from `origin/main`, including the exact test-only StreamData 1.4.0 and Muex 0.13.1 additions approved by Phase 12. Security passed in both attempts; Dialyzer was canceled after the failures were confirmed and before finishing PLT setup.

The boundary now allows only the two exact test-only declarations and their complete pinned lock lines; it still rejects any other root dependency change. A git-only policy check and its policy self-test run immediately after checkout in core and floor, before toolchain setup. The full operator-host production-boundary check remains later in both jobs, so this is an early duplicate guard rather than removed coverage. The failed runs reached the old late boundary check about 85–102 seconds after job start; this establishes the potential avoidable setup and focused-check time for this failure class, not a measured speedup on a passing run. Measure the next exact-head run before claiming recurring savings. All required lanes and security gates remain intact; the local `act` no-retry stop is unchanged.

Exact-head run [47457873300](https://github.com/szTheory/fablebook/actions/runs/47457873300) showed the fast guard passes in 1 second in core and 2 seconds in floor. Security took 1m05s, Dialyzer 2m40s, core took 10m47s, and floor took 11m30s; core and floor started together, with full suites setting the critical path. Floor passed. Core's `mix ci` completed 577 tests (575 tests plus 2 properties) but failed afterward because the separately invoked script `test/mutation_floor.exs` was not in `test_ignore_filters`, producing a warning under `--warnings-as-errors`; the CI gate therefore failed. The correction adds one exact test-only ignore rule and a regression test, without excluding any test suite. This run confirms the early guard is cheap and precedes setup; it does not measure a passing-run speedup. Keep both lanes and all checks, then reassess on the next exact-head result.

The corrected exact-head run [47460596093](https://github.com/szTheory/fablebook/actions/runs/47460596093) passed on reviewed head `695f738fe716ec09c8a73f23b7484f5aa6abb8d1`; all required jobs and `ci-gate` were green. The fast guard took 1 second in both core and floor. Core took 10m25s, floor 11m30s, Dialyzer 2m49s, security 1m04s, and the gate 4s; the jobs ran concurrently and the full floor suite remained the critical path. The complete workflow took 11m39s. The squash-merged tree hash matches the reviewed head exactly. GitHub did not start a separate push run for the squash commit, and a manual dispatch would repeat the core/floor suites while also enabling scheduled-only jobs; no additional run was started. The measurements confirm a cheap early failure path, not a passing-run speedup. Both full lanes, security checks, and all gates remain necessary; no coverage-preserving reduction is justified from this sample.

## Local prerequisite-fix lanes — 2026-12-03

The focused planning suite passed 55 tests. A full core `mix ci` run completed its ExUnit step in 453.1s with 506/508 tests passing and 10 excluded. One Hex publish mutation failed while core and floor shared the same checkout's test temporary paths; its isolated serial rerun passed. The package test also fails locally because ignored `lib/.DS_Store` is present in this macOS checkout and is excluded from the built package. The full floor prod_guard-inclusive suite passed 518 tests with 7 excluded in 442.8s. Running both lanes concurrently in one checkout is unsafe because they share mutation-fixture paths; hosted jobs use separate workspaces. Keep the hosted receipt as the clean-tree gate. No coverage-preserving CI optimization is justified by these measurements.

## Local Phase 12 Plan 12-04 lanes — 2026-12-04

The core `mix ci` command completed its ExUnit step in 393.7s: 576/577 tests passed, with 10 excluded. Its only failure was the known macOS packaging mismatch: ignored `lib/.DS_Store` exists in the checkout and is included by the source allowlist, while Hex excludes it from the built package. The strict Credo, compile, dependency, xref and documentation steps passed. The pinned floor compile checks passed; its prod-guard-inclusive suite passed 585 tests with 7 excluded in 499.5s. The new host security selector had already passed 38 tests on each lane. Cast and URLState mutation floors passed at 83.61% and 82.54%, above their independent 80% minimums.

For comparable hosted timing, the latest completed main run [#423](https://github.com/szTheory/fablebook/actions/runs/47266245673) took 10m42s overall; core took 10m00s, floor 10m34s, Dialyzer 26s and security 39s. The latest full scheduled run [#419](https://github.com/szTheory/fablebook/actions/runs/47259013747) took 11m38s; core took 11m30s and floor 9m36s. The core and floor jobs already overlap, and their test steps remain the critical path. The new mutation job is limited to the weekly schedule, manual dispatch and release-please path, with a 30-minute job budget; it does not add work to ordinary pull requests. These measurements do not support a safe coverage-preserving reduction or cache/concurrency change.

## Hosted Phase 10 initial PR and canary runs — 2026-12-02

PR #114's first pre-fix run [46888048674](https://github.com/szTheory/fablebook/actions/runs/46888048674) passed in 13m16s. Core took 11m46s, with `mix ci` at 10m23s; floor took 13m05s, with its full test step at 11m17s. Jobs started about 2 seconds after creation and ran concurrently. The workflow-dispatch run [46890742493](https://github.com/szTheory/fablebook/actions/runs/46890742493) completed in 14m07s: core took 11m13s, floor 13m57s, and the upstream canary took 1m59s; the canary passed, while core/floor later failed the same contract-separation test. The intervening PR run [46890656800](https://github.com/szTheory/fablebook/actions/runs/46890656800) completed in 10m57s, with core at 10m06s and floor at 10m48s. The failure was caused by changing `test/contract/ci_shape_test.exs` in a PR that also changed `.github` workflow files; the test has since been relocated and the final diff no longer changes that guarded path.

The corrected local full core CI took 8m42s (ExUnit 497.2s; 506 passed, 10 excluded), and the pinned floor suite took 8m34s (ExUnit 513.2s; 516 tests, no failures, 7 excluded). Test execution remains the critical path. These candidate runs vary substantially and the failed runs do not establish a pipeline regression. The existing core/floor jobs are already parallel; no safe coverage-preserving optimization is justified by this sample. Keep both lanes and review the next exact-head passing run before making any timing change.

## Assessment: phase 01.1.1.3.1.1

The exact PR head `1180b4da6f7761c77b72439b65f438240a5baba5` passed [CI run 41249965688](https://github.com/szTheory/fablebook/actions/runs/41249965688). The required jobs ran concurrently. Core took 7m53s, floor took 10m16s, and the run reached its gate in 10m23s. Setup was about 9–12 seconds per job; the floor test command itself took 9m56s. Security, Dialyzer, and gate jobs took about 24s, 26s, and 2s respectively.

The run emitted a 63.4 MB floor job log. Its installed-runtime receipt reported `graph_ms=370589` (about 6m11s), versus `xref_ms=7946`, `inspection_ms=6990`, `discovery_ms=113`, and `source_scan_ms=79`. The core and floor suites each build their exact-lane graph. Six recent CI runs on 2026-10-31 (five PR runs and one post-merge push) reached `ci-gate` in 488–623 seconds, so the longer duration recurred across this phase's changes. These measurements show where to investigate; they do not by themselves prove which graph operation dominates or justify skipping either lane.

**Follow-up:** profile the graph traversal and projection work in `test/contract/tier_sweep_test.exs`, and assess whether full inventory evidence can be stored without streaming every row into normal CI logs. Keep the exact core/floor inventories, failure controls, and verdicts. Compare the same outputs and critical-path timings on both lanes before retaining an optimization. No speedup or coverage reduction is claimed yet.

**Workflow review:** CI's required jobs already run concurrently; setup is not the material cost in this run. The release path's build → publish → smoke → finalize ordering carries the tested artifact and checksum into publication, verifies the published package in both lanes, and only then makes the release public. No safe release/CD serialization reduction was evident from the workflow inspection; record timings after the next relevant release run.

## Existing measured opportunities

- **Batch pushes and receipts.** Avoid a second CI run just to commit the first run's URL. Preserve required checks on each PR and link final evidence in the PR.
- **Release mutation fixtures.** Earlier local profiling found independent mutations in `test/contract/hex_publish_test.exs` among the slowest tests. Bounded concurrency is still only a candidate; measure both lanes and preserve every mutation and exactly-one-rule assertion before changing it.
- **Tier-sweep derived data.** Reuse equivalent setup-derived values where profiling shows material repeated work, while still constructing fresh graphs for each runtime and dependency set.

## Historical baseline

PR head `c314d7308a80f68a28bba5661224740ad5ea4dbe`, [run 40991600394](https://github.com/szTheory/fablebook/actions/runs/40991600394), recorded floor at 68s and core at 46s. The then-current seven-day receipt was n=41, p50=63s, p95=122s. That run predates the full installed-runtime graph work measured above, so it is a historical comparison rather than a controlled same-code benchmark. The timing budget remains p50 ≤420s and p95 ≤600s over at least 10 eligible runs, as enforced by `bin/ci_health`.

## Local exact-lane assessment: phase 01.1.1.3.1.2

The required local core `mix ci` run in `MIX_ENV=test` completed with 318 passing tests; ExUnit took 520.2s and the captured full log was 60,436,908 bytes. Its installed-runtime metrics reported `graph_ms=158290`, `xref_ms=18095`, `inspection_ms=3051`, and `source_scan_ms=395`. The required floor prod_guard-inclusive run completed with 318 tests, 0 failures and 4 excluded; ExUnit took 549.9s and the captured log was 54,876,794 bytes. Its metrics reported `graph_ms=148566`, `xref_ms=5323`, `inspection_ms=3067`, and `source_scan_ms=420`.

Focused core receipt and ownership selectors took 269.8s (1 pass) and 399.4s (11 passes), respectively; both include exact graph setup, so these totals should not be added to the full CI runs as recurring job time. The local results confirm that graph construction and large inventory output are material costs. No graph or log optimization was made in this phase; the standing follow-up to profile the graph and assess contained inventory output remains open. These local measurements do not update the remote seven-day timing budget or establish a trend.

## Remote exact-head timing: Plan 01.1.1.3.1.2-05

PR #32 head `845de26003bbaeb8a4ca60ef88c693e819679dea` passed [run 41355007460](https://github.com/szTheory/fablebook/actions/runs/41355007460), and the same run was independently bound to merge `5e89d970d763ec4ac05acf037d39c58575347b68`. The core `mix ci` step took 730 s (748 s total job); the floor prod_guard test took 689 s (715 s total job). Dialyzer and security took 25 s and 35 s; `ci-gate` took 2 s. Core and floor passed, as did dialyzer, security, and ci-gate; ci-health and nightly were skipped. The test steps exceeded the existing 420/600 s target window. The new focused receipt selectors add 8.3–8.4 s, within the 30 s increment policy. Local full-run times were 520 s core and 550 s floor; recent CI totals ranged 528–623 s. The generated receipts contain 318,402 core inventory bytes, 292,683 floor inventory bytes, and 2,011 observed assignments; captured local full logs were 60,436,908 and 54,876,794 bytes. The measured evidence points to the established inventory graph and runner variance, so this phase made no timing-driven code change. Follow up by profiling graph construction and reducing contained inventory-log volume without weakening receipts.

## Local rolling CI-health check — 2026-11-01

Ran the actual `bin/ci_health` calculation against GitHub's read APIs with a temporary `gh` wrapper that allowed the required GETs and issue lookup but blocked issue comments/creation. The current seven-day PR sample is **n=72, p50=76 s, p95=564 s**, within the 420 s / 600 s budgets; the main-branch required-check ruleset check also passed. The script attempted its normal timing comment, which the wrapper suppressed; no GitHub issue was changed.

This confirms that the rolling timing calculation can be checked locally without waiting for Monday. It does not satisfy Phase 01 UAT test 13, which specifically requires the scheduled workflow run and its published issue comment. That publication gate does not block independently owned planning or implementation work.

**Local command follow-up:** `bin/ci_health --dry-run` now performs the same Actions and ruleset reads while printing any issue publication it would make instead of looking up, creating, or commenting on issues. The documented command was run live under macOS Bash 3.2 and returned the same n=72, p50=76s, p95=564s sample without issue writes. Its focused contract tests passed on Elixir 1.20.4 / OTP 29.1.1; the repository's exact OTP 29.1.2 install remains incomplete on this workstation. The command and tests are merged in [PR #34](https://github.com/szTheory/fablebook/pull/34).


## Local profile: pending caller-chain inventory

### Exact-head current-main baseline

Before the indexed change, PR #35 head `76d1a450c41dab8c5a84fcc39e15f7c982b237cc` passed [CI run 41376744055](https://github.com/szTheory/fablebook/actions/runs/41376744055) and was merged as `1d971c9663f3eb376daa69ab5ebd689d190e4ce0`. The core `mix ci` step took 744 s (765 s total job); the floor prod_guard test step took 577 s (597 s total job). The required security, Dialyzer, and gate checks passed in 31 s, 24 s, and 4 s. Compare the optimized PR's exact-head core and floor step times against these as one baseline sample; runner variance means this is directional evidence, not a stable speedup estimate.

A focused core profile confirmed the expensive part of the installed-OTP graph. With 236,176 call edges and 1,078 pending MFAs, the old `pending_inventory_records/…` path repeatedly scanned the full edge list for each caller hop. One instrumented run attributed 136.7 seconds of a 157.2-second graph build to this step; a repeat attributed 166.0 seconds of a 189.8-second graph build.

A scoped test-only change builds a map from caller/callee function pairs to the lowest caller MFA once, preserving the existing module/function/arity sort rule and missing-edge failure. Across two same-command local core profile pairs, graph time changed from 151.014 s to 19.455 s and from 189.763 s to 25.130 s, roughly 87% less graph time. The indexed full `tier_sweep_test.exs` profile also measured 27.680 s for graph construction. These are local graph-phase timings; they do not establish the end-to-end CI speedup. The isolated change keeps both runtime lanes, receipt checks, and all current CI jobs.

The pending-MFA identities and all non-path inventory rows matched across baseline and indexed runs. Caller-chain paths differed between independent runs with both the old and new implementation (70 pending rows in the old pair; 31 in the indexed pair). That observed variation means a receipt hash is not a byte-for-byte cross-run equivalence check for caller paths. The untagged core tier-sweep module passed 53 tests, and the focused index fixture passed on both core and floor (one selected, 52 excluded in each lane; graph setup measured 20.932 s and 20.032 s). It pins duplicate handling, lowest-arity tie-breaking against the previous scan semantics, start-arity preservation, single-node fallback, and missing-edge failure. PR CI must still pass on both exact lanes before retaining the change; compare its core/floor job durations with the current-main baseline then.

No dependency, cache, workflow, runtime lane, security check, or test exclusion changed. The optimization is in an isolated branch pending its exact-head CI run.

## Phase 2 delivery timing review — 2026-11-13

The prerequisite PR #87's post-merge main run [43445896621](https://github.com/szTheory/fablebook/actions/runs/43445896621) completed with core in 10m27s and floor in 10m14s; both required lanes overlapped. PR #88's final-head run [43449606316](https://github.com/szTheory/fablebook/actions/runs/43449606316) completed with core in 7m54s and floor in 12m12s, also in parallel.

After PR #88 merged, main run [43451903473](https://github.com/szTheory/fablebook/actions/runs/43451903473) completed in about 11m36s. Core ran for 10m10s (the mix ci step took 9m49s); floor ran for 11m28s (the prod_guard test step took 11m06s). They overlapped from 15:22:08Z; floor was the critical path, with ci-gate finishing five seconds later. Dialyzer took 19s, security 29s, and the gate 3s. ci-health and nightly were skipped. The paired release-please workflow completed successfully; no package publish or deployment was part of this run.

Core and floor already run concurrently, setup was brief, and these few samples do not establish a repeatable trend that justifies removing work or changing coverage. The latest floor test exceeded the 600s timing objective, but timing-only overages remain non-blocking under the existing policy. No safe low-risk CI change is justified by these measurements; keep both lanes and their current gates.

## Local act preflight — 2026-11-18

The PR job subset was attempted with `act` 0.2.87. The installed version could not parse the unrelated scheduled/manual `ci-health` job's `concurrency.queue` field, so a temporary copy excluded only that job. The first run was blocked by the sandbox rejecting writes to the default `~/.cache/act`; a retry used a scoped cache under `/private/tmp` and reused the existing runner image. Jobs then failed during `setup-beam`: `act` reported ARM64 OTP builds inside the requested amd64 runner container (`erlexec` was not found). The test, Dialyzer and security steps did not run, so this is an `act` environment limitation, not a candidate result. No project workflow was changed. Do not spend another cycle coercing this local runner; the existing focused/core/floor receipts cover the phase code, and hosted PR CI remains the required Linux runner evidence.

## Phase 3 recovery iteration review — 2026-11-19

The local verification order now has a concrete fast-feedback lesson. Run the Phase 3/4 validator self-tests and cross-artifact checks first, then formatting/Credo and the focused planning-intent corpus check, then the focused core/floor selections, and only then the full core and floor lanes. The focused intent check took 14.6s for 22 passing checks; the core CI run took 413s total, and a prior failed core run spent about 419s before finding malformed intent frontmatter. Running the intent check first could have caught that failure roughly 404s earlier; this is an estimate from those two recorded durations, not a repeat benchmark. The earlier Credo failure was a formatting-only issue and likewise belongs before long test stages.

Current local measurements: the core focused selection took 60s, floor focused took 53.6s, core CI took 413s total (403.5s test stage), and the full floor suite took 403.2s. The exact-head hosted run is recorded below. The `act` setup failure above is a runner/toolchain mismatch; hosted Actions is the useful evidence, so no further local `act` attempt is planned.

## Hosted PR #90 final-head CI — 2026-11-19

Candidate `def07c39af01f95952070ed5156f0d605c399a7a` passed [CI run 44438380336](https://github.com/szTheory/fablebook/actions/runs/44438380336). Core ran for 12m47s (the `mix ci` step took 11m45s); floor ran concurrently for 9m42s (the prod_guard test step took 8m59s). Core was the critical path. Dialyzer took 2m29s, security 59s, and `ci-gate` 5s; `ci-health` and `nightly` were skipped. The jobs started promptly, so queueing was not the delay.

This core job is slower than the previous 10m10s hosted core sample and the 413s local run, while floor is faster than the previous 11m28s hosted floor sample. It is one run with runner variance, not evidence of a recurring regression. Core and floor already overlap, setup is small next to the test steps, and every required lane passed. No safe cache, concurrency, dependency, or coverage change is justified; preserve the current checks and compare future exact-head runs before acting on the timing difference.

## Hosted PR #91 final-head CI — 2026-11-19

Exact PR head `3d72641d978c5a0cbce62219590227a7d0efbea7` passed [CI run 44451045250](https://github.com/szTheory/fablebook/actions/runs/44451045250), then squash-merged as `b1cd9b410b556608c87047bd871fa38bf954e32e`. Core took 10m06s and floor 11m28s while running concurrently; floor was the critical path. Dialyzer took 24s, security 1m11s, and `ci-gate` 2s. `ci-health` and `nightly` were skipped. Jobs started promptly, so queueing was not the delay.

Compared with PR #90, core was faster and floor was slower; these two samples do not show a repeatable regression. The lanes still overlap and all required checks passed, so no safe cache, concurrency, dependency, or coverage change is justified. The ship-note commit's `[ci skip]` initially left the new PR head with zero checks, requiring the documented recovery commit to trigger CI. The squash commit inherited that skip token, so no separate main push run was created. The final PR-head CI covered the exact same tree as the squash merge; no additional main rerun was needed.

## Hosted PR #92 final-head CI — 2026-11-19

Exact PR head `fef3fda20633fb66bd2e968870146d54bd7b2cbd` passed [run 44475714163](https://github.com/szTheory/fablebook/actions/runs/44475714163), then squash-merged as `df9bba9fbf5fa6efd665e7d5bfea7e827d3035c0`. The run reached its final gate in about 9m32s. Core took 9m25s (`mix ci` 9m05s); floor took 9m17s (floor test step 8m53s). They overlapped and core was the critical path. Dialyzer took 22s, security 36s, and `ci-gate` 3s; `ci-health` and `nightly` were skipped. Jobs started promptly, with little queue or setup time.

Against PR #91, core improved from 10m06s and floor from 11m28s, but one run per change is not enough to infer a trend. Both lanes already overlap, and the test steps dominate. All required checks passed; no safe CI change is justified by this sample. Keep the checks and compare future runs before acting on timing.

## Hosted PR #93 initial exact-head CI — 2026-11-19

Head `faf84e257292ae34f4d1ca77ac8fad5eb18d39f5` failed [run 44562711455](https://github.com/szTheory/fablebook/actions/runs/44562711455) in 12m50s, including about 24s of queue time. Core ran 8m52s and floor 12m21s in parallel; floor was the critical path. Security took 33s and Dialyzer 25s. Core and floor failed because guard tests still read Phase 3 evidence from the former active-phase path after the v0.4 closeout moved it to the milestone archive. Core also found missing metadata on two new intent records; after adding the required frontmatter locally, the focused intent suite passed 22/22 in 18.1s.

This run is slower than the latest successful main runs (8m44s, 10m51s and 10m56s) and PR #92 (9m32s), but it is one sample and the long-running core/floor checks already overlap. The failure is a path compatibility issue, not a safe basis for dropping or reducing coverage. No pipeline change is justified; batch the next full run with any separately authorized compatibility fix.

## Hosted PR #94 final-head CI — 2026-11-19

Exact compatibility PR head `2165c89843837705670a5b54756705ab3eee4e0a` passed [CI run 44582183055](https://github.com/szTheory/fablebook/actions/runs/44582183055). The run reached `ci-gate` in 9m20s with negligible queue time. Core took 8m50s and floor 9m12s while running concurrently; floor was the critical path. Security took 36s, Dialyzer 21s, and `ci-gate` 3s. `nightly` and `ci-health` were skipped as configured.

Compared with PR #92, core improved by 35s and floor by 5s; one run is not enough to infer a recurring improvement. Core and floor already overlap, and their test steps dominate setup. All required checks passed with full coverage, so no safe workflow change is indicated. The two earlier PR #94 attempts found a provenance-helper identity change and an unsupported ExUnit cleanup macro; the final candidate preserves the historical helper bytes and uses `on_exit` cleanup.

PR #94 was squash-merged as `6ca51ac` after the exact-head checks passed. No additional main run was needed because the required PR checks covered the merged tree.

## Hosted PR #93 final-head CI — 2026-11-19

The first reconciled Phase 6 head `31cd185` failed [run 44586751740](https://github.com/szTheory/fablebook/actions/runs/44586751740) in about 9m58s. Core took 8m33s and floor 9m52s concurrently; both failed the same historical trace-path assertion. Security and Dialyzer passed. The failure was caused by a test using the Phase 4 archive's storage path as a saved provenance value; the historical helper correctly expects the pre-archive path. A focused local regression selection passed after the test separated those values.

Corrected PR #93 head `3970a381945cfcf63eb69c456a5b2a7465d8352d` passed [run 44589600030](https://github.com/szTheory/fablebook/actions/runs/44589600030) in 11m33s. Core took 8m46s and floor 11m25s while running concurrently; floor was the critical path. Security and Dialyzer took 35s each, and `ci-gate` took 3s. `ci-health` and `nightly` were skipped as configured. The run started promptly. PR #93 was squash-merged as `b8852ac22aac1cb2b8151d85b189889ca0774aa8`; the reviewed head and merged tree are identical.

Compared with PR #94, the corrected PR #93 run was slower, while the initial run failed before completion. The two full-lane samples do not establish a recurring regression. Core and floor already overlap, the test steps dominate, and all required checks passed on the final head. No safe cache, concurrency, dependency, trigger, or coverage change is justified.

## Local v0.6 Phase 7 final core CI — 2026-11-20

The final `HEX_HOME="$PWD/_build/hex-home" MIX_ENV=test bin/lane core mix ci` run passed 461 tests with 10 excluded by the core lane configuration. ExUnit reported 440.3s; the full command also ran Credo, cycle checks, doc generation, and the guard acceptance tests. The earlier 413s local sample is recorded as total command time, so these values are not directly comparable. This is one final sample, not evidence of a timing trend. No workflow change is justified; the exact evidence and complete lane checks remain in place.


## Hosted Phase 7 delivery and post-merge CI — 2026-11-20

The reviewed PR #96 head `d74b21a07a67d4b526576fc09833ffafe99cded1` passed [hosted run 44827619883](https://github.com/szTheory/fablebook/actions/runs/44827619883) in 9m06s. Required jobs ran concurrently: core 8m58s, floor 8m43s, Dialyzer 2m41s, security 55s, and `ci-gate` 3s. PR #96 merged as `0ea95d4c8cdf6ce9a1af363c7ea0033d632b0e6d`.

Post-merge main CI [run 44828949627](https://github.com/szTheory/fablebook/actions/runs/44828949627) passed in 10m52s: core 10m44s, floor 9m01s, Dialyzer 3m31s, security 51s, and `ci-gate` 3s. Both runs started promptly; core or floor test work dominated, with no recurring queue or serialization delay. This candidate/main pair is too small to justify a CI change, and no quality or coverage reduction is indicated.

## Hosted PR #98 initial planning-head CI — 2026-11-21

Planning-only head `27262d8018baffc0893790270d675490d40f223a` failed [run 44870620607](https://github.com/szTheory/fablebook/actions/runs/44870620607) in about 9m18s. Core and floor ran concurrently: core took 8m43s total (`mix ci` 8m25s), and floor took 9m11s total (floor test step 8m44s). Dialyzer took 27s, security 36s, and the gate 5s; the jobs started together without a material queue. Both test lanes completed their full suites and exposed the same project-citation failure: a shorthand intent range and a plan reference to a not-yet-created ADR. The floor lane found both citation issues. This is a planning-document defect, not a product or runtime failure; the focused intent contract passes after correcting those references. The existing core and floor suites dominate elapsed time and already overlap. One failed run gives no measured basis for a safe CI change, so retain the full checks and record no optimization.

## Hosted PR #98 successful planning delivery and main CI — 2026-11-21

Corrected planning head `9511cf6738c0bbccd3b080641b5a5d305a50d892` passed [exact-head CI run 44872457695](https://github.com/szTheory/fablebook/actions/runs/44872457695) in 10m56s. The jobs started about 2 seconds after the run: core took 10m48s (`mix ci` 10m30s), floor took 9m24s (prod-guard test 8m59s), Dialyzer 29s, security 35s, and `ci-gate` 3s. Core was the critical path; core and floor overlapped.

After PR #98 merged as `a0db257f90f293dfd97a7a2653d1bda7ec00de95`, [main CI run 44873452900](https://github.com/szTheory/fablebook/actions/runs/44873452900) passed in 11m44s. The jobs started about 2 seconds after creation: floor took 11m36s (test step 11m11s), core 11m15s (`mix ci` 10m52s), Dialyzer 28s, security 34s, and `ci-gate` 4s. Floor was the critical path. The separate release-please workflow completed in 37s with publication skipped; no release or deploy occurred.

These planning-only runs expose test execution as the dominant time. The required lanes already overlap, setup stayed at 9–13 seconds, and queue time was negligible. This pair does not justify changing caching, workflow structure, or coverage.

## Hosted PR #99 router implementation and merge — 2026-11-21

Router-only PR #99 head `1c786ffdb7b10c681390e9fe4238c2d7d2184019` passed [required CI run 44874757036](https://github.com/szTheory/fablebook/actions/runs/44874757036) and was squash-merged as `a60d21b8cf513f400fee3363c3f6b6aa23031857`. Queue time was about 3 seconds. Core took 8m38s (`mix ci` 8m19s); floor took 8m55s (prod-guard test 8m23s); Dialyzer took 29s, security 36s, and `ci-gate` 3s. The gate finished 9m03s after run creation, with floor as the critical path. Core and floor ran concurrently; setup was 7–11 seconds.

The post-merge `release-please` workflow [run 44875504890](https://github.com/szTheory/fablebook/actions/runs/44875504890) completed in 30 seconds; its publish job was skipped. No separate main CI workflow ran on this merge, and no package release or deployment occurred. The exact PR-head checks cover the merged router tree.

The local full core lane passed before publication: 464 passed, 10 configured exclusions, with 397.9 seconds in ExUnit. The local `act` environment stop remains in effect and was not retried.

Across the completed PR #98 and #99 samples, setup and queue time are small relative to test steps. Core and floor already overlap. Timing varies between runs and does not support a safe CI change; retain all lanes and coverage.

## Local Plan 08-03 core lane — 2026-11-21

The test-only macro branch passed `HEX_HOME="$PWD/_build/hex-home" MIX_ENV=test bin/lane core mix ci`: 464 passed, 10 configured exclusions. ExUnit took 1,164.3s (109.4s async and 1,054.9s sync). This is slower than the earlier local Phase 8 core result of 397.9s and the hosted core job for PR #99 (8m38s). The available output shows test execution dominates, but it does not identify a repeatable per-test regression; local and hosted runtimes also differ. The run streamed over 59 MB of inventory output into the tool capture, consistent with the already recorded large-evidence behavior.

This is one slower local sample, not evidence for changing the workflow or reducing checks. Keep the complete core and floor lanes; revisit only if comparable exact-lane measurements show the overrun is recurring and a focused profile identifies safe redundant work.

## Hosted Phase 8 contract and fixture gates — 2026-11-21

The separate macro contract PR #100 head `06b7cb4422241585356efc96ae757ab4aff73b46` passed [exact-head CI run 44879867181](https://github.com/szTheory/fablebook/actions/runs/44879867181). Core took 10m56s (`mix ci` 10m40s); floor took 9m28s (the prod_guard test step 9m06s); Dialyzer took 27s, security 29s, and `ci-gate` 4s. Core and floor ran concurrently; core was the candidate critical path. The test-only PR merged as `2b05a2ee302c0eacd8d53e03c5694678d01a55cc`. Post-merge main CI [run 44880742370](https://github.com/szTheory/fablebook/actions/runs/44880742370) passed: core took 8m32s (`mix ci` 8m13s), floor 10m39s (prod_guard test 10m13s), Dialyzer 22s, security 27s, and the gate 3s. Floor was the main critical path. The paired release-please run [44880742446](https://github.com/szTheory/fablebook/actions/runs/44880742446) completed in about 33s; publication was skipped.

Fixture-control PR #101 head `1380a45ec188151ad755c05862f719198d2cce7e` passed [exact-head CI run 44882143058](https://github.com/szTheory/fablebook/actions/runs/44882143058). Core took 8m38s (`mix ci` 8m18s); floor took 8m47s (the prod_guard test step 8m19s); Dialyzer took 24s, security 35s, and `ci-gate` 5s. The jobs started promptly and overlapped. The PR merged as `5b08774fa915c53d54fcbdcb34c0844ec969f5eb`. Post-merge [main CI run 44884141633](https://github.com/szTheory/fablebook/actions/runs/44884141633) passed: core took 8m20s (`mix ci` 7m56s), floor 11m12s (prod_guard test 10m47s), Dialyzer 26s, security 23s, and gate 2s. Core/floor overlapped, with floor setting the 11m17s critical path. The paired release-please run [44884141744](https://github.com/szTheory/fablebook/actions/runs/44884141744) completed in 39s; publication was skipped.

Across these two candidate/main pairs, core and floor already run concurrently, queues and setup are small, and full-lane tests dominate. The main floor duration varied from 10m13s to 10m47s; two samples are not enough to establish a recurring regression or justify changing workflow structure, adding caches, or reducing coverage. Keep all required checks. The known `act` setup limitation is unchanged and was not retried.

## Local Phase 8 full-lane verification — 2026-11-21

The full core command `HEX_HOME="$PWD/_build/hex-home" MIX_ENV=test bin/lane core mix ci` took 7m35.62s and ran 464 tests: 463 passed, 1 failed, and 10 configured tests were excluded. The full floor prod-guard-inclusive command took 7m29.15s and ran 474 tests: 473 passed, 1 failed, and 6 configured tests were excluded. In each lane the only failure was ADR 0021's assertion against the current combined contract-test and implementation diff. ExUnit took 444.5s in core and 447.3s in floor. The full test phases dominate local elapsed time; this one pair does not establish a recurring regression.

The host-only tests completed in 0.1s with 11 passes per lane, and the core/floor production-boundary scripts passed. Current core and floor Hex audits now fail on newly published Phoenix security advisories; floor also reports MEDIUM LiveView and Plug advisories. The workflow keeps both test lanes and all security checks. Required root lockfiles remain unchanged by the active plan, so no safe pipeline optimization or quality reduction was made. The known `act` setup limitation did not change and was not retried.

## Local Phase 8 final core lane — 2026-11-22

After the Canvas readiness retry fix, `MIX_ENV=test bin/lane core mix ci`
passed 467 tests with 10 configured exclusions. ExUnit took 550.0 seconds
(116.0 seconds async and 433.9 seconds sync). The exact pinned core lane was
initialized first with `bin/lane core setup` on Elixir 1.20.4 / OTP 29.1.2.
The inventory test streamed a very large report; the tool omitted 59.4 MB from
its captured output. There is no queue time in this local run, and test
execution is the critical path.

The prior Phase 8 local core sample took 444.5 seconds in ExUnit and had one
planning-separation failure. This passing run is about 106 seconds slower, but
one local pair is not enough to distinguish added coverage, machine variance,
or a recurring regression. Hosted Phase 8 checks will provide the comparable
candidate measurement. Core and floor already overlap in hosted CI, and setup
has not been shown to dominate. No safe coverage-preserving pipeline change is
supported by this sample; keep the required lanes and the known `act` stop.

## Hosted Phase 8 initial PR-head CI — 2026-11-22

Initial candidate head `149531c4b2f95ffe67542faf1cdf94fefe5d5e34` failed
[run 45081902359](https://github.com/szTheory/fablebook/actions/runs/45081902359)
after 11m48s. Jobs began about 29 seconds after run creation. Core took 11m15s,
with `mix ci` taking 10m08s and passing; floor stopped after 28s because the
production-boundary check lacked the `dev` dependency set its verifier
compiles, and security stopped after 33s because Actionlint surfaced
ShellCheck SC2209 on the new parenthesized directory changes. Dialyzer passed
in 24s. The required gate failed on the two job failures. Core tests dominated
elapsed time while core and floor remained parallel; this single sample does
not support a timing optimization. The targeted workflow fixes preserve all
checks and lanes; compare the next exact-head run before drawing any timing
conclusion.

## Hosted Phase 8 CI after workflow fixes — 2026-11-22

PR #106 head `8b7e555d4bffde848dfd7cba02efb6f3790519a4` passed all required
checks in [run 45083323345](https://github.com/szTheory/fablebook/actions/runs/45083323345)
in 12m23s. Jobs began 2 seconds after run creation and ran concurrently. Core
took 12m14s (`mix ci` 11m04s); floor took 12m08s (floor test step 11m00s), so
core was the critical path by about 6 seconds. Security took 30s, Dialyzer
25s, and `ci-gate` 4s. Test execution dominated, with negligible queue and
setup time. Compared with the failed initial run, this run completed both
full test lanes and the gate; one pair is not enough to infer a timing trend.
No safe coverage-preserving CI optimization is supported; retain the added
host checks and both existing lanes.

## Hosted Phase 8 screenshot-free head — 2026-11-23

Screenshot-free PR #106 head `6987359b8c91f055b0ef731855197e9d0ec72a6d`
passed all required checks in [run 45087426149](https://github.com/szTheory/fablebook/actions/runs/45087426149)
in 11m59s. Jobs began 2–3 seconds after run creation. Core took 11m50s,
including 10m39s for `mix ci`; floor took 10m11s, including 8m59s for the
floor test step. Core was the critical path by about 99 seconds. Security took
29s, Dialyzer 24s, and `ci-gate` 4s. Tests dominated runtime; queue was
negligible and the core/floor host setup took about 68 seconds. Compared with
the previous passing head, this run was 24 seconds shorter overall, with no
coverage changes. Two samples do not support a timing optimization. Keep the
required host checks and both lanes.

## Local Phase 8 navigation and Canvas correction — 2026-11-22

After adding the explicit “Scenarios” sidebar label and removing the raw
source-path/JSON-Pointer footer, the full core lane passed again: 467 passed,
10 configured exclusions, with ExUnit at 597.6s (99.3s async, 498.3s sync).
The host-specific 12-test suite and pinned-source checks also passed after the
correction. The inventory-heavy test emitted a very large evidence block, so
this single local sample does not support a timing optimization. Keep the
existing tests and both CI lanes unchanged.

## Hosted Phase 8 navigation and Canvas correction — 2026-11-23

PR #106 head `44eff333b6156382949c04e0d178f6313a565d41` passed [required run
45096943180](https://github.com/szTheory/fablebook/actions/runs/45096943180)
in 10m24s. Core took 9m54s, including 8m50s for `mix ci`; floor took 10m13s,
including 9m06s for its production-guard test step. Floor was the critical path
by about 19 seconds. Security took 31s, Dialyzer 24s, and `ci-gate` 5s. The
jobs began 3 seconds after run creation; core and floor ran concurrently. Their
setup and host checks took about 59–66 seconds before their long test commands.
There were no failed jobs or retries. One run gives no basis for reducing
coverage or restructuring the jobs; keep both lanes and all host checks.

## Hosted Phase 8 owner-reviewed UI restoration — 2026-11-25

PR #106 head `4c9b2ad82ffe71b8325d2e546364076efab38982` passed [required run
45683630403](https://github.com/szTheory/fablebook/actions/runs/45683630403)
in 9m40s. Core took 8m52s, including 7m55s for `mix ci`; floor took 9m33s,
including 8m31s for its production-guard test step. Security took 34s,
Dialyzer 24s, and `ci-gate` 2s. Jobs began 2 seconds after run creation and
core/floor overlapped. Setup and host checks took about 55–60 seconds before
the full test commands, which dominate the critical path.

The immediately preceding head `a67b6c5` failed both full lanes on the same
planning-intent metadata assertion: the new dated owner record lacked required
frontmatter. It completed in 10m37s. The metadata was corrected in the next
head; no UI or production-boundary check failed. Relative to the prior green
Phase 8 run, this pass was about 44 seconds shorter, but one sample does not
show a repeatable gain. Core and floor already overlap, setup is small, and
the failures were a source-format issue rather than workflow waste. No safe
coverage-preserving CI change is supported; keep both required lanes and all
host checks.

## Hosted Phase 8 quiet Canvas status — 2026-11-25

Screenshot-free PR #106 head `df078bd45fd9433d98e229d34bea9f5583d40354`
passed [required run 45691480908](https://github.com/szTheory/fablebook/actions/runs/45691480908)
in 12m27s. Jobs began 2 seconds after run creation and overlapped. Core took
12m18s, including 11m04s for `mix ci`; floor took 9m50s, including 8m47s for
the production-guard test step. Core set the critical path by 2m28s. Security
took 42s, Dialyzer 23s, and `ci-gate` 4s. There were no failures or retries.

Compared with the immediately preceding green head, total duration increased
by 2m47s and the core test step by 3m09s; floor increased by 17s. Both test
lanes already overlap, and the long core test command dominates this run. One
slower sample does not establish a trend or justify a pipeline change. Keep
both lanes and all checks unchanged.

## Local Phase 8 Journey-scoped Scenario fix — 2026-11-25

The first captured core-lane attempt stopped at strict Credo before ExUnit:
`assign_journey/3` had one nesting level beyond the configured limit. The
selection branches were extracted to `assign_journey_selection/5`; strict
Credo and the focused operator-host suite then passed. The full core lane on
the source content committed as `a339f67f5c2e8afb6cec68e216639b785cac694c`
passed: 467 tests, 10 configured exclusions, and 652.3s in ExUnit (169.4s
async, 482.9s sync). The inventory-heavy test emitted its expected large
evidence block. The failed first attempt ended before the test suite and was
fixed before the passing run.

Compared with the previous local Phase 8 core run (597.6s), ExUnit was 54.7s
slower. This one sample does not establish a trend. The core tests dominate
elapsed time; hosted core and floor lanes already overlap, and their setup is
short relative to testing. No safe coverage-preserving optimization is
supported; keep all lanes and checks unchanged. The following exact-head
hosted run passed on the reviewed candidate.

## Hosted Phase 8 Journey-scoped Scenario fix — 2026-11-25

Screenshot-free PR #106 head `2e648f5efa4c440541d0cd25b397370d8637af05`
passed all required checks in [run 45713720366](https://github.com/szTheory/fablebook/actions/runs/45713720366)
in 11m48s. Core took 9m33s, including 8m27s for `mix ci`; floor took 9m34s,
including 8m32s for its production-guard test step. Floor set the critical
path by 1 second. Security and Dialyzer each took 31s, and `ci-gate` took 2s.
Core began 25 seconds after run creation; floor began 1m51s after creation.
There were no failures or retries.

Compared with the previous green head, overall time was 39 seconds shorter;
core `mix ci` was 2m37s shorter and the floor test was 15 seconds shorter.
Both test lanes still dominate runtime, and the floor start delay affects the
critical path. A single run does not establish a repeatable improvement or a
safe pipeline change. Keep the required lanes and checks unchanged. The final
UAT, verification, review follow-up, and source-boundary decisions are included
in the candidate evidence update; the pushed final head must also receive green
required CI before merge.

## Hosted Phase 8 final-evidence head with citation failure — 2026-11-26

PR #106 head `54273ca4f9f72ee63fc8bc86b9405ea35d9aece9` completed [run
45749038160](https://github.com/szTheory/fablebook/actions/runs/45749038160)
in 13m08s, but required CI failed. Jobs began 2 seconds after run creation and
core/floor overlapped. Core took 10m54s (`mix ci` 9m53s); floor took 12m59s
(the prod-guard test step 11m38s), setting the critical path. Security took
38s, Dialyzer 23s, and `ci-gate` 5s.

Both full test lanes failed the same corpus assertion because two references
in `08-VERIFICATION.md` used abbreviated `INT-20261125-06` and
`INT-20261125-04` IDs. The other checks passed. After those report citations
were corrected, a later focused corpus run found the same shorthand in the
new timing note; both locations now use canonical IDs. The final focused
corpus check passed (1 test, 21 excluded, 32.4s locally). This is planning-
document data, not a source or workflow failure. The full core and floor lanes
remain required. The focused check belongs before hosted full lanes for
planning changes; one event does not justify adding it as duplicate work to
every CI run. Measure that tradeoff if the early gate is proposed. The local
`act` stop is unchanged and was not retried.

## Hosted Phase 8 final head and post-merge main — 2026-11-26

PR #106 reviewed head `4f6648234530cff9de65a09fa7aa370aa4151b43` passed all
required checks in [run 45756117110](https://github.com/szTheory/fablebook/actions/runs/45756117110)
in 10m22s, then merged as `3cb5a52bf7faf97ba5fb2c38783a58ebe116b413`. The
merge-triggered [main CI run 45757588558](https://github.com/szTheory/fablebook/actions/runs/45757588558)
also passed in 10m42s. Core took 9m15s (`mix ci` 8m21s); floor took 10m31s
(the production-guard test step 9m21s), setting the critical path. Security
took 34s, Dialyzer 32s, and `ci-gate` 5s. All jobs started about two seconds
after run creation and core/floor overlapped. The final PR-head run took
10m22s: core was 9m30s (`mix ci` 8m25s), floor 10m13s (production-guard
tests 9m04s), security 37s, Dialyzer 24s, and `ci-gate` 4s.

The paired [release-please run 45757588572](https://github.com/szTheory/fablebook/actions/runs/45757588572)
completed in 49s and skipped its publish job; no release occurred. The core
and floor suites dominate elapsed time, while checkout/setup and the source,
host-route, and production-boundary checks before the suites are short. The
lanes already run concurrently, and this one timing comparison does not show a
repeatable regression or a safe structural reduction. Keep all required lanes,
security checks, and early consistency checks unchanged. The local `act`
no-retry stop remains because the ARM64 OTP versus amd64 container mismatch is
unresolved; it was not retried.

## Hosted v0.7 closeout initial PR head — 2026-11-26

Closeout PR #107 head `34ba30699dc7ca1f3527f1d0bddd369b7042f035` failed
[run 45762464609](https://github.com/szTheory/fablebook/actions/runs/45762464609)
in about 43 seconds. Both core and floor stopped at the early
`bin/verify_logistify_source --check-pinned` step because the verifier looked
only in the active phase directory after the v0.7 archive moved its manifest
under `.planning/milestones/v0.7-phases/`. Security and Dialyzer passed; neither
test suite started. The standalone self-test passed locally, while the pinned
check reproduced the missing-path failure before the fix. The verifier now
resolves the active manifest first and otherwise requires one unambiguous
archived manifest. The self-test and pinned-source check passed locally before
the next hosted run. The early check exposed the archive bug before the two
full test lanes could run; keep all checks and lanes intact.

Follow-up head `b8c568f6127f089408e38a5589534178fa485fff` failed
[run 45763034221](https://github.com/szTheory/fablebook/actions/runs/45763034221)
in 43 seconds. The source self-test and pinned check passed, but each lane's
focused operator-host check found one failing assertion: the host test still
read the manifest from the old active-phase path. The floor log reported 19
tests and 1 failure. Security passed; neither full core nor floor suite
started. The test fixture now reads the archived manifest, and the ADR research
link now points to its archived location. The host test started about 23–24
seconds into each job and took
12–14 seconds. These early checks caught two separate archive path assumptions
without spending time on the full suites. Keep the full checks and lanes
unchanged.

## Hosted v0.7 closeout final head and post-merge main — 2026-11-26

PR #107 head `d0b49d06d879bf84733aa0c06b60bea4329590d5` passed required CI in
[run 45763508605](https://github.com/szTheory/fablebook/actions/runs/45763508605)
in 13m01s. Jobs began about two seconds after run creation and core/floor
overlapped. Core took 12m03s (`mix ci` 10m54s); floor took 12m54s, setting the
critical path. Security took 33s, Dialyzer 29s, and `ci-gate` 3s. The two prior
archive-path failures were caught by early checks before either full suite
started.

After PR #107 merged as `692501c46a191cbaf79e69dd360168058301e8db`, [main CI
run 45765100650](https://github.com/szTheory/fablebook/actions/runs/45765100650)
passed in 12m27s. Core took 12m18s (`mix ci` 11m03s); floor took 9m52s
(production-guard test step 8m53s). Core set the critical path; security took
33s, Dialyzer 30s, and `ci-gate` 3s. Jobs again started promptly and the test
lanes overlapped. The paired [release-please run
45765100715](https://github.com/szTheory/fablebook/actions/runs/45765100715)
completed in 38s with publishing skipped.

The full test lanes still dominate runtime and already overlap. Early source
and host checks caught the two archive path assumptions before the expensive
suites; removing or delaying those checks would increase iteration cost. These
measurements support no safe coverage-preserving CI restructuring. Keep both
lanes and all checks unchanged.

## Hosted planning checker prerequisite — 2026-11-26

PR #108 delivered the typed checker prerequisite for v0.8. [Hosted CI](https://github.com/szTheory/fablebook/actions/runs/45848647777) passed on the reviewed PR head in 14m10s.
- core took 9m55s (main test step 8m49s).
- floor took 14m01s (main test step 12m44s).
- security took 32s.
- dialyzer took 23s.
- ci-gate took 4s.
The required lanes overlapped. The test suites set the critical path, and the run does not identify a safe coverage-preserving reduction.
Compared with the v0.7 closeout runs, the slow lane varied while setup stayed short. The same checks and both supported lanes remain required.

## Hosted Phase 9 exact-head CI and post-merge main — 2026-12-01

Phase 9 PR #110 reviewed head `d7968d5ebd74d2ab8e82c4bfca9b977c32636ac2` passed all required checks in [run 46686867353](https://github.com/szTheory/fablebook/actions/runs/46686867353). The gate completed 10m22s after run creation. Core took 9m52s (`mix ci` 8m47s); floor took 10m13s (prod-guard test 8m59s); Dialyzer took 34s, security 35s, and `ci-gate` 4s. Core and floor overlapped, with core setting the critical path.

After merge `941e670c60bfcffbd084e2ecc228b37e159365b1`, main CI [run 46689183116](https://github.com/szTheory/fablebook/actions/runs/46689183116) passed in 10m15s. Core took 9m28s (`mix ci` 8m10s); floor took 10m05s (prod-guard test 9m05s); security took 37s, Dialyzer 24s, and `ci-gate` 4s. Core and floor overlapped, with floor setting the critical path.

The initial Phase 9 candidate run failed in core/floor because the planning contract test requires its assertion-only test change to land separately from the requirements-file change. PR #111 delivered that test serialization fix independently without changing the guard; after it merged, PR #110 incorporated main and the final reviewed head passed. The failure did not justify weakening the contract. The final run shows test execution dominates, while the lanes already overlap and setup remains short. This sample supports no safe coverage-preserving pipeline change; keep the current checks and lanes.

## Hosted Phase 11 final PR and merged-main CI — 2026-12-04

The final reviewed PR #117 head `b4f108fc8b9a9c8eef251325a631d76fd5029790` passed [run 47251706305](https://github.com/szTheory/fablebook/actions/runs/47251706305) in 12m48s. Core took 11m20s; floor took 12m37s, setting the critical path. Security and Dialyzer took 40s and 41s, and `ci-gate` took 5s. Jobs started about 2 seconds after run creation and overlapped; `ci-health` and `nightly` were skipped on this PR run.

The squash merge body retained the earlier `[ci skip]` ship-note commit, so the normal main push workflow did not start. Main was verified at merge commit `1b4386219d4639b983770eac4851b27afa6fa31a` by manually dispatching the existing CI workflow. [Run 47253782693](https://github.com/szTheory/fablebook/actions/runs/47253782693) passed in 12m45s. Core took 9m38s; floor took 12m34s, setting the critical path. Dialyzer took 32s, security 29s, nightly 1m45s, ci-health 1m36s, and `ci-gate` 5s. Jobs started within 3 seconds and overlapped.

The paired runs confirm that the full core/floor suites dominate elapsed time and already run concurrently. Floor duration was effectively unchanged between the two runs; core varied by about 1m42s. This pair does not support a pipeline change. Keep all existing lanes and gates. The known local `act` no-retry stop is unchanged and was not retried.

## Hosted v0.11 archive closeout PR and merged-main CI — 2026-12-05

Archive PR #121 reviewed head `2d98f64deed39128c0379b48e586105e9231adf2` passed exact-head hosted CI [47466034011](https://github.com/szTheory/fablebook/actions/runs/47466034011) in 11m47s, then squash-merged as `3261cedeecfe5a332f9997f43cf6a47d50e9561d`. Core took 11m37s (`mix ci` 9m42s); floor took 10m45s (prod-guard test 8m45s); Dialyzer took 2m52s, security 1m09s, and `ci-gate` 4s. Core and floor overlapped; the full CI lanes dominated. Nightly and ci-health were skipped for the PR event.

The merged tree equals the reviewed tree. The automatic push workflow nevertheless ran on main: [run 47467439211](https://github.com/szTheory/fablebook/actions/runs/47467439211) passed in 13m20s. Floor took 13m11s (prod-guard test 11m00s), core 9m58s (`mix ci` 8m06s), Dialyzer 2m37s, security 56s, and `ci-gate` 4s; core and floor overlapped. Nightly and ci-health were skipped. The floor duration varied by 2m26s between the two runs while core and setup stayed shorter; the suites remain the critical path, and the sample supports no safe coverage-preserving reduction.

The paired release-please workflow [run 47467439241](https://github.com/szTheory/fablebook/actions/runs/47467439241) succeeded in 42s with its publish job skipped. No package release or tag publication occurred. The local `act` no-retry stop remains in force and was not retried.

## Hosted Phase 13 PR-A to PR-D — 2026-12-05

Exact-head hosted runs for the four Phase 13 PRs, all green with `ci-gate` passing:

| PR | core | floor | dialyzer | security |
|----|------|-------|----------|----------|
| #123 (ADR 0030, test-only `lazy_html`) | 10m46s | 10m53s | 2m39s | not recorded |
| #124 (tokenizer, markup, redaction, publish) | 10m35s | 10m52s | 34s | not recorded |
| #125 (`mix fablebook.bundle`) | 9m59s | 12m47s | 32s | not recorded |
| #126 (review hardening) | 10m25s | 11m24s | 32s | 33s |

The critical path is the floor lane, 10m52s to 12m47s, and core is within about a minute of it; both run the full root suite plus the operator host tests. The Phase 12 Dialyzer rise (2m40s) reappeared only on #123, which added the `lazy_html` dependency to the PLT; the later runs are about 32s, so the cost is a one-time PLT rebuild, not a steady regression. No change is safe to make from this data: the runs are comparable, the lanes are not duplicated, and no job is serialised behind another without need. The hosted mutation lane is weekly and not on this path. Locally the mutation floor script takes about 15 minutes and is sensitive to concurrent load (one Tokenizer mutant timed out while Dialyzer ran at the same time and passed alone), so run it by itself.


## Hosted Phase 14 PR A and the PR B headroom change — 2026-12-05

PR A (`hosts/vanilla`, consumer smoke, install docs; #133) measured `core` 10m25s and `floor` 11m23s on the pull request checks. The pre-merge dispatch on the PR A head measured `core` 790 s, `floor` 651 s and `nightly` 1258 s, under the 25-minute threshold, so the `nightly` timeout literal stays at 30.

PR B moves the repeated operator-host steps of `core` and `floor` into `bin/verify_operator_host` (same files, flags and order), adds `bin/verify_vanilla_host` to `core` only, raises the `core` `timeout-minutes` from 15 to 20 for the second host compile, and relabels the nightly step `Run the mutation floors`. `ci.yml` goes from 246 to 230 lines. No lane, gate or compile is dropped. The efficiency fan-out conclusion is in `.planning/research/2026-12-05-ci-efficiency-fanout.md`; PR B is only its prerequisite step. The first exact-head `core` time is recorded in the 14-04 SUMMARY and revisited after the nightly receipt. The local `act` no-retry stop is unchanged and was not retried.

## Hosted Phase 29 e2e lane — 2026-12-21

Owner direction: INT-20261029-08, INT-20261120-13, INT-20261125-08; ADR 0010 (a check that did not run is `not-run`). This plan adds the operator leg to the existing `e2e` job through `bin/verify_e2e`; it adds no job, workflow or YAML step.

Run: not-run
Head: not-run
Event: not-run
Conclusion: not-run
e2e job duration: not-run
Longest non-gate job: not-run
Critical path: not-run
Queue: not-run
Gate: not-run
Local verify_e2e duration: 29.11 s

The hosted fields are `not-run` because this plan was executed before the phase branch was pushed and before the PR's exact-head `e2e` run existed. The follow-up owner is the phase PR's exact-head CI run; read the `e2e` job duration with `gh run view <run-id> --json jobs` (job `completedAt` minus `startedAt`) and replace every `not-run` field above with that receipt. No hosted duration is claimed here.

The local figure is one developer-machine observation of the whole script: the vanilla leg passed 11 browser tests in 4.0 s and the new operator leg passed 6 browser tests in 4.7 s, with the rest being dependency checks, compiles, the asset build and the operator dev-server start. It is not comparable to a hosted job duration.

Comparison with the Phase 24 e2e receipt (133 s): the Phase 24 `e2e` job finished 230 s under the 363 s floor (1) critical path, so the second leg changes the critical path only if the hosted `e2e` job grows past the slowest partition leg. The local operator browser test adds about 5 s of test time plus a dev-server start; no hosted delta is measured, so no improvement is claimed and no CI change is made. All gates, lanes and coverage are preserved.


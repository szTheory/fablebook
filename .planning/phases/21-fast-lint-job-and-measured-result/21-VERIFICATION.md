---
phase: 21-fast-lint-job-and-measured-result
plan: 03
source: automated
tested_revision: 8af105bc489a4070b0a9fa295483e7c70bb78930
requirements: [SUITE-06, SUITE-07]
status: passed
hosted_run: "https://github.com/szTheory/fablebook/actions/runs/48432137344"
---

# Phase 21 Verification

Every row is `source: automated`. Tested revision `8af105bc` is the reviewed head of PR #152, squash-merged as `549c786f8c8ef9b5a8820cf35f48b7e246bf14fb`. Evidence: `evidence/hosted-attempts.tsv`, `lint-steps.tsv`, `lint-cache.tsv`, `baseline-legs.tsv`, `critical-path.tsv`, `lint-ttf.tsv`, `local-lint.tsv`. Owner direction: INT-20261206-01, INT-20261209-02, INT-20261209-03, INT-20261109-01 (publish).

## Acceptance map

| Criterion | Acceptance | Evidence | Result |
|---|---|---|---|
| Roadmap 1 (lint job in the gate) | `ci.yml` has a `lint` job running format check, `compile --warnings-as-errors`, `credo --strict` and the xref cycle check, and `lint` is in the `ci-gate` needs | PR #152 diff; `lint-steps.tsv` shows the four steps passing in all three attempts; `ci_shape_test` and `ci_health_test` (200 tests) passed unedited | pass |
| Roadmap 2 (budget kept) | `ci.yml` at most 250 lines, three workflows, no `paths` filter, no gate lowered | `ci.yml` is 247 lines; `.github/workflows/` holds `ci.yml`, `hex-publish.yml`, `release-please.yml`; no job, lane, test or coverage removed | pass |
| Roadmap 3 (early failure signal) | A Credo or format error fails within about two minutes of push | `lint-ttf.tsv`: Credo probes 45, 37 and 40 s judged, median 40 s against the fixed 150 s rule; format probe 36 s. Verdict `met` | pass |
| Roadmap 4 (at least three exact-head hosted runs) | Three exact-head attempts compared with the v0.14 median 4:33 | `critical-path.tsv`: critical path 305, 319, 326 s (median 319 s), gate 312, 327, 334 s (median 327 s); +46 s against 273 s; inside the 293 to 321 s baseline range, so no measurable change attributable to lint | pass (recorded honestly: no saving) |
| Roadmap 5 (green final head, nothing lowered, nothing released) | Exact head green, no `[ci skip]`, no dependency, gate, lane or coverage change, nothing released | Run 48432137344 green on `8af105bc` in all three attempts; no skip-CI marker; nothing released, tagged, published or deployed | pass |
| SUITE-06 | Fast `lint` job in `ci-gate`, at most 250 lines, fails a Credo or format error within about two minutes | Rows above. SUITE-06 was flipped early by the Phase 20 docs PR #151 (see Requirement bookkeeping) and is now true at merge commit `549c786` | pass |
| SUITE-07 | CI-PERFORMANCE records at least three exact-head hosted runs, the comparison with 4:33 and the time to first failure; final head green; honest | CI-PERFORMANCE section `Hosted v0.15 Phase 21 fast lint job and measured result` | pass |

## Commands and observed results

| Command | Result |
|---|---|
| actionlint with the hosted security-job ignore, yamllint, zizmor offline on the pinned image (plan 01, rev `daf79c6`) | exit 0, exit 0, exit 0 with no findings; no `fablebook-21` container left |
| `bin/lane core mix format --check-formatted`, `compile --force --warnings-as-errors`, `credo --strict`, `xref graph ... --fail-above 0` (plan 01) | all exit 0 (0.78, 7.58, 2.29, 0.59 s local) |
| `bin/lane core test test/contract/ci_shape_test.exs test/contract/ci_health_test.exs` (plan 01) | 200 passed, tests unedited |
| `grep` for the `lint` job id in `ci.yml` and in the gate needs (plan 01; closes the Phase 20 absent-lint residual) | present |
| Hosted run 48432137344, attempts 1 to 3 on head `8af105bc`, event `pull_request` | all jobs and `ci-gate` success each time |
| Three Credo probes and one format probe (PRs #153 to #156) | lint job failed at the expected step in each; runs cancelled; PRs closed unmerged |
| `act` | not-run (recorded ARM64/amd64 setup-beam stop, INT-20261120-13, cause unchanged) |
| `bin/lane core test test/planning --warnings-as-errors`, `mix format --check-formatted`, `compile --warnings-as-errors`, `credo --strict`, xref | see the plan 03 SUMMARY |

## Contract files touched

None. `git diff --name-only 8c161c1..549c786` shows only `.github/workflows/ci.yml` and `.planning/**` (the ROADMAP, the phase plans, context, summary and local-lint evidence). No `test/**` file changed, so ADR 0021 (a `test/contract/**` edit never rides with `.github/**` or `lib/**`) is satisfied by construction, and `ci_shape_test` passed unedited against the new job. This docs pull request also changes no `test/**` file, so the SUITE-07 flip in REQUIREMENTS.md and the new intent source ride it without an ADR 0021 pairing conflict.

## Lint job

The job as merged: `ubuntu-24.04`, `timeout-minutes: 10`, SHA-pinned checkout with flow-style `with: { persist-credentials: false }`, the shared setup action, four steps each prefixed `MIX_ENV="test"`. `ci.yml` is 247 lines, three workflows, no `paths` filter, `lint` in the `ci-gate` needs. Findings: the prefix is quoted because the unquoted form fires shellcheck SC2209 four times; `with:` is flow-style because a block-style variant reaches 251 lines and fails the gate-comment control. The Phase 20 residual (an absent lint job is accepted by the pin) is closed by the job-id grep above.

## Measured result

- Critical path median 319 s (range 305 to 326 s) against the v0.14 median 273 s: +46 s; gate median 327 s against 277 s: +50 s. Against the three same-era baselines without lint (293, 321, 318 s) the median sits inside the range, so `no measurable change`; the drift above 4:33 pre-exists the lint job. Lint finished before the slowest leg in every attempt.
- Time to first failure: median 40 s over the three Credo probes (45, 37, 40 s), threshold 150 s, verdict `met`; format probe 36 s. Branch A (met) was taken: SUITE-06 stays `Complete`, the delivery receipt is added and `phase complete 21` is run.
- The roughly two-minute figure is the failure time of the `lint` job itself. The required `ci-gate` check and the run conclusion report only at gate time (about 5 minutes), because `ci-gate` waits for every needs job, so a pull request's overall check does not turn red any sooner than that.
- The three attempts are reruns of one head and therefore not independent samples; the three Credo probes ran in one runner pool within four minutes, also a small sample.
- Cost: the lint job adds a median 37 s of runner time to every run (about 1.9% of the roughly 1910 runner-seconds of attempt 1). Under Operating policy 6 this is a recurring runner-minutes cost traded for earlier feedback on errors, not a saving.
- Method deviation: the probes were branched from `main` after the merge, and the deliberate-error heads were pushed with `--no-verify` on throwaway `ci/21-lint-ttf-probe-*` branches only, under the owner's explicit authorization (INT-20261209-03). Probes #153 to #156 were closed unmerged and their branches deleted.

## Requirement bookkeeping

`.planning/REQUIREMENTS.md` showed SUITE-06 as `[x]` and `Complete` from the Phase 20 docs PR (commit 8c161c1), because that completion handler also closed the SUITE-06 id named in Phase 20's roadmap line, before the lint job existed. The line became true at merge commit `549c786f` of PR #152 and is not flipped back. SUITE-07 is flipped here because its final-head evidence exists only after that merge.

## ADR 0017 note

The job table in ADR 0017 predates the `lint` job and is not edited in this pull request, which changes no `docs/` file; an ADR amendment is the owner's.

## Residuals

- `_build` caching from pull request runs stays Owner-gated (ADR 0017 amendment); the project compile is cold on every pull request (7 to 11 s in the lint job).
- Cold dependency cache cost not measured (no cache miss observed).
- The post-merge `main` run of `549c786` is not used as a sample; `nightly` and manual dispatch are `not-run`.
- Critical-path drift above 4:33 (293 to 321 s on baselines) is pre-existing and uninvestigated here.
- The ADR 0017 job table awaits an owner amendment.

## Hosted result

Exact head `8af105bc489a4070b0a9fa295483e7c70bb78930` (PR #152, merge `549c786f8c8ef9b5a8820cf35f48b7e246bf14fb`): all required checks green in each of three attempts of run https://github.com/szTheory/fablebook/actions/runs/48432137344. Per attempt critical path 305, 319, 326 s and lint 37, 33, 38 s; full per-leg rows in `evidence/hosted-attempts.tsv`.

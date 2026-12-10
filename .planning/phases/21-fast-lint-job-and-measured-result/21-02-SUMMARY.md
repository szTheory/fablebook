---
phase: 21-fast-lint-job-and-measured-result
plan: 02
subsystem: ci
tags: [ci, lint, hosted-measurement]
requirements: []
status: complete
plan_head_before: 8af105bc489a4070b0a9fa295483e7c70bb78930
plan_head_after: 8af105bc489a4070b0a9fa295483e7c70bb78930
actuals:
  tasks: 2.5
  commits: 0
---

# Phase 21 Plan 02: Hosted measurement Summary

Tasks 1 to 3 are complete. Tasks 1 and 2: three green exact-head attempts of one run (PR 152, merged as 549c786), critical path compared. Task 3: four throwaway draft probe PRs (153 to 156, branched from main after the lint job merged, pushed with `--no-verify` under the owner's explicit authorization for throwaway probe branches only, each run cancelled once lint failed, each PR closed unmerged with its branch deleted).

**Time to first failure (`evidence/lint-ttf.tsv`):** Credo probes 45, 37 and 40 s judged (the larger of push-based and creation-based), median **40 s**; the format probe 36 s. The rule (median of the three Credo probes at or below 150 s) gives **met**. The figure is the `lint` job's failure time; the required `ci-gate` check and the run conclusion report at gate time, about five minutes, because `ci-gate` waits for every `needs` job. The four probes ran in one runner pool within four minutes, so they are not independent samples.

## Task 1 and 2 results (PR 152, run 48432137344, head 8af105bc, event pull_request, attempts 1 to 3 by `gh run rerun`)

| Attempt | core max s | floor max s | critical s | gate s (since first job created) | lint s | lint ended before slowest leg |
|---|---|---|---|---|---|---|
| 1 | 305 | 291 | 305 | 312 | 37 | yes |
| 2 | 291 | 319 | 319 | 327 | 33 | yes |
| 3 | 299 | 326 | 326 | 334 | 38 | yes |
| median | | | 319 | 327 | 37 | |

Baselines (read-only): main a5ad039 run 48426289461 critical 293, gate 300; Phase 20 run 48425204911 critical 321, gate 328; Phase 19 run 48385071553 critical 318, gate 477 (its legs queued up to about 150 s). v0.14 median 273 / 277.

- Against 4:33 (273 s): median critical +46 s, median gate +50 s. The baselines show the same drift without a lint job (293 to 321 s).
- Against the baseline range 293 to 321 s: median 319 is inside, so `no measurable change`. Attempt 3 (326 s) is 5 s above the slowest baseline; it stays in the median. Queue seconds of every leg were 2 to 3 s in all attempts, so no runner contention from the added job.
- Lint ends before the slowest leg in every attempt, so it adds nothing to the critical path.
- Lint job steps (s, attempts 1/2/3): checkout 6/4/6, setup 10/10/9, format 1/1/0, credo 7/7/8, compile 8/7/11, xref 0/0/0. Whole job 37/33/38.
- Cache: setup step reported a hit on `mix-Linux-X64-OTP-29.1.2-v1.20.4-otp-29-test-495d116eff12af21` in lint and core (1) in all three attempts. A cold dependency cache was not observed (unmeasured).
- Indicative only, NOT the plan's measurement: Credo finishes about 29 to 31 s after run creation in these green runs (setup ends about 15 to 20 s in, credo 7 to 8 s), far below 150 s. A failure at Credo would stop before compile and xref.

## Task 3: not-run

Probe 1 (Credo error, `lib/fablebook/lint_probe.ex` with `IO.inspect/1`) verified locally: format exit 0, compile `--warnings-as-errors` exit 0, `credo --strict` exit 16 naming only the probe file. The commit was made on `ci/21-lint-ttf-probe` but `git push` was blocked by the local pre-push hook (credo). Pushing with `--no-verify` was denied. Abort path run: no remote branch, no probe PR, local branch deleted, probe file gone, HEAD and PR head are 8af105bc. `lint-ttf.tsv` holds four `not-run` rows. Verdict on SUITE-06 two minutes: not measured (no verdict; indicative figure above suggests it would be met). Nothing applied to ci.yml.

Needed to finish: owner decision to allow pushing the deliberate-error probe heads past the pre-push hook (for example `git push --no-verify` on the throwaway branch only), or a different probe route.

## Deviations

- Task 3 incomplete (above). lint-cache.tsv has columns attempt, job, result, cache_key (job column added so lint and core (1) keys compare).
- Probe commit `1884144` existed only locally on the deleted probe branch.

Evidence (untracked): hosted-attempts, lint-steps, lint-cache, baseline-legs, critical-path, lint-ttf TSVs.

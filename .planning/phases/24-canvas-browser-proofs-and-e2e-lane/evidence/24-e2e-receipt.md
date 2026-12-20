# 24-05 exact-head e2e receipt

Run: [50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412)
Head: `77521a420fd665a0b73546dd19daa5e7a6891c33` (event `pull_request`, conclusion `success`)
e2e job: [155984247736](https://github.com/szTheory/fablebook/actions/runs/50552380412/job/155984247736), 133 s, green

This is the code-head run. A file inside the pull request cannot cite its own final-head run, so the final-head link belongs in the pull request description.

**Final-head receipt (added after merge).** The merged tree is `519aa2101c023cf4a6a6de4fa50a02305567f4a4`, whose tree is identical to head `208a58a4b9f90b21ae6fbca4c7ec38a4f08c51ba`. That head's run [50561851902](https://github.com/szTheory/fablebook/actions/runs/50561851902) was green: all jobs `success`, `e2e` 101 s, critical path 324 s (floor 3), wall 333 s. Both figures are recorded because the code head and the final head differ by the review fixes and the verification commit.

## Method

`gh run view 50552380412 --json event,conclusion,headSha,createdAt,updatedAt,jobs`. Job duration is `completedAt` minus `startedAt` (queue excluded). Queue is run `createdAt` to the first non-skipped job `startedAt`. Critical path is the larger of the slowest core leg, the slowest floor leg and the `e2e` job. Gate time is `ci-gate` `completedAt` minus the run `createdAt`. Wall is run `createdAt` to `ci-gate` `completedAt`.

## Timings

| Measure | Value |
|---------|-------|
| Run created | 2026-12-19T23:13:27Z |
| First job start | 2026-12-19T23:13:50Z |
| Queue (created to first start) | ~24 s |
| `e2e` job | 133 s (23:13:51Z → 23:16:04Z) |
| Longest non-gate job | floor (1), 363 s (23:13:51Z → 23:19:54Z) |
| Critical path | 363 s (floor (1)); the `e2e` job finished 230 s under it |
| `ci-gate` completion | 2026-12-19T23:20:01Z |
| Gate time (created to gate completion) | 394 s |
| Wall (first start to last finish) | 371 s |

Per-leg and fast-job durations (job start to finish, seconds):

| Job | Duration |
|-----|----------|
| core (1) | 270 |
| core (2) | 220 |
| core (3) | 289 |
| core (4) | 197 |
| floor (1) | 363 |
| floor (2) | 138 |
| floor (3) | 234 |
| floor (4) | 213 |
| e2e | 133 |
| lint | 53 |
| security | 26 |
| dialyzer | 28 |
| ci-gate | 5 |

The `e2e` job is not on the critical path: it ran in parallel under floor (1), the slowest partition leg, and finished 230 s before it.

## Comparison with the Phase 23 receipt

`evidence/23-02-hosted-receipt.md` recorded wall 348 s against a main baseline of 298 s, with a longest job of 299 s. This run is wall 394 s with a longest job of 363 s (floor (1)). The `e2e` job itself is 133 s and parallel, so the difference is the partition legs' run-to-run variance, not the added lane; one run per side cannot separate the two. No speedup is claimed.

## Resolution path (not proof)

Two earlier heads failed in the container before this green run; they are the resolution path, not evidence for any ledger row:

1. Run [50551138676](https://github.com/szTheory/fablebook/actions/runs/50551138676): the `e2e` job failed in 56 s. `erlef/setup-beam` reported `Tried to map a target OS from env. variable 'ImageOS' (got undefined), but failed`. Fixed by setting `ImageOS: ubuntu24` in the job environment.
2. Run [50552021907](https://github.com/szTheory/fablebook/actions/runs/50552021907): the `e2e` job failed in 63 s with `Unable to locate executable file: unzip` while installing Elixir. Fixed by adding `unzip` to the apt step alongside `build-essential`. The run itself is marked `cancelled` because a later push superseded it; the `e2e` job's failure and duration are recorded above.

## Honest limits

- Every figure above ran. Nothing that did not run is reported as a pass.
- The final-head run is cited in the pull request description, not here.
- No gate, lane, job, test or coverage item was removed or weakened to produce this receipt. The `e2e` job is in `ci-gate.needs`, so a red `e2e` job fails the gate.

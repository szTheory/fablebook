---
phase: 17
status: passed
---

# Phase 17 Verification

Matrix PR: #142, squash `731fa2db11faeb8de693f03d3b11cf10fa6dc51a` on reviewed head `0dde05bd17c911f521dce3e45d8672b4d7103db7`. Run: https://github.com/szTheory/fablebook/actions/runs/47607858919 (3 attempts).

| Criterion | Evidence |
|---|---|
| ROADMAP 1: core and floor run as a 4-leg matrix | `core (1..4)`, `floor (1..4)` green in every attempt; `ci.yml` 243 lines |
| ROADMAP 2: pin test passes unedited | 134 passed locally with no test file changed; hosted core green on all legs |
| ROADMAP 3: one required gate, SHA pins, timeouts | `ci-gate` success each attempt; no pin or workflow-count change |
| ROADMAP 4: before and after from exact-head runs, honest saving | CI-PERFORMANCE Phase 17 entry; median critical 4:33 versus 11:21, saving 6:48, spread 2 to 3 minutes; recompute from `evidence/after-legs.tsv` |
| ROADMAP 5: nothing removed or released | `git diff --name-only` for the merge commit lists `.github/workflows/ci.yml`, `docs/adr/0017-ci-cd-layout.md` and `.planning/**` only; no tag, publish, version bump or deployment |
| CIPATH-04 | PR #142 receipt in PHASE-DELIVERIES.json; Result sums equal unpartitioned counts for attempt 1; attempts 2 and 3 counts `not-run` |
| CIPATH-05 | Phase 17 entry with stop-rule verdict (not triggered) and next bottleneck |

Not run: `nightly` workflow, manual dispatch path, full local suite (INT-20261205-07), Result counts for attempts 2 and 3.

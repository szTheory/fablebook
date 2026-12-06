---
phase: 17
phase_name: "partition-matrix-and-measured-result"
project: "Fablebook"
generated: "2026-12-06"
---

# Phase 17 Learnings: Partition matrix and measured result

## Decisions
- Four legs for each lane, timeout 10, host groups on core leg 3 (operator) and 2 (vanilla) and floor leg 3. Research gated on leg 3 and 2, not leg 1, because leg 1 holds the heaviest module. This deviated from the literal "leg 1" wording and it paid off: legs stayed within about 1 to 1.3 minutes of each other in the clean attempts.
- No retune after the first run: the critical path was floor leg 1 (4:33), so moving core digits could not shorten the gate. Judgment: floor leg 3 variance (queue and host placement) is noise-sized, so no further retune.
- Reruns of the same pull_request run before merge gave three exact-head samples without extra heads or a post-merge note commit. It was worth it: attempt 3 exposed the variance range.

## Lessons
- Median critical 4:33 against 11:21 (saving 6:48); worst attempt 6:23 because a slower host and a 71 s queue hit floor leg 3. A 2 to 3 minute spread still applies.
- Per-leg job logs are 50 to 70 MB because the OTP inventory prints to stdout, and they contain terminal escape sequences, so `gh api` needs `--allow-escape-sequences`. Parallel downloads stalled; stream through grep one at a time, or read durations from `gh run view --json jobs`. Only attempt 1 counts were read.
- Skipped credo before a push cost a failed head in Phase 16; `bin/pre_push` now runs the cheap gates first.
- Timeout 10 gave 1.57x headroom on the worst leg, under the 2x target; no leg approached the limit.

## Surprises
- The model (core 3:30, floor 4:30) held for floor and ran about 40 s optimistic for core.
- The host group costs about a minute of fixed time on its leg and sits on the critical path in the slow sample.

## Recommendations for the Owner
- The two wall-clock assertions (`RedactTest`, `CatalogPerformanceTest`) are flake risks under ADR 0015; replace with deterministic proxies.
- Memoize `verify_receipt_lines!`.
- Add a fast `lint` job for an early signal.
- Make "trim low-value tests with mutation and property evidence" the next milestone.
- Floor leg 3 placement: recommendation only; no retune, diminishing returns.

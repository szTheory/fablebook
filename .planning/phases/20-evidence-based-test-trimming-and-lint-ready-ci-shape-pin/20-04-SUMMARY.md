---
phase: 20-evidence-based-test-trimming-and-lint-ready-ci-shape-pin
plan: 04
subsystem: test-suite
tags: [suite-05, verification, parity, muex, ci-performance]
requires: [20-01, 20-02, 20-03]
requirements: [SUITE-05]
status: complete
actuals:
  tokens: 45000
  tasks: 3
  commits: 2
plan_head_before: 0bfb1e09f533064d14be58781106689c1f071f77
---

# Phase 20 Plan 04: Verification, parity and publication Summary

Repetition and paired full-suite evidence on both lanes, a parity table whose delta (+41) equals the suite-total change on core and floor, the three Muex floors measured locally (all pass), `20-VERIFICATION.md`, and the Phase 20 section of `.planning/CI-PERFORMANCE.md`. SUITE-05; ADR 0015, ADR 0021, INT-20261206-01, INT-20261109-01.

## Results (tested revision a00fe45)

- G1 repetition: 20 of 20 core (seeds 20601 to 20620), 5 of 5 floor (20701 to 20705), 3 of 3 `+S 1:1` (20621 to 20623); 259 passed each. G2 (`receipt_memo_test.exs`, the only plan 03 file in the group): 5 of 5 core, 2 of 2 floor. The tier-sweep and debugger memo files are unchanged, so they were not part of G2.
- Paired suites (seed 19001, exit 0 on all four): core 395.7 s base-main to 327.3 s p20, 1132 to 1173 tests; floor 355.3 s to 394.2 s, 1148 to 1189 tests. Opposite directions on the two lanes, both outside the 3 to 4 percent spread, with the unedited `TierSweepExclusionsTest` moving +7.0 s and +12.0 s: host load dominates, so no net suite wall win is claimed. Module-level effects: HexPublishTest 55.07 to 24.55 s core and 42.48 to 28.37 s floor; IntentTest 18.84 to 2.19 s and 15.96 to 2.48 s.
- Parity: delta sum +41 (+41 lint controls, +1 equivalence property, -1 merged footer test) equals the suite-total change on both lanes.
- Muex floors, local, one at a time: Markup 100.0 (94 mutants, pass), Redact 100.0 (155, pass), Publish 82.03 (158, pass by 0.03 points). Tokenizer, Cast and URLState `not-run` (weekly lane only). The hosted weekly run of 2026-12-07 aborted at Controls.Cast (48.82 below 80, 52 mutants timed out) and never reached these three; it stays untriaged.
- Final gates on the branch tree: `mix format --check-formatted`, `MIX_ENV=test mix compile --warnings-as-errors`, `mix credo --strict` (no issues) and `mix xref graph --format cycles --label compile-connected --fail-above 0` (no cycles) clean; `bin/lane core test test/planning --warnings-as-errors` 56 passed (1 property, 55 tests), no refresh needed.
- Scope: four test files (`ci_shape_test.exs`, `hex_publish_test.exs`, `receipt_memo_test.exs`, `intent_test.exs`) and `.planning/**`; nothing under `lib/`, `docs/`, `.github/`, `bin/`, `mix.exs`, REQUIREMENTS.md, `.planning/intent/` or PHASE-DELIVERIES.json. `requirements.mark-complete` and `phase complete` were not run.

## Deviations

- The CPU keep-rule exception for C-hex-publish (3-run CPU +28% on a noisy host against interleaved A/B pairs -6.6%) and the footer-merge keep on per-test evidence are recorded in `20-VERIFICATION.md`; the owner accepted the first as kept.
- The base-main revision label in `suite-totals.tsv` reads `fe15efd (test/ only)` because the swap restored only `test/`.
- Nothing merged, released, tagged, published or deployed. The hosted run, head SHA and per-leg durations live in the PR description.

## Post-merge follow-up (not performed here)

SUITE-05 status flip in REQUIREMENTS.md, the Phase 20 delivery receipt in PHASE-DELIVERIES.json and the ROADMAP and STATE completion ride a post-merge docs-only PR (the Phase 19 #149 pattern) that must land before Phase 21 executes.

## Self-Check: PASSED

All evidence TSVs and `20-VERIFICATION.md` exist; the parity delta equals the suite-total change on both lanes; `a00fe45` is an ancestor of HEAD.

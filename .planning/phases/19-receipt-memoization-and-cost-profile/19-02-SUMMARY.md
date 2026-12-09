---
phase: 19-receipt-memoization-and-cost-profile
plan: 02
subsystem: testing
tags: [memoization, receipt-verification, adverse-controls, suite-speed]
requires:
  - phase: 19-01
    provides: before-change receipt cost per call on both lanes
provides:
  - verify_receipt_lines!/1 memoized through Fablebook.Test.Memo (tag, content digest, lock digests)
  - lock_digests!/0 loaded once per VM
  - focused test proving verify-once and that no rejection is ever cached
affects: [19-03, 19-04]
status: complete
actuals:
  tokens: 60000
  tasks: 3
  commits: 1
plan_head_before: 1e4c0e5
plan_head_after: 32b426f
key-files:
  created:
    - test/fablebook/receipt_memo_test.exs
  modified:
    - test/support/installed_otp.ex
    - test/support/sweep_evidence.ex
key-decisions:
  - "Memo key is {:installed_receipt, Memo.digest(lines), lock_digests}; failures raise out of Memo.fetch before any store"
requirements-completed: [SUITE-03]
---

# Phase 19 Plan 02: Receipt memoization Summary

`InstalledOtp.verify_receipt_lines!/1` now verifies each distinct receipt once per VM, and 14 focused tests prove every rejection kind still reaches the real verifier and is never cached.

## Implementation

- `test/support/installed_otp.ex`: the public list clause fetches the lock digests and returns `Memo.fetch({:installed_receipt, Memo.digest(lines), lock_digests}, ...)` around the unchanged private verifier.
- `test/support/sweep_evidence.ex`: `lock_digests!/0` is `Memo.fetch({:lock_digests, @archive_sha}, &load_lock_digests!/0)`; the archive load body moved unchanged into a private function.
- `test/fablebook/receipt_memo_test.exs` (14 tests, all counts match the receipt's own content digest, never the tag alone): verify-once, warm `assert_receipt!`, lock-digest load once (with a vacuity stand-in), key composition, foreign-entry independence, order test (rejected, accepted, rejected, accepted), and seven "altered receipt" tests (wrong lane, wrong lock digest, duplicate beam, missing beam, wrong total, broken link, bad footer) plus a bad-footer test showing the digest alone rejects it (`count_mismatches == []`).
- One cold verification is shared by the whole module through `setup_all`; every bound derives from that measured cold cost.

## Evidence (core, OTP 29)

- Red run before the edit (7 of 14 failed): three calls 423,720,992 reductions against a cold call of 142,374,344; warm `assert_receipt!` 358,953,213 against a bound of 2 x cold; key lookup empty; second rejection after the success not served (hit 137,258,013 reductions, real work); foreign-entry count 0 of 1; lock-digest repeat call over its bound. The missing-beam kind was initially expected as `receipt_links` and observed as `receipt_source_records`; the table was corrected before the green run.
- Green: 14 passed, 0 failures. Cold 142.4M reductions. Planning-time prototype: hit 12.4M, warm `assert_receipt!` 103M.
- Rejection message per kind (reason, not the footer): wrong lane `receipt_lane`; wrong lock digest `receipt_lock_identity`; duplicate beam `receipt_beam_records`; missing beam `receipt_source_records`; wrong total `receipt_metrics`; broken link `receipt_links`; bad footer `receipt_footer`. Every structural alteration re-signs the footer sha256 and its counts, so each is rejected for its own named reason, not by the footer check. Each rejection spent at least half the cold cost.
- Per-test cost (trace run): altered-receipt tests 1.1 to 2.3 s each (11.4 s for seven), order test 4.3 s, warm `assert_receipt!` 4.4 s, remaining tests under 0.5 s. Sum of the 14 tests about 23.8 s, under the 30 s bound. File wall time standalone is 64 to 70 s because it builds the live graph once in `setup_all` (about 40 s); with the graph already memoized in a shared run the setup is shared.
- Net saving: each `assert_receipt!` call previously ran two full verifications (about 285M reductions, about 3 s); after the first, it runs hits only. `assert_receipt!` is called by the two slowest tests in both lanes, which are the receipt acceptance tests (38.5 s and 32.5 s on core, 20.7 s and 19.9 s on floor in plan 01). The new file costs about 24 s of test time, so the net suite saving is for plan 03/04 to measure against the plan 01 baselines; it is not claimed here.

## Mutations (committed implementation 32b426f; none committed; clean tree after each revert)

1. Constant content digest: 16 failures at seed 600534: 12 focused (all altered-receipt kinds, bad footer, order test, key composition, verify-once, foreign-entry), the saved-settings receipt acceptance test, and 3 in `InstalledOtpReceiptTest` (receipts reject missing measurement records, contained generated sources, wrong lanes/duplicates/totals). Revert: `git diff --stat HEAD` and `git status --porcelain --untracked-files=all` both empty.
2. Key without lock digests (`:none`): `the stored key is the tag, the content digest...` failed (1 of 14). Tree clean after revert.
3. Unmemoized verifier: 5 failed (foreign-entry, key composition, verify-once, warm `assert_receipt!`, order test). Tree clean after revert. (Compiled without `--warnings-as-errors` because the Memo alias was unused in the mutant.)
4. Cache the rejection (rescue `InstalledOtp.Error`, store `{:error, error}`): 9 failed, among them all seven altered-receipt tests (`assert stored(altered) == 0` got 1), the order test and key composition. Tree clean after revert.

## Verification

- Task 1 and 2 automated command (core, focused + two contract files, unmodified): exit 0, 53 passed.
- Task 3: format, `MIX_ENV=test mix compile --warnings-as-errors`, `credo --strict` (no issues), `xref` (no cycles) all exit 0. Floor lane (OTP 27) focused + two contract files: exit 0, 53 tests, 0 failures (seed 6372). Five consecutive core runs, all exit 0 and 53 passed, seeds 348699, 592523, 405268, 170491, 46072.
- Scope: committed diff against origin/main touches only the three test files plus `.planning/**`; nothing under `lib`, `docs`, `.github`, `bin`, `mix.exs` or `test/contract`. Tree clean. No `variant`/`variation` in the new file; no tag-wide count.
- Cross-test-order (`tier_sweep_test`, `tier_sweep_exclusions_test`, focused file, `--trace`, seeds 1 to 10): all ten exit 0, 100 passed each. The focused module ran before `InstalledOtpReceiptTest` and `TierSweepExclusionsTest` in all ten seeds. The order with the focused module after those modules was not observed within ten seeds: recorded `not-run`. The deterministic foreign-entry test covers the per-receipt count property either way.

## Deviations from Plan

- Tasks 1 and 2 were committed once (`32b426f`), not once per task: the tracer slice and the lock-digest/adverse-control tests were developed together and the red run was recorded before the implementation edit. No behavior was skipped.
- The expected reason for the missing-beam kind was corrected from `receipt_links` to the observed `receipt_source_records` (the verifier's own reason; not the footer).

## Known Stubs

None.

## Threat Flags

None.

## Self-Check: PASSED

`test/fablebook/receipt_memo_test.exs`, `test/support/installed_otp.ex` and `test/support/sweep_evidence.ex` exist; commit `32b426f` is an ancestor of HEAD; working tree clean.

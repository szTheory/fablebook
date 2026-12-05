---
phase: 15
plan: 03
status: complete
requirements: [CIPATH-01, CIPATH-02]
---

# Plan 15-03 summary: baseline record and delivery

## What shipped

- `.planning/CI-PERFORMANCE.md` gained the "Hosted v0.14 Phase 15 baseline and tier-sweep memoization" section: 11 exact-head samples with run links, minimum, median, maximum and spread for `core` (9:40 / 10:52 / 13:34, timeout 20) and `floor` (10:57 / 11:21 / 14:55, timeout 15), and the verdict that the floor timeout does not have enough headroom (5 s at the maximum). The change itself is Phase 17's `.github` PR.
- PR [#138](https://github.com/szTheory/fablebook/pull/138) merged as `ef5ccd7` on reviewed head `ac0c2366` after exact-head run [47577640215](https://github.com/szTheory/fablebook/actions/runs/47577640215) passed every required check: `core` 8:56, `floor` 8:54, security 0:34, dialyzer 0:32. It changed `test/support/`, `test/test_helper.exs`, `test/fablebook/` and `.planning/` only.
- The closeout PR carried the review fixes, the Nyquist-added controls test, the hosted after sample and the phase receipt.

## Local gates

Core `mix ci`: 1,012 of 1,013 tests and 29 of 29 properties; the one failure is `Fablebook.Contract.TarballTest` on a macOS-only `lib/.DS_Store`, so the hosted run is its receipt. Floor (`bin/lane floor test --warnings-as-errors --include prod_guard`): 1,023 tests, 29 properties, 0 failures, 7 excluded.

## Observations for the Owner

- The hosted after sample is one run against a 2 to 3 minute spread (core about 0.82 and floor about 0.78 of baseline medians); the measured critical-path comparison is Phase 17.
- Two wall-clock tests flaked on hosted runners: `Fablebook.Bundle.RedactTest` (run 47567626195, 3,090,429 µs against 3,000,000) and `Fablebook.CatalogPerformanceTest` (run 47576004588, ratio 16.09). ADR 0015 says gates use deterministic proxies; neither was changed here.
- `assert_receipt!` still spends about 6.6 to 8.7 s per call, mostly in `verify_receipt_lines!`; a further memoization candidate if a later profile shows it.

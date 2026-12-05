---
phase: 15
slug: baseline-and-tier-sweep-memoization
status: SECURED
threats_open: 0
threats_total: 15
asvs_level: 1
verified_at: 2026-12-05
verified_head: ef5ccd7
---

# Phase 15 Security Verification

Scope: test-only memoization (`test/support/memo.ex`, `test/support/debugger_settings.ex`, `test/test_helper.exs`, `test/fablebook/test_memo_test.exs`) plus planning artifacts. Verified against `main` at ef5ccd7 (squash of PR #138, head ac0c236). No file other than this one was written.

## Threat Register

| ID | Category | Disposition | Status | Evidence |
|----|----------|-------------|--------|----------|
| T-15-01 / T-15-04 (T1) | Tampering: label-only or aliasing key masks a negative control | mitigate | CLOSED | `Memo.fingerprint/5` (`test/support/memo.ex:35-38`) hashes lane, graph, evidence minus only `:archive_root`, records and the delegation digest. Call sites key on it (`debugger_settings.ex:1631-1643`, `2034-2041`, `2698-2704`); dispositions add `group`. `delegation_digest/0` (1375-1379) reads the effective delegation file at call time. Every dimension the derivations read (graph, evidence, `records` incl. `:delegation_records`/`:delegation_metadata` fallback to `load_delegation!`) is in the key. Controls bypass: `run_ownership_controls!` calls uncached `ownership!/3` (3326). Focused test `test_memo_test.exs:59-85` asserts a miss for 9 altered dimensions and `:87-99` that only `archive_root` is dropped. Recorded self-check failures: 15-01-SUMMARY (label-only fingerprint fails 2/7), 15-02-SUMMARY (`{:inventory, lane}` key fails 2 of 6 unedited control tests, incl. L#8072, L#8593). No test writes files between memoized calls: `File.write!/cp!/rm!/ln_s!` sites in `tier_sweep_test.exs` (10670, 11025-11085, 11508, 11866, 8995) feed `SweepEvidence.resolve!` / `assert_debugger_audit!`, none of the 6+8+2 `assert_function_dispositions!`/`assert_remainder_inventory!`/`assert_ownership!` call sites (7491-8422, 13298). |
| T-15-02 / T-15-05 (T2) | Repudiation: stored failure passes later | mitigate | CLOSED | `Memo.fetch/2` (10-20) has no rescue/catch; `store/2` runs only after `fun.()` returns, so a raise never reaches the insert. `:ets.whereis` guard in `lookup/1` (40-51) and `store/2` (53-55) fails open to the uncached derivation. Tests: raise twice, then recover (`test_memo_test.exs:101-117`); table absent runs uncached twice and re-raises (119-130). Self-check (b) failed 2/7 (15-01-SUMMARY). |
| T-15-03 | DoS: public table memory | accept | CLOSED | Only results stored (~5.7 MB each, 6 entries measured, 15-02-SUMMARY); graph digested, never stored. Accepted in 15-01-PLAN threat register. |
| T-15-06 | Spoofing: hidden disk inputs | mitigate | CLOSED (residual noted) | Delegation file digest in every key. Installed OTP sources are checked against manifest hashes inside the derivation (`read_exact_source!`, 1604-1612) and are immutable per run. Residual (low): `archive_root` is excluded from the key (needed because it is a fresh temp dir per test); a test that corrupts archive bytes and then calls a memoized entry point with otherwise equal evidence would get a stale hit. No such call site exists today (see T1 evidence). |
| T-15-07 | DoS: hashing/storing the 554 MB graph | mitigate | CLOSED | Streaming per-field digest (`memo.ex:22-31`), one fingerprint per outermost call (fingerprint-taking `*_with` variants), peak RSS measured (2.87-3.00 GB with memo vs 3.53 GB without, 15-02-SUMMARY). Whole-file before peak is recorded `not-run`. |
| T-15-08 | Repudiation: recorded durations | mitigate | CLOSED | `.planning/CI-PERFORMANCE.md` Phase 15 section has 12 `actions/runs/` links and records `not-run` items. Numbers not recomputed here. |
| T-15-09 | Tampering: merge of stale head | mitigate | CLOSED | PR #138 MERGED 2026-12-05T22:43:51Z; all required checks SUCCESS on head ac0c236 (core, floor, dialyzer, security, ci-gate; nightly, ci-health skipped by design). The `--match-head-commit` pin itself is not observable from repo state: `not-run`. |
| T-15-10 (T5) | Information disclosure: PII | mitigate | CLOSED | Grep of added diff lines (18ed5d8..ef5ccd7) and the phase directory: no `/Users/` or `/home/` paths (one hit is the regex literal in the 15-03 acceptance command). Only email-shaped text is the mandated `noreply@anthropic.com` attribution trailer text in PLAN files; not PII. No secrets added. |
| T-15-11 (T6) | Tampering: gate lowered | mitigate | CLOSED | `git diff 18ed5d8 ef5ccd7 -- test`: 0 removed `test "` lines, no added `skip`/`exclude`/`@tag`; `test_helper.exs` diff is only the `Memo.create!` line (exclusion list untouched). Phase 15 PR changed no `test/contract/tier_sweep_test.exs` line. Core 107 passed / 2 excluded before and after (15-02-SUMMARY). |
| T3 | Runtime eval, atoms from input, processes, singletons | mitigate (ADR 0004/0005) | CLOSED | Added code uses only `:ets`, `:crypto`, `:erlang.term_to_binary`. Grep of the diff for `String.to_atom`, `binary_to_atom`, `Code.eval`, `:persistent_term`, `put_env`, `Application.`, `spawn`, `Agent`, `GenServer`, `Task.`, `start_link`: only hit is `:ets.new` in `Memo.create!/0`, a table owned by the test VM, created in `test_helper.exs`. No `lib/**` change, no host process. |
| T4 | Guard/impl scope | mitigate | CLOSED | `git diff --stat 18ed5d8 ef5ccd7 -- test/contract lib .github test/fablebook/tier_sweep_test.exs` is empty; changed files are 4 test files plus `.planning/**`. |
| T7 | ADR 0021 pairing | mitigate | CLOSED | Guard table (`docs/adr/0021*.md:20-27`): `test/contract/**` M/D must not pair with `lib/**`/`.github/**`; `test/planning/**` M/D must not pair with `.planning/intent/**`/REQUIREMENTS. PR changed no `test/contract/**` or `test/planning/**` file; `test/fablebook/test_memo_test.exs` and `test/support/memo.ex` are `A`; the only `.planning/intent` change is an add-only source entry. `ci-gate` green on the PR. |
| T-15-SC (x3) | Supply chain | accept | CLOSED | No `mix.exs`/`mix.lock` change in the diff; no dependency added. |

## Unregistered Flags

None. 15-01 and 15-02 SUMMARY files carry no Threat Flags section.

## Notes

- `threats_open` counts blocking open threats only; none are open.
- Not-run items: whole-file before-peak memory (15-02), `--match-head-commit` pin observation (T-15-09), recomputation of CI-PERFORMANCE durations.

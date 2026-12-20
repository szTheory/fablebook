---
phase: 23-ci-headroom-and-browser-runner
reviewed: 2026-12-19T17:32:10Z
depth: standard
files_reviewed: 6
files_reviewed_list:
  - .github/workflows/ci.yml
  - bin/plt_key
  - bin/run_mutation_floors
  - bin/verify_ci_hosts
  - bin/verify_hex_audit
  - docs/adr/0011-browser-runner.md
findings:
  critical: 0
  warning: 4
  info: 4
  total: 8
  necessity: 1
status: issues_found
---

# Phase 23: Code Review Report

**Reviewed:** 2026-12-19T17:32:10Z
**Depth:** standard
**Files Reviewed:** 6
**Status:** issues_found

## Summary

Reviewed the CI-headroom refactor (four step bodies moved out of `ci.yml` into `bin/` scripts) and the dated ADR 0011 amendment from the browser-runner spike.

The workflow refactor is equivalent to the gates it replaced. I diffed the new `ci.yml` against its parent (`6af9a31`): every job, `uses:` pin, `timeout-minutes`, `needs`, required check, and the `EVENT_BEFORE`/concurrency shape is preserved; only the step bodies moved. The four new scripts pass `shellcheck` and `bash -n`, and the dispatch dry run reproduces the recorded evidence exactly (`core:3` = 7 commands, `floor:3` = 5, the other partitions no-op; unset `MIX_TEST_PARTITION` exits 1 and an unknown lane exits 2). `bin/verify_ci_hosts` correctly keeps `env -u FABLEBOOK_FLOOR` for the floor lane, preserves the old command order, and propagates a failing delegated command through `set -e`.

Two silent-no-op paths in `bin/verify_ci_hosts` are the main correctness risk: the catch-all partition arm treats any unexpected partition as "no host checks", and the dry-run seam is enabled by any non-empty value with no CI guard. The ADR is broadly faithful to the spike ledger (the three in-scope verdicts, versions, commit, and Phase 24 findings match `23-spike-criteria.md` and `23-spike-run.log`), but four statements need correction: a dated digest inspection with no committed receipt, an optional-vs-host-only dependency contradiction, a stale "twelve rows still open" count that includes the dropped criterion 4, and stale Context/Decision text that predates the amendment.

No security vulnerabilities (no injection, unquoted expansions, secrets, or unsafe deserialization) were found. Performance is out of scope for this review.

## Warnings

### WR-01: Silent no-op of the host gates on unexpected partitions

**File:** `bin/verify_ci_hosts:46-48`
**Issue:** The `core:* | floor:*` arm treats every partition other than the hard-coded `2`/`3` as "no host checks" and exits 0. The brand-source and operator-host gates run only when `MIX_TEST_PARTITION` is exactly `3`, and the vanilla-host gate only on exactly `2`. If the core matrix is ever reduced to two legs, the contract test still accepts that shape (`test/contract/ci_shape_test.exs`, `@accepted_shapes` includes "core of two legs"), and both the `core:3` and `floor:3` gates silently disappear. A non-numeric or whitespace-padded value also exits 0: `MIX_TEST_PARTITION=99` and `MIX_TEST_PARTITION=abc` both print "no host checks" and exit 0. The old inline `if: matrix.partition == 3` had the same coupling, but the catch-all now makes a miss look intentional and successful.
**Fix:** Make the no-op arm explicit and route everything else to `usage`, then pin the coupling in a contract test:
```bash
case "$lane:$partition" in
  core:1 | core:4 | floor:1 | floor:2 | floor:4)
    printf 'no host checks for %s partition %s\n' "$lane" "$partition"
    ;;
  core:2) run bin/verify_vanilla_host ;;
  core:3) # existing brand + operator checks
    ;;
  floor:3) # existing floor checks
    ;;
  *) usage ;;
esac
```
Add a contract test that asserts the core/floor matrices contain the partitions the script dispatches on (or that the script's expected partitions are a subset of the matrix).

### WR-02: Dry-run switch is enabled by any non-empty value and has no CI guard

**File:** `bin/verify_ci_hosts:18,23`
**Issue:** `[[ -n "${FABLEBOOK_CI_HOSTS_DRY_RUN:-}" ]]` enables the no-op path for `0` or `false` as well as `1`. Verified: `FABLEBOOK_CI_HOSTS_DRY_RUN=0 MIX_TEST_PARTITION=2 bin/verify_ci_hosts core` prints `+ bin/verify_vanilla_host` and exits 0 without running it. If the variable is ever set at repository/organization level or exported through `$GITHUB_ENV`, every host gate (brand sources, operator host, vanilla host) silently passes while the step reports success. The plan states "hosted CI never sets it", but that is an assumption, not an enforced invariant.
**Fix:** Require exactly `1` and refuse to dry-run in CI:
```bash
dry_run=0
if [[ "${FABLEBOOK_CI_HOSTS_DRY_RUN:-}" == 1 ]]; then
  if [[ "${CI:-}" == true ]]; then
    printf 'refusing FABLEBOOK_CI_HOSTS_DRY_RUN in CI\n' >&2
    exit 2
  fi
  dry_run=1
fi
# in run()/in_operator(): (( dry_run )) || "$@"
```

### WR-03: Dated digest inspection is not backed by committed evidence

**File:** `docs/adr/0011-browser-runner.md:31`
**Issue:** The amendment states "`docker buildx imagetools inspect` on 2026-12-19 reports the manifest-list digest `sha256:2f05f8a734509a7b3f26a912639488ee08f58a7b292d14d62271bcff9038768f`". The only recorded source for that digest in the repository is `23-RESEARCH.md`, dated 2026-12-10; no evidence file or log records a 2026-12-19 inspection. ADR 0010 requires reporting only what a tool or human actually verified, and a dated claim without a receipt is the same failure mode as a check that did not run. The digest value itself is plausible and matches the research.
**Fix:** Either record the `docker buildx imagetools inspect` command and output (date + digest) in the phase evidence and cite it, or drop the new date and cite the 2026-12-10 research value, leaving Phase 24's re-confirmation as the recorded check.

### WR-04: Decision says "optional dev/test dependency"; amendment says host-only

**File:** `docs/adr/0011-browser-runner.md:9,32`
**Issue:** The Decision says "Use phoenix_test_playwright as an optional dev/test dependency, wrapped by `Fablebook.Test.Visual`", while the amendment says "Phase 24 adds the dependency only to `hosts/vanilla/mix.exs` … The root `mix.exs`, `mix.lock`, `mix.floor.lock` and the dependency budget are untouched." If `Fablebook.Test.Visual` is a library module that calls the runner, the library's own dev/test environment has no `phoenix_test_playwright`, so the wrapper cannot be compiled or exercised there; if the wrapper lives host-side, the Decision's "optional dev/test dependency" is misleading. ADR 0018's optional-dependency rule requires a `Code.ensure_loaded?` gateway, but the amendment does not say the wrapper uses one.
**Fix:** State where `Fablebook.Test.Visual` lives and that it gates on `Code.ensure_loaded?(PhoenixTest.Playwright)` (or equivalent), or mark the Decision bullet superseded and describe the host-only placement in one sentence.

## Info

### IN-01: "Twelve rows still open" includes the dropped criterion

**File:** `docs/adr/0011-browser-runner.md:43`
**Issue:** "The other twelve rows are `not-run` and still open." Criterion 4 is `not-run` in the ledger but recorded as dropped by Q9 (line 34 and `23-spike-criteria.md` row 4), so it is not open. Eleven criteria remain open.
**Fix:** "The other eleven criteria remain `not-run` and open; criterion 4 is dropped per Q9."

### IN-02: Stale Context and Decision text contradict the amendment

**File:** `docs/adr/0011-browser-runner.md:6,11`
**Issue:** The Context says "phoenix_test_playwright (0.16.x)" while the amendment pins `== 0.19.0`. The Decision says "The phase-1 spike runs both runners against these criteria" while the spike ran only `phoenix_test_playwright`; the generated `@playwright/test` spec remains the fallback and was not exercised. A reader can conclude the fallback runner was validated.
**Fix:** Mark both statements superseded by the amendment, or update them (`0.19.0`; "the spike ran the primary runner; the fallback remains untested").

### IN-03: "Every minor so far" overstates the evidence

**File:** `docs/adr/0011-browser-runner.md:31`
**Issue:** "Every phoenix_test_playwright minor so far has raised the Playwright floor" — `23-RESEARCH.md` records CHANGELOG evidence for 0.17–0.19 only, and the research itself says "the last three".
**Fix:** "The last three minors (0.17–0.19) each raised the Playwright floor."

### IN-04: Necessity — Hex version check is tautological after the forced install

**File:** `bin/verify_hex_audit:6-8`
**Category:** necessity
**Issue:** `mix local.hex 2.6.0 --force` installs Hex 2.6.0 under `set -e`, so the state the check guards against (Hex < 2.5.1) cannot occur when line 8 runs; the check can only fail if `mix hex.info` reports an unexpected archive. It is an already-defended-elsewhere guard, moved verbatim from the old CI step.
**Fix:** Do not remove it in this refactor PR (the phase requires unchanged gates). If revisited, drop the version check and rely on `mix local.hex 2.6.0 --force`'s exit status, or assert the exact `2.6.0` string once for a clearer failure message.

---

_Reviewed: 2026-12-19T17:32:10Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_

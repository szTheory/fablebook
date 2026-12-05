---
phase: 14-fresh-host-consumer-proof
reviewed: 2026-12-05T00:00:00Z
depth: standard
files_reviewed: 18
files_reviewed_list:
  - .github/workflows/ci.yml
  - bin/smoke_consumer
  - bin/verify_operator_host
  - bin/verify_vanilla_host
  - test/mutation_floor.exs
  - test/fablebook/html/tokenizer_test.exs
  - test/fablebook/install_docs_test.exs
  - README.md
  - usage-rules.md
  - hosts/vanilla/mix.exs
  - hosts/vanilla/lib/vanilla_web/router.ex
  - hosts/vanilla/storybook/book.ex
  - hosts/vanilla/storybook/header.ex
  - hosts/vanilla/storybook/icon.ex
  - hosts/vanilla/config/config.exs
  - hosts/vanilla/config/dev.exs
  - hosts/vanilla/config/test.exs
  - hosts/vanilla/README.md
findings:
  critical: 0
  warning: 3
  info: 3
  total: 6
  necessity: 0
status: issues_found
---

# Phase 14: Code Review Report

**Reviewed:** 2026-12-05
**Depth:** standard
**Files Reviewed:** 18
**Status:** issues_found

## Summary

No blockers. The shell is sound: `set -euo pipefail` is present, every script resolves its own directory, so cwd does not matter, and the temp dir is removed by an EXIT trap. The smoke starts no background processes. The awk wiring fails loudly through its `END` exit code, and a failed `mv` cannot leave a half-edited `mix.exs`. ci.yml is 230 lines, has three-or-fewer workflows, no `paths:`, SHA-pinned actions, and numeric timeouts. There is no `|| true` or `set +e`, no PII or absolute home paths, and no banned vocabulary.

The `CI=""` env in `mutation_floor.exs` is correct. `test_helper.exs`, `ci_shape_test.exs` and `floor_selection_test.exs` all treat `""` the same as unset.

The findings concern evidence strength and honesty of the final report, and the drift test is weaker than its name suggests.

## Warnings

### WR-01: Drift test cannot detect a line moving out of its enclosing block

**File:** `test/fablebook/install_docs_test.exs:106-109`
**Issue:** `subsequence/2` compares trimmed lines as an ordered subsequence of the whole host file. Structural lines such as `end`, `]`, `[` and `def project do` match anywhere later in the file. For example, the README `project` fence is `def project do / [ / compilers: compilers(Mix.env()), / ] / end`. If the host moved `compilers:` into another function after `def project`, the test would still pass, because any later `]` and `end` satisfy the tail. The same applies to the `deps` fence. The test proves "these lines appear in this order", not "this block is quoted faithfully". The mutation test only checks a changed line and a swap on the last README citation, which is the `Header` Story, not a structural one.
**Fix:** Require the matched lines to be a contiguous run, or contiguous after dropping only blank and elided lines. Alternatively, make the README fences contiguous excerpts and use `Enum.chunk_every` containment. Extend the "rejects" test to cover a moved line in the `mix.exs` citation.

### WR-02: `smoke_consumer` ends with "pass" when steps did not run, and `--checksum` can be silently ignored

**File:** `bin/smoke_consumer:18, 52-58, 226-241`
**Issue:** The final line is always `smoke_consumer: pass (...)`, even when the committed host check, the bundle check (hex mode), the mounted render and the installer are all `not-run`. The `not-run` lines are printed earlier, but the verdict line is a flat `pass`. CLAUDE.md's honesty rule says a check that did not run reports `not-run`, never `pass`. Separately, `--checksum` is accepted in `--path` mode and ignored with no message. In hex mode it is optional, so a hex run with no checksum passes without verifying the artifact.
**Fix:** Collect skipped steps in an array, and print `pass (not-run: committed host, bundle, ...)` or a distinct `partial` verdict when it is non-empty. Reject `--checksum` unless the mode is hex, with `usage` or an error. Warn on stdout if hex mode has no checksum.

### WR-03: Blanket 2 s module timeout on property tests that run on every PR

**File:** `test/fablebook/html/tokenizer_test.exs:5`
**Issue:** `@moduletag timeout: 2_000` applies to every test in the module, including the two 100-run properties that call the `lazy_html` oracle (lines 121-132). ExUnit's default is 60 s. The commit message calls this a hosted-nightly fix, but the tag also runs in `mix ci` on PRs, and the floor lane runs the same file. A loaded hosted runner or a cold NIF load could trip 2 s and fail a required gate for a non-defect. Tightening a timeout is also a change to a test gate. No evidence is recorded that 2 s clears the slowest observed property run.
**Fix:** Scope the tight timeout to what it is meant to protect, which is hung mutants. Apply it per test where the work is small, or have `mutation_floor.exs` pass `--timeout` or an env override. If it must stay, record the measured slowest run on both lanes and set it at a multiple of that.

## Info

### IN-01: Icon bundle assertion is nearly vacuous

**File:** `bin/smoke_consumer:130`
**Issue:** `assert_bundle ... icon check "<"` passes for any markup containing `<`, including an error page or a wrong component. It does not prove the check-icon Scenario rendered.
**Fix:** Assert a stable part, for example `hero-check`, which is the class the generated `icon` component emits.

### IN-02: Smoke runs only in `nightly`, so PRs that change wiring or docs are not exercised against a generated host

**File:** `.github/workflows/ci.yml:176`
**Issue:** `bin/smoke_consumer --path .` sits in the nightly job, which is skipped on ordinary PRs. The PR path covers the committed host through `verify_vanilla_host` and the docs drift test. A generator-versus-overlay break, such as the awk anchors against the `phx.new` output, surfaces only at the next nightly or on a release PR. The step also has no `name:`.
**Fix:** Either accept this and record it in the phase notes, or add a name to the step and run the `--path` smoke on `core`. Measure the cost per `.planning/CI-PERFORMANCE.md` first.

### IN-03: Silent exit from the post-wiring sanity checks

**File:** `bin/smoke_consumer:194-196`
**Issue:** `test "$(grep -c ...)" -eq 1` under `set -e` exits non-zero with no message when the wiring is duplicated or missing, unlike every other check in the script, which calls `fail` with a reason.
**Fix:** `[ "$(grep -c ...)" -eq 1 ] || fail "expected exactly one {:fablebook, entry in mix.exs"` and the same for the router lines.

---

_Reviewed: 2026-12-05_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_

---
phase: 27-canon-foundation-and-operator-board
fixed_at: 2026-12-21T02:23:23Z
review_path: /Users/jon/projects/fablebook/.planning/phases/27-canon-foundation-and-operator-board/27-REVIEW.md
iteration: 1
findings_in_scope: 13
fixed: 12
skipped: 1
status: partial
---

# Phase 27: Code Review Fix Report

**Fixed at:** 2026-12-21T02:23:23Z
**Source review:** `.planning/phases/27-canon-foundation-and-operator-board/27-REVIEW.md`
**Iteration:** 1

**Summary:**
- Findings in scope: 13
- Fixed: 12
- Skipped: 1 (IN-06: host guard fixed, contract guard deferred under ADR 0021)

## Fixed Issues

### CR-01: Tilde paths bypass canon-root and provenance path validation

**Files modified:** `lib/fablebook/canon.ex`, `lib/fablebook/catalog.ex`, `lib/fablebook/canon/provenance.ex`, `test/support/fablebook/canon_fixtures.ex`, `test/fablebook/canon/catalog_integration_test.exs`, `test/fablebook/canon/provenance_test.exs`
**Commit:** `456e6d7` (formatting `a245274`, root-boundary hardening `e44efad`)
**Applied fix:** Rejected a leading `~` in `safe_declared_path/1`, `safe_canon_path/1` and `safe_relative/1`. `resolve_root/2` now expands through `expand_under/2`, which asserts the expanded root is under the working directory before it is inspected or returned. `Provenance.verify_file/3` now reads `Path.join([base | Path.split(relative)])`, the exact path `inspect_file/2` validated, instead of re-expanding it. Added a `TildeCanonBook` fixture and tilde cases to the declaration and provenance rejection tests.

### CR-02: Top-level block-list frontmatter raises instead of returning `:canon_invalid`

**Files modified:** `lib/fablebook/canon/frontmatter.ex`, `test/fablebook/canon/frontmatter_test.exs`, `test/support/fablebook/canon_fixtures.ex`, `test/fablebook/canon/catalog_integration_test.exs`
**Commit:** `07224cd`
**Applied fix:** `complete/3` now returns a `:canon_invalid` error with file, line, key, value and fix for non-map data with an empty remainder. Added "a top-level block list" to the rejection table and an integration test proving `Catalog.build/1` surfaces `:canon_invalid` (not `:invalid_scenario`) for a list-shaped document.

### WR-01: Scheme `default` is not validated against the declared schemes

**Files modified:** `lib/fablebook/canon/scheme.ex`, `test/fablebook/canon/scheme_test.exs`, `hosts/operator/test/canon_test.exs`, `bin/verify_canon`
**Commit:** `130927e`
**Applied fix:** `check_default/2` now accepts only `"light"` or `"dark"` and returns `:canon_invalid` with the offending value otherwise. `bin/verify_canon`'s `scheme_check/1` now asserts the default, and the host test pins `canon.scheme.default` to a declared scheme.

### WR-02: Alias tokens bypass `$type` validation and resolved-type checks

**Files modified:** `lib/fablebook/canon/tokens.ex`, `test/fablebook/canon/tokens_test.exs`
**Commit:** `bafe2f0` (refactor `dc6196b`)
**Applied fix:** An alias's declared `type` is validated against `@types` before the alias shortcut, and `resolve_aliases/1` now compares the declared type with the resolved target type, returning `:invalid_token_set` on a mismatch. Added tests for an unknown `$type` on an alias and a color alias to a number token. No alias exists in the real token set, so the stricter check does not change the host canon.

### WR-03: Resolver fail-closed only inspects the brand token directory

**Files modified:** `lib/fablebook/canon/scheme.ex`, `lib/fablebook/canon.ex`, `test/fablebook/canon/catalog_integration_test.exs`
**Commit:** `e8948a5`
**Applied fix:** Added `Scheme.reject_resolvers/1` and call it in `Canon.load/1` over the brand token root, the product token root and the design root before loading tokens or the scheme. Added a test for a `*.resolver.json` under `product/tokens/`.

### WR-04: `product/waivers.json` is excluded from catalog membership digests

**Files modified:** `lib/fablebook/canon.ex`, `test/fablebook/canon/catalog_integration_test.exs`
**Commit:** `0bb5216`
**Applied fix:** `load_waivers/1` now returns the waivers plus `{path, digest}` (or `nil` when absent), and `Canon.load/1` merges that digest into `digests` so a waiver edit changes membership. Extended the membership test to edit `product/waivers.json` and assert the membership value changes.

### WR-05: Board `aria-label` hardcodes the row count

**Files modified:** `hosts/operator/storybook/dispatch_board.ex`, `hosts/operator/test/dispatch_board_test.exs`, `hosts/operator/test/fixtures/manifest/index.json`
**Commit:** `161cec5` (manifest refresh `0cce54d`)
**Applied fix:** The grid label is now `"Dispatch board, #{length(@rows)} #{shipment_noun(length(@rows))}"` with singular/plural handling. Added empty and single-row tests. Regenerated the committed operator manifest because the board source lines shifted (`117`→`124`, `101`→`108`); `mix fablebook.manifest` wrote it.

### IN-01: Contrast check accepts a token set missing one of the eight pairs

**Files modified:** `lib/fablebook/canon/contrast.ex`, `test/fablebook/canon/contrast_test.exs`, `test/fixtures/canon/brand/tokens/acme.tokens.json`, `test/fixtures/canon/provenance.json`
**Commit:** `62ae690` (fixture `58ac19c`, refactor `dc6196b`)
**Applied fix:** `build_report/2` now iterates the eight documented pairs, fails `:canon_invalid` naming the first missing pair, and still rejects unknown pair ids. Updated three contrast tests to use a full eight-pair set. Extended the fixture canon from one pair to all eight (the fixture previously relied on the old lenient behavior) and refreshed its provenance hash.

### IN-02: Token depth cap is off by one; tokens are not depth-checked

**Files modified:** `lib/fablebook/canon/tokens.ex`, `test/fablebook/canon/tokens_test.exs`
**Commit:** `ae3e15f`
**Applied fix:** `token/6` now calls `check_depth/2`, so a token at path depth 33 fails while depth 32 loads. Added the boundary test.

### IN-03: Missing scheme file reports "not a JSON object"

**Files modified:** `lib/fablebook/canon/scheme.ex`, `test/fablebook/canon/scheme_test.exs`
**Commit:** `4d23313`
**Applied fix:** `read/1` matches `{:error, :enoent}` and returns "Scheme file is missing" with the path and an add-the-file fix; JSON decode failures keep the JSON error. Added a missing-file test.

### IN-04: CRLF documents fail on the delimiter check

**Files modified:** `lib/fablebook/canon/frontmatter.ex`, `test/fablebook/canon/frontmatter_test.exs`
**Commit:** `3a0f17d`
**Applied fix:** `split_document/2` and `closing/4` strip a trailing `\r` before matching `---`, so CRLF documents parse. Added a CRLF test.

### IN-05: Token file size cap is checked after the full read

**Files modified:** `lib/fablebook/canon/tokens.ex`
**Commit:** `b964f1b`
**Applied fix:** `read_file/1` now `File.lstat/1`s first and rejects a regular file over 1 MiB before `File.read/1`, mirroring `Canon.read_regular/1`. Non-regular paths and missing files get their own errors.

## Skipped Issues

### IN-06: Dotfiles in the canon/font surfaces fail the allowlist guards on macOS

**File:** `test/contract/canon_source_test.exs:169-173`, `hosts/operator/test/canon_test.exs:169-176`
**Reason:** Partially fixed. The host font-allowlist guard now rejects dotfiles before sorting, so a local `.DS_Store` cannot fail `bin/verify_operator_host`. The contract-test half (`regular_files/1` in `test/contract/canon_source_test.exs`) requires editing a contract test, which ADR 0021 forbids in this fix set. The contract change is deferred to a separate PR: filter dotfiles in `regular_files/1` (or exclude `.DS_Store`) so `mix ci` tolerates Finder-created files.
**Original issue:** `regular_files/1` uses `Path.wildcard(match_dot: true)` and the host font test uses `File.ls!/1`; the allowlists do not include hidden files, so a macOS `.DS_Store` under `hosts/operator/design/` or `fonts/logistify/` fails the contract/host guard.

## Verification

Verification ran in the main checkout (`workflow.use_worktrees` is `false`).

- Focused library tests: `mix test test/fablebook/canon --warnings-as-errors` → **136 passed** (1 property).
- Focused host tests: `MIX_ENV=test mix test test/canon_test.exs test/dispatch_board_test.exs --warnings-as-errors` → **30 passed**.
- `bin/verify_canon --check-canon` → **12/12 passed**.
- `bin/verify_operator_host` → **exit 0** (host suites 56 + 47 passed, production verification passed).
- `mix ci` non-test steps all pass: format check, `deps.unlock --check-unused`, `compile --warnings-as-errors --force`, `credo --strict` (no issues), xref cycles, docs.
- `mix ci` test step: **1461/1462 passed**. The one failure is an `ExUnit.TimeoutError` at the default 60s in `Fablebook.Contract.TierSweepExclusionsTest` ("CN-004 rejects omitted match, caller, source, mode, and carrier evidence"), a heavy OTP-inventory contract test unrelated to these fixes. Run alone with `--timeout 300000` it passes (`Result: 1 passed`), taking **789.8s** on this host; the same full run took 1226s versus 443s earlier in the session, so the failure is host-load-induced. The contract test was not edited (ADR 0021), and no gate was lowered.

---

_Fixed: 2026-12-21T02:23:23Z_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_

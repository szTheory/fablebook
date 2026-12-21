---
phase: 27-canon-foundation-and-operator-board
reviewed: 2026-12-21T03:15:00Z
depth: standard
files_reviewed: 60
files_reviewed_list:
  - lib/fablebook/canon.ex
  - lib/fablebook/canon/frontmatter.ex
  - lib/fablebook/canon/entry.ex
  - lib/fablebook/canon/tokens.ex
  - lib/fablebook/canon/scheme.ex
  - lib/fablebook/canon/contrast.ex
  - lib/fablebook/canon/layers.ex
  - lib/fablebook/canon/provenance.ex
  - lib/fablebook/catalog.ex
  - hosts/operator/storybook/dispatch_board.ex
  - hosts/operator/storybook/operator_book.ex
  - hosts/operator/priv/static/assets/app.css
  - hosts/operator/design/brand/tokens/logistify.tokens.json
  - hosts/operator/design/brand/tokens/scheme.json
  - hosts/operator/design/provenance.json
  - hosts/operator/design/product/waivers.json
  - hosts/operator/design/product/tokens/board.tokens.json
  - hosts/operator/design/brand/twins/logistify.md
  - hosts/operator/design/product/journeys/dispatcher-recovery.md
  - hosts/operator/design/product/rules/orange-not-status.md
  - hosts/operator/design/product/personas/persona-dispatcher.md
  - hosts/operator/design/product/sections/operator-console.md
  - hosts/operator/design/product/jobs/job-dispatcher.md
  - hosts/operator/design/brand/glossary/shipment.md
  - hosts/operator/design/brand/rules/status-words.md
  - hosts/operator/design/brand/tone/console-errors.md
  - hosts/operator/design/brand/voice/voice.md
  - hosts/operator/priv/static/assets/fonts/logistify/Archivo-normal-400-700.woff2
  - hosts/operator/priv/static/assets/fonts/logistify/RedHatMono-normal-400.woff2
  - hosts/operator/priv/static/assets/fonts/logistify/OFL-Archivo.txt
  - hosts/operator/priv/static/assets/fonts/logistify/OFL-RedHatMono.txt
  - bin/verify_canon
  - bin/verify_operator_host
  - bin/verify_operator_host_prod
  - hosts/operator/test/canon_test.exs
  - hosts/operator/test/dispatch_board_test.exs
  - hosts/operator/test/operator_host_test.exs
  - hosts/operator/test/catalog_ui_test.exs
  - hosts/operator/test/catalog_reload_test.exs
  - hosts/operator/test/fixtures/manifest/index.json
  - hosts/operator/test/fixtures/manifest/components.json
  - hosts/operator/test/fixtures/bundles/bulk_reassignment.json
  - test/fablebook/canon/frontmatter_test.exs
  - test/fablebook/canon/entry_test.exs
  - test/fablebook/canon/tokens_test.exs
  - test/fablebook/canon/scheme_test.exs
  - test/fablebook/canon/contrast_test.exs
  - test/fablebook/canon/layers_test.exs
  - test/fablebook/canon/provenance_test.exs
  - test/fablebook/canon/catalog_integration_test.exs
  - test/fablebook/canon/adr_amendments_test.exs
  - test/contract/canon_source_test.exs
  - test/support/fablebook/canon_generators.ex
  - test/support/fablebook/canon_fixtures.ex
  - test/fixtures/canon/brand/glossary/shipment.md
  - test/fixtures/canon/brand/tokens/acme.tokens.json
  - test/fixtures/canon/provenance.json
  - test/fixtures/canon/product/waivers.json
  - docs/adr/0012-canon-format.md
  - docs/adr/0020-host-apps-dogfood.md
findings:
  critical: 0
  warning: 0
  info: 0
  total: 0
  necessity: 0
status: clean
---

# Phase 27: Code Review Report

**Reviewed:** 2026-12-21T03:15:00Z
**Depth:** standard
**Files Reviewed:** 60
**Status:** clean

## Summary

Re-review after the fix iteration (`27-REVIEW-FIX.md`, iteration 1). All 12 in-scope findings were re-verified against the current source and their regression tests; all 12 are resolved. IN-06's contract-test half is explicitly deferred to its own PR under ADR 0021 and is reported below as deferred, not open.

The fixes were re-checked adversarially against the re-review focus:

- **Tilde rejection covers every validator.** `safe_declared_path/1` (`lib/fablebook/canon.ex:125`), `safe_canon_path/1` (`lib/fablebook/catalog.ex:420`) and `safe_relative/1` (`lib/fablebook/canon/provenance.ex:269`) each reject a leading `~`.
- **The validated path is the read path.** `Provenance.verify_file/3` now reads `Path.join([base | Path.split(relative)])` (`provenance.ex:52`), the exact path `inspect_file/2` validates (`provenance.ex:286`). `Canon.resolve_root/2` expands through `expand_under/2` (`canon.ex:111-118`), which asserts the expanded root is under `cwd` before it is inspected or returned; the root-safe prefix keeps the check valid when `cwd` is `/`.
- **The top-level-list error carries all five details.** `complete/3`'s new clause (`frontmatter.ex:316-317`) returns `:canon_invalid` with `file, line, key, value, fix`, and the integration test proves `Catalog.build/1` surfaces `:canon_invalid` (not `:invalid_scenario`) because `normalize_build_result/1` passes `%Error{}` through (`catalog.ex:147`).
- **Alias/type and resolver changes reject the right cases without rejecting valid canon.** The alias `$type` and resolved-type checks (`tokens.ex:95-107, 331-343`) reject an unknown alias `$type` and a color alias to a number token; the real token set has no aliases. `Scheme.reject_resolvers/1` (`scheme.ex:53-66`, called at `canon.ex:38-43`) fails closed on a `*.resolver.json` under the brand token root, the product token root or the design root; the host canon has none.

Verification performed this iteration: `mix test test/fablebook/canon --warnings-as-errors` → **136 passed (1 property)**; `MIX_ENV=test mix test test/canon_test.exs test/dispatch_board_test.exs --warnings-as-errors` in `hosts/operator` → **30 passed** (the host canon loads and the dispatch board renders); `bin/verify_canon --check-canon` → **12/12 passed** (scheme default `"light"`, 8 contrast pairs, provenance files). The necessity rubric (`~/.claude/gsd-core/references/necessity-review.md`) was read; no necessity findings.

## Narrative Findings (AI reviewer)

No open findings. The 12 fixed findings are confirmed resolved in the current source; the remaining IN-06 item is deferred, not open.

## Verification of Prior Findings

| ID | Status | Evidence in current source |
|----|--------|----------------------------|
| CR-01 Tilde path bypass | Fixed | `~` rejected in all three validators; provenance reads the inspected path; `expand_under/2` bounds the root (`canon.ex:111-118,125`; `provenance.ex:52,269`; `catalog.ex:420`). Tests: `catalog_integration_test.exs:166`, `provenance_test.exs:48`. |
| CR-02 Top-level block list crash | Fixed | `complete/3` non-map empty-remainder clause returns `:canon_invalid` with all five details (`frontmatter.ex:316-317`); rejection row `frontmatter_test.exs:47`; integration `catalog_integration_test.exs:64`. |
| WR-01 Scheme `default` unvalidated | Fixed | `check_default/2` accepts only `"light"`/`"dark"` (`scheme.ex:127-144`); `bin/verify_canon` asserts it; host test pins `canon.scheme.default`. |
| WR-02 Alias `$type` bypass | Fixed | `check_declared_type/3` on aliases (`tokens.ex:331-343`) and `check_alias_type/2` on resolution (`tokens.ex:95-107`); tests at `tokens_test.exs:245,258`. |
| WR-03 Resolver only in brand dir | Fixed | `reject_resolvers/1` over brand/product token roots and design root (`scheme.ex:53-66`, `canon.ex:38-43`); product-resolver test `catalog_integration_test.exs:80`. |
| WR-04 Waivers excluded from digests | Fixed | `load_waivers/1` returns `{path, digest}`; `put_waiver_digest/3` merges it (`canon.ex:265-286`); membership test edits `waivers.json` (`catalog_integration_test.exs:119-124`). |
| WR-05 Hardcoded grid label | Fixed | Label computed from `length(@rows)` with singular/plural (`dispatch_board.ex:47-51,101-102`); empty/single tests; manifest regenerated (lines 108/124). |
| IN-01 Contrast pair count | Fixed | `build_pairs/2` iterates the eight documented pairs and errors on a missing one (`contrast.ex:90-119`); fixture now has all eight (`acme.tokens.json`), provenance refreshed. |
| IN-02 Token depth off-by-one | Fixed | `token/6` calls `check_depth/2` (`tokens.ex:260`); boundary test depth 32 ok / 33 fails (`tokens_test.exs:181`). |
| IN-03 Missing scheme file message | Fixed | `read/1` matches `{:error, :enoent}` → "Scheme file is missing" (`scheme.ex:86-91`); `scheme_test.exs:90`. |
| IN-04 CRLF delimiters | Fixed | `split_document/2` and `closing/4` `strip_cr/1` before matching `---` (`frontmatter.ex:43-62`); `frontmatter_test.exs:78`. |
| IN-05 Size cap after read | Fixed | `read_file/1` `File.lstat/1`s and rejects over 1 MiB before `File.read/1` (`tokens.ex:131-173`); `tokens_test.exs:163`. |

## Deferred (not open)

### IN-06: Dotfiles in the contract `regular_files/1` guard (contract half)

**File:** `test/contract/canon_source_test.exs:169-173`
**Status:** Deferred to a separate PR under ADR 0021 ("never edit a contract test in the same PR as the implementation it guards").
**Issue:** The host half is fixed — `hosts/operator/test/canon_test.exs` now rejects dotfiles before sorting, so a local `.DS_Store` cannot fail `bin/verify_operator_host`. The contract half still uses `Path.wildcard(match_dot: true)` without filtering dotfiles, so a Finder-created `.DS_Store` under `hosts/operator/design/` could fail `mix ci` locally.
**Fix (deferred PR):** Filter dotfiles in `regular_files/1` (or exclude `.DS_Store`) so the contract guard tolerates Finder-created files.

---

_Reviewed: 2026-12-21T03:15:00Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_

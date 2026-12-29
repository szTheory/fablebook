---
phase: 27-canon-foundation-and-operator-board
verified: 2026-12-29T23:28:03Z
status: passed
score: 61/61 must-haves verified
tested_revision: 2bc91e7a6dd6bae8f0e4ed48be10069e2b71bed1
covered_files: [".github/workflows/ci.yml", ".planning/phases/27-canon-foundation-and-operator-board/27-01-PLAN.md", ".planning/phases/27-canon-foundation-and-operator-board/27-01-SUMMARY.md", ".planning/phases/27-canon-foundation-and-operator-board/27-02-PLAN.md", ".planning/phases/27-canon-foundation-and-operator-board/27-02-SUMMARY.md", ".planning/phases/27-canon-foundation-and-operator-board/27-03-PLAN.md", ".planning/phases/27-canon-foundation-and-operator-board/27-03-SUMMARY.md", ".planning/phases/27-canon-foundation-and-operator-board/27-04-PLAN.md", ".planning/phases/27-canon-foundation-and-operator-board/27-04-SUMMARY.md", ".planning/phases/27-canon-foundation-and-operator-board/27-05-PLAN.md", ".planning/phases/27-canon-foundation-and-operator-board/27-05-SUMMARY.md", "bin/verify_canon", "bin/verify_e2e", "bin/verify_operator_host", "bin/verify_operator_host_prod", "docs/adr/0012-canon-format.md", "docs/adr/0020-host-apps-dogfood.md", "hosts/operator/design/brand/glossary/assignment.md", "hosts/operator/design/brand/glossary/carrier.md", "hosts/operator/design/brand/glossary/delivered.md", "hosts/operator/design/brand/glossary/delivery-window.md", "hosts/operator/design/brand/glossary/failed.md", "hosts/operator/design/brand/glossary/pallet.md", "hosts/operator/design/brand/glossary/proof-of-delivery.md", "hosts/operator/design/brand/glossary/recipient.md", "hosts/operator/design/brand/glossary/route.md", "hosts/operator/design/brand/glossary/shipment.md", "hosts/operator/design/brand/glossary/shipper.md", "hosts/operator/design/brand/glossary/stop.md", "hosts/operator/design/brand/rules/microcopy-plain.md", "hosts/operator/design/brand/rules/name.md", "hosts/operator/design/brand/rules/orange-not-status.md", "hosts/operator/design/brand/rules/status-words.md", "hosts/operator/design/brand/rules/typemark.md", "hosts/operator/design/brand/tokens/logistify.tokens.json", "hosts/operator/design/brand/tokens/scheme.json", "hosts/operator/design/brand/tone/console-errors.md", "hosts/operator/design/brand/tone/portal-tracking.md", "hosts/operator/design/brand/twins/logistify.md", "hosts/operator/design/brand/voice/voice.md", "hosts/operator/design/product/jobs/job-dispatcher.md", "hosts/operator/design/product/journeys/dispatcher-recovery.md", "hosts/operator/design/product/personas/persona-dispatcher.md", "hosts/operator/design/product/rules/known-source-differences.md", "hosts/operator/design/product/rules/orange-not-status.md", "hosts/operator/design/product/sections/operator-console.md", "hosts/operator/design/product/tokens/board.tokens.json", "hosts/operator/design/product/waivers.json", "hosts/operator/design/provenance.json", "hosts/operator/lib/operator_host/records.ex", "hosts/operator/priv/static/assets/app.css", "hosts/operator/priv/static/assets/fonts/logistify/Archivo-normal-400-700.woff2", "hosts/operator/priv/static/assets/fonts/logistify/OFL-Archivo.txt", "hosts/operator/priv/static/assets/fonts/logistify/OFL-RedHatMono.txt", "hosts/operator/priv/static/assets/fonts/logistify/RedHatMono-normal-400.woff2", "hosts/operator/storybook/dispatch_board.ex", "hosts/operator/storybook/operator_book.ex", "hosts/operator/test/canon_test.exs", "hosts/operator/test/catalog_reload_test.exs", "hosts/operator/test/catalog_ui_test.exs", "hosts/operator/test/dispatch_board_test.exs", "hosts/operator/test/fixtures/bundles/bulk_reassignment.json", "hosts/operator/test/fixtures/manifest/components.json", "hosts/operator/test/fixtures/manifest/index.json", "hosts/operator/test/operator_browser_test.exs", "hosts/operator/test/operator_host_test.exs", "lib/fablebook/canon.ex", "lib/fablebook/canon/contrast.ex", "lib/fablebook/canon/entry.ex", "lib/fablebook/canon/frontmatter.ex", "lib/fablebook/canon/layers.ex", "lib/fablebook/canon/provenance.ex", "lib/fablebook/canon/scheme.ex", "lib/fablebook/canon/tokens.ex", "lib/fablebook/catalog.ex", "test/contract/canon_source_test.exs", "test/fablebook/canon/adr_amendments_test.exs", "test/fablebook/canon/catalog_integration_test.exs", "test/fablebook/canon/contrast_test.exs", "test/fablebook/canon/entry_test.exs", "test/fablebook/canon/frontmatter_test.exs", "test/fablebook/canon/layers_test.exs", "test/fablebook/canon/provenance_test.exs", "test/fablebook/canon/scheme_test.exs", "test/fablebook/canon/tokens_test.exs", "test/fixtures/canon/brand/glossary/delivered.md", "test/fixtures/canon/brand/glossary/shipment.md", "test/fixtures/canon/brand/rules/orange-not-status.md", "test/fixtures/canon/brand/tokens/acme.tokens.json", "test/fixtures/canon/brand/tokens/scheme.json", "test/fixtures/canon/brand/tone/console.md", "test/fixtures/canon/brand/twins/acme.md", "test/fixtures/canon/brand/voice/voice.md", "test/fixtures/canon/product/jobs/job-dispatcher.md", "test/fixtures/canon/product/personas/persona-dispatcher.md", "test/fixtures/canon/product/rules/orange-not-status.md", "test/fixtures/canon/product/sections/operator-console.md", "test/fixtures/canon/product/tokens/board.tokens.json", "test/fixtures/canon/product/waivers.json", "test/fixtures/canon/provenance.json", "test/fixtures/canon/tokens/logistify.tokens.json", "test/fixtures/canon/tokens/scheme.json", "test/fixtures/canon/tokens/synthetic-cycle.tokens.json", "test/fixtures/canon/tokens/synthetic.tokens.json", "test/fixtures/canon/tokens/tracer.tokens.json", "test/support/fablebook/canon_fixtures.ex", "test/support/fablebook/canon_generators.ex"]
covered_digest: "v5:sha256:ea452104073c43e38fdd79099f1fa4dd0a9a6467798616e1efb69b01319c21aa"
behavior_unverified: 0
overrides_applied: 0
decision_coverage:
  honored: null
  total: null
  not_honored: []
re_verification:
  previous_status: passed
  previous_score: 60/61
  gaps_closed:
    - "The board renders without page overflow at the Canvas width (was present and behavior-unverified; now proven in a browser)"
  gaps_remaining: []
  regressions: []
---

# Phase 27: Canon foundation and operator board Verification Report

**Phase Goal:** The Logistify canon loads through Fablebook's own parser, token profile and scheme/role manifest as a brand canon layered under a product canon, and the operator dispatch board renders its happy state in the UI catalog as a real host-owned Screen.
**Verified:** 2026-12-29T23:28:03Z
**Status:** passed
**Re-verification:** Yes. The previous report was stale: later phases (31, 34, 35) and owner direction moved guarded files.
**Tested revision:** `2bc91e7a6dd6bae8f0e4ed48be10069e2b71bed1` (main). Its tree `3902449ef6e1c5c1facd17bd416c3a9bf054e553` is identical to PR #197's head `20613e9cde2acd4cbf411f552a5d5438040fd194`.

## Goal Achievement

The goal holds. Where later owner direction changed a truth, the row states the current form and names the record; "Changed by Later Direction" lists the original wording's fate. "Hosted" means the runs under "Hosted Receipt".

### Observable Truths

#### Plan 01: strict frontmatter parser and entry model

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | A canon entry of each of the nine kinds loads from one Markdown file through `Frontmatter.parse/2` and `Entry.from_frontmatter/2` | ✓ VERIFIED | `entry_test.exs`, hosted root lanes |
| 2 | A malformed file returns `:canon_invalid` naming file, line, key, value and a fix | ✓ VERIFIED | `frontmatter_test.exs`, `catalog_integration_test.exs`, hosted |
| 3 | The parser rejects anchors, aliases, tags, block scalars, directives, flow maps, unquoted dates, YAML 1.1 booleans, duplicate keys, 3-space indentation and every cap; never creates an atom | ✓ VERIFIED | `frontmatter.ex` unchanged; grep for `to_atom` in `lib/fablebook/canon*` finds nothing (this pass) |
| 4 | Empty frontmatter or a missing required field fails naming it | ✓ VERIFIED | `entry_test.exs`, hosted |
| 5 | A duplicate id within one layer fails naming the id and file | ✓ VERIFIED | `Entry.validate_set/1`, `entry_test.exs` |
| 6 | `Entry.sort/1` orders by kind then id, stable under shuffling | ✓ VERIFIED | `entry_test.exs` |
| 7 | The parser module is at most 500 non-comment, non-blank lines | ✓ VERIFIED | 401 lines (this pass) |
| 8 | No YAML library in the dependency closure or referenced by the parser | ✓ VERIFIED | grep of `mix.lock` and `mix.floor.lock` finds none (this pass) |

#### Plan 02: DTCG token profile, scheme manifest and contrast

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 9 | DTCG tokens load read-only with the documented members and types | ✓ VERIFIED | `tokens.ex` unchanged; `tokens_test.exs`, hosted |
| 10 | Color objects and string colors normalize to one shape | ✓ VERIFIED | `tokens_test.exs` |
| 11 | srgb `hex` matches components within 1/255; contrast ratios match within 0.05 | ✓ VERIFIED | `tokens_test.exs`, `contrast_test.exs` |
| 12 | Out-of-range or over-cap input fails `:invalid_token_set` | ✓ VERIFIED | `tokens_test.exs` |
| 13 | `$extensions` survive structurally and as canonical bytes | ✓ VERIFIED | `tokens_test.exs` |
| 14 | Aliases resolve with cycle detection and a 16-link cap | ✓ VERIFIED | `tokens_test.exs` |
| 15 | Numeric contrast values only at `color.contrast-pairs.<pair>.<scheme>` | ✓ VERIFIED | `tokens_test.exs` |
| 16 | `fablebook-scheme/v1` declares default, both schemes and role maps; every role resolves | ✓ VERIFIED | `verify_canon --check-canon`: 6 groups, 31 roles per scheme (this pass) |
| 17 | A `*.resolver.json` in a token root fails closed | ✓ VERIFIED | `scheme.ex` unchanged; `scheme_test.exs` |
| 18 | The eight declared pairs recompute to their minimums | ✓ VERIFIED | 8 pairs pass (this pass) |

#### Plan 03: layering, provenance, Catalog and host canon

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 19 | A Book declaring `canon:` builds a Catalog with the resolved canon; without it `canon: nil` | ✓ VERIFIED | `catalog_integration_test.exs`, hosted |
| 20 | Product wins on same id or token path; overrides require waivers; no deletion | ✓ VERIFIED | `layers.ex` unchanged; `layers_test.exs` |
| 21 | `Canon.load/1` is the only filesystem entry point; no cache path or write call | ✓ VERIFIED | grep for `File.write`, `File.mkdir`, `:persistent_term`, `Code.eval` finds nothing (this pass) |
| 22 | A malformed canon file surfaces `:canon_invalid` through `Catalog.build/1` | ✓ VERIFIED | `catalog_integration_test.exs` |
| 23 | `Catalog.membership/1` includes canon content digests | ✓ VERIFIED | `catalog_integration_test.exs` |
| 24 | `Catalog.stop_metadata/3` keeps exactly five keys on success | ✓ VERIFIED | `catalog.ex` function unchanged (this pass) |
| 25 | Traversal, absolute, NUL and symlink paths are rejected | ✓ VERIFIED | `catalog_integration_test.exs`, `provenance_test.exs` |
| 26 | Concurrent `Canon.load/1` calls return equal structs | ✓ VERIFIED | `catalog_integration_test.exs` |
| 27 | The resolved canon is identical under shuffled directory enumeration | ✓ VERIFIED | `catalog_integration_test.exs` |
| 28 | The brand canon carries terms, voice, tone, rules, Twin and tokens with `assumed` status, the four font and license files, and the notice | ✓ VERIFIED | 21 brand entries `assumed`; product entries are now 11 `confirmed` (INT-20261228-01) |
| 29 | Every required brand entry exists with a body; a missing required file fails the build | ✓ VERIFIED | `canon_test.exs`, hosted |
| 30 | German and French Twin samples are valid UTF-8 and round-trip | ✓ VERIFIED | `canon_test.exs` |
| 31 | The product canon declares `persona-dispatcher`, `job-dispatcher`, the console Section and the five-step recovery Journey | ✓ VERIFIED | Section title is now `Dispatcher console` (INT-20261224-05, carried through Phase 31) |
| 32 | The product `typography.heading` override has a matching waiver and resolves | ✓ VERIFIED | `waivers.json`; `--check-canon` (this pass) |

#### Plan 04: operator dispatch board

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 33 | The UI catalog shows `dispatch_board/dispatch_board` as the first Canvas through the host pipeline | ✓ VERIFIED | `dispatch_board_test.exs`; compiled ID pin, hosted |
| 34 | Five source rows in order, exactly two selected | ✓ VERIFIED | `dispatch_board_test.exs`; window and weight now formatted from the records by `OperatorHost.Records` |
| 35 | Every row has all six fields; every rail item has a label | ✓ VERIFIED | `dispatch_board_test.exs` |
| 36 | `minmax(0, 1fr)` tracks, `min-width: 0`, nowrap with ellipsis, wrapping filters, narrow four-column table | ✓ VERIFIED | `dispatch_board_test.exs` asserts both track strings |
| 37 | Five rows, four rail items, the only count copy is `2 selected` | ✓ VERIFIED | `dispatch_board_test.exs` |
| 38 | Fixed short title and filter labels; bulk bar wraps | ✓ VERIFIED | `dispatch_board_test.exs` |
| 39 | Light scheme and `case-console-board` on the root; `Logistify`, `J. Okafor`, `Reassign`, `Retry`, `Export` | ✓ VERIFIED | `dispatch_board_test.exs`. The attribute is authored; the workbench appearance picker decides what is painted (INT-20261223-11) |
| 40 | `/cases/0` citation on the data and `data-source-ref` on the root | ✓ VERIFIED | `dispatch_board_test.exs` |
| 41 | The board uses the canon space and radius roles | ✓ VERIFIED | `dispatch_board_test.exs` |
| 42 | The fictional-name notice is stated to a reader and the board carries no purpose-written footer | ✓ VERIFIED (changed) | The footer was removed under INT-20261223-10. The notice stays in the Book description, `provenance.json`, the Twin and the Design system view; tests refute the footer and assert the notice |
| 43 | 32px rows, 13px text, 12px labels, mono ids never wrap, tabular weights | ✓ VERIFIED | `dispatch_board_test.exs`; 32px and 13px also measured in the browser |
| 44 | No inline style, binding or handler; no chrome property or Signal hex; buttons inert | ✓ VERIFIED | `dispatch_board_test.exs` |
| 45 | A hostile shipment label injects no markup | ✓ VERIFIED | `dispatch_board_test.exs` |
| 46 | Board CSS follows `.operator-preview`; two Logistify `@font-face` rules | ✓ VERIFIED | `app.css`; font test |
| 47 | The `DispatcherRecovery` Scenarios render through `operator_content/1` and their recorded bundles are current | ✓ VERIFIED (changed) | No longer unchanged: they now show real product facts and status tones (INT-20261223-10); the older source example keeps both actions (INT-20261224-22). Goldens regenerated; hosted bundle tests green |
| 48 | The reload position pin and manifest fixtures match the current Book | ✓ VERIFIED | Pin is now 49; manifest currency asserted by `bundle_test.exs` |
| 49 | Empty is its own Scenario; the happy board renders no empty markup | ✓ VERIFIED | `dispatch_board_test.exs` |
| 50 | Loading is its own Scenario; no skeleton on the happy board | ✓ VERIFIED | `dispatch_board_test.exs` |
| 51 | Error is its own Scenario; no error block on the happy board | ✓ VERIFIED | `dispatch_board_test.exs` |
| 52 | The board renders without page overflow at the Canvas width | ✓ VERIFIED | `operator_browser_test.exs` "the operator board keeps its geometry inside the canvas iframe" asserts board and document `scrollWidth <= clientWidth`; hosted `e2e`, 29 passed |

#### Plan 05: ADRs, `bin/verify_canon` and durable guard

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 53 | ADR 0012 records separate journey files and the token profile | ✓ VERIFIED | ADR unchanged since the previous pass |
| 54 | ADR 0012 records the scheme manifest, resolver fail-closed, the waived override and cache-free resolution | ✓ VERIFIED | ADR unchanged |
| 55 | ADR 0020 records the bounded topology, later split and cross-Book limitation | ✓ VERIFIED | ADR unchanged |
| 56 | The amendments are text-only and remove nothing | ✓ VERIFIED | `adr_amendments_test.exs`, hosted |
| 57 | `verify_canon --check-canon` validates entries, tokens, scheme, contrast and provenance | ✓ VERIFIED | 19/19 (this pass and hosted `lint`) |
| 58 | `--check-source` reads the pinned cache only at the pinned commit and never reports an unrun check as pass | ✓ VERIFIED | 5/5 (this pass, cache present) |
| 59 | `--self-test` proves the error renderer and labels | ✓ VERIFIED | 6/6 (this pass) |
| 60 | The durable contract guard asserts provenance, bytes, fonts, allowlist, notice, loader purity, cap and hygiene | ✓ VERIFIED | `canon_source_test.exs` unchanged; hosted root lanes |
| 61 | The contract test landed as its own commit | ✓ VERIFIED | `ef2bccd` names only that file (this pass) |

**Score:** 61/61 truths verified (0 present, behavior-unverified)

### Roadmap Success Criteria

| SC | Statement | Status |
|----|-----------|--------|
| 1 | Strict frontmatter subset for each kind, property-tested, no YAML, hostile pass | ✓ VERIFIED (truths 1-8) |
| 2 | DTCG tokens, scheme manifest, `$extensions`, source never written, eight pairs | ✓ VERIFIED (truths 9-18) |
| 3 | Product canon layered over brand, on the Catalog, waivers, provenance without `.cache/` | ✓ VERIFIED (truths 19-32) |
| 4 | ADR 0020 and ADR 0012 records | ✓ VERIFIED (truths 53-56) |
| 5 | Brand canon content, statuses, two OFL fonts, no logo, photo or sound, the notice | ✓ VERIFIED (truths 28-30) |
| 6 | Board happy state with source copy, geometry and no page overflow | ✓ VERIFIED (truths 33-52) |

Criterion 6 is about the Canvas width. Narrower is outside it: the board declares no phone viewport, and `OPEN-QUESTIONS.md` Q51 records 68px of sideways scroll inside its Design system plate at a 320px page, left for the owner to confirm.

### Changed by Later Direction

| Truth | Original wording no longer true | Record |
|-------|---------------------------------|--------|
| 28 | No product entry is `confirmed` | INT-20261228-01 (delegated confirmation; its visual review stays partial) |
| 31 | Section titled `Operator console` | INT-20261224-05 (asked as a question there; carried through Phase 31) |
| 42 | Notice footer on the board | INT-20261223-10 (no purpose-written text on a rendered screen). No record names the notice itself; `driver_app.ex` difference 16 says the owner removed it |
| 47 | Legacy Scenarios render unchanged | INT-20261223-10, INT-20261224-22 |
| 48 | Position pin 35 | Mechanical: later additions to `operator_book.ex` |

### Required Artifacts, Key Links and Data Flow

| Item | Status | Details |
|------|--------|---------|
| `lib/fablebook/canon.ex` and `canon/{frontmatter,entry,tokens,scheme,contrast,layers,provenance}.ex` | ✓ VERIFIED | Present and used; `entry.ex` gained `key_lines` and duplicate Section title rejection |
| `dispatch_board.ex`, `operator_book.ex`, `app.css`, the four font files, `bin/verify_canon`, both ADRs, `canon_source_test.exs` | ✓ VERIFIED | Present and wired |
| Catalog to canon loader, Book `canon:` and component subject, board classes to CSS, `@font-face` to woff2, compiled ID pin | ✓ WIRED | Exercised by the hosted suites and production verification |
| Board `@rows`, canon tokens, scheme, contrast and provenance | ✓ FLOWING | Source records and pinned canon files |
| `test/fixtures/canon/product/journeys/dispatcher-recovery.md` | removed | Retired in Phase 31; fixtures now write the Journey to a temporary canon root. No truth depended on the file |

`verify.artifacts` reports "Missing export" for several modules in plans 01-04. The functions exist (checked by `def` in each file); the export check does not match this syntax.

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Warnings-free compile | `MIX_ENV=test mix compile --warnings-as-errors` | exit 0 | ✓ PASS |
| Canon check | `bin/verify_canon --check-canon` | 19/19 | ✓ PASS |
| Source check | `bin/verify_canon --check-source` | 5/5 | ✓ PASS |
| Self-test | `bin/verify_canon --self-test` | 6/6 | ✓ PASS |
| Root, host and browser suites | hosted | see below | ✓ PASS (hosted, identical tree) |

Host suites and dialyzer were not rerun locally (machine load above 100); the hosted runs cover the identical tree.

### Hosted Receipt

| Run | Head | Event | Conclusion |
|-----|------|-------|------------|
| [52633862610](https://github.com/szTheory/fablebook/actions/runs/52633862610) | `20613e9cde2acd4cbf411f552a5d5438040fd194` (PR #197) | `pull_request` | success: `lint`, `core` 1-4, `floor` 1-4, `dialyzer`, `security`, `e2e`, `ci-gate` |
| [52634766798](https://github.com/szTheory/fablebook/actions/runs/52634766798) | `2bc91e7a6dd6bae8f0e4ed48be10069e2b71bed1` (main) | `push` | success, same required jobs |

Log totals from run 52633862610: core partitions 304, 250, 678 and 353 passed; operator host in `core (3)` 70, 29 (ratchet) and 150 passed plus production verification; `e2e` vanilla 11 and operator host 29 passed.

### Requirements Coverage

| Requirement | Status | Evidence |
|-------------|--------|----------|
| CANONCORE-01 | ✓ SATISFIED | Truths 1-8 |
| CANONCORE-02 | ✓ SATISFIED | Truths 9-18 |
| CANONCORE-03 | ✓ SATISFIED | Truths 19-32, 57-61 |
| CANONCORE-06 | ✓ SATISFIED | Truths 53-56 |
| LOGCANON-01 | ✓ SATISFIED | Truths 28-32; the notice is preserved |
| SHOWCASE-01 | ✓ SATISFIED | Truths 33-52, including overflow |

### Anti-Patterns Found

| File | Pattern | Severity | Impact |
|------|---------|----------|--------|
| `test/contract/canon_source_test.exs` | `regular_files/1` does not filter dotfiles | Info (deferred, unchanged) | A local `.DS_Store` could fail `mix ci` |
| `test/support/fablebook/canon_generators.ex` | Intermittent `StreamData.TooManyDuplicatesError` | Info (documented, unchanged) | Possible flake; not seen in the hosted runs |

No `TBD`, `FIXME` or `XXX` markers and no skipped tests in the scanned source and test trees.

### Human Verification Required

None. The owner visual review belongs to Phase 31 (EVID-02).

### Gaps Summary

No gaps. The one item left open before, board overflow at the Canvas width, is now proven in a browser.

---

_Verified: 2026-12-29T23:28:03Z_
_Verifier: Claude (gsd-verifier)_

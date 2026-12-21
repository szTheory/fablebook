---
phase: 27-canon-foundation-and-operator-board
verified: 2026-12-21T03:32:34Z
status: passed
score: 60/61 must-haves verified
tested_revision: 3a886ece55b08bb7dfa0e5bd0f21989e774b26cc
covered_files: [".planning/phases/27-canon-foundation-and-operator-board/27-01-PLAN.md", ".planning/phases/27-canon-foundation-and-operator-board/27-01-SUMMARY.md", ".planning/phases/27-canon-foundation-and-operator-board/27-02-PLAN.md", ".planning/phases/27-canon-foundation-and-operator-board/27-02-SUMMARY.md", ".planning/phases/27-canon-foundation-and-operator-board/27-03-PLAN.md", ".planning/phases/27-canon-foundation-and-operator-board/27-03-SUMMARY.md", ".planning/phases/27-canon-foundation-and-operator-board/27-04-PLAN.md", ".planning/phases/27-canon-foundation-and-operator-board/27-04-SUMMARY.md", ".planning/phases/27-canon-foundation-and-operator-board/27-05-PLAN.md", ".planning/phases/27-canon-foundation-and-operator-board/27-05-SUMMARY.md", "bin/verify_canon", "bin/verify_operator_host", "bin/verify_operator_host_prod", "docs/adr/0012-canon-format.md", "docs/adr/0020-host-apps-dogfood.md", "hosts/operator/design/brand/glossary/assignment.md", "hosts/operator/design/brand/glossary/carrier.md", "hosts/operator/design/brand/glossary/delivered.md", "hosts/operator/design/brand/glossary/delivery-window.md", "hosts/operator/design/brand/glossary/failed.md", "hosts/operator/design/brand/glossary/pallet.md", "hosts/operator/design/brand/glossary/proof-of-delivery.md", "hosts/operator/design/brand/glossary/recipient.md", "hosts/operator/design/brand/glossary/route.md", "hosts/operator/design/brand/glossary/shipment.md", "hosts/operator/design/brand/glossary/shipper.md", "hosts/operator/design/brand/glossary/stop.md", "hosts/operator/design/brand/rules/microcopy-plain.md", "hosts/operator/design/brand/rules/name.md", "hosts/operator/design/brand/rules/orange-not-status.md", "hosts/operator/design/brand/rules/status-words.md", "hosts/operator/design/brand/rules/typemark.md", "hosts/operator/design/brand/tokens/logistify.tokens.json", "hosts/operator/design/brand/tokens/scheme.json", "hosts/operator/design/brand/tone/console-errors.md", "hosts/operator/design/brand/tone/portal-tracking.md", "hosts/operator/design/brand/twins/logistify.md", "hosts/operator/design/brand/voice/voice.md", "hosts/operator/design/product/jobs/job-dispatcher.md", "hosts/operator/design/product/journeys/dispatcher-recovery.md", "hosts/operator/design/product/personas/persona-dispatcher.md", "hosts/operator/design/product/rules/orange-not-status.md", "hosts/operator/design/product/sections/operator-console.md", "hosts/operator/design/product/tokens/board.tokens.json", "hosts/operator/design/product/waivers.json", "hosts/operator/design/provenance.json", "hosts/operator/priv/static/assets/app.css", "hosts/operator/priv/static/assets/fonts/logistify/Archivo-normal-400-700.woff2", "hosts/operator/priv/static/assets/fonts/logistify/OFL-Archivo.txt", "hosts/operator/priv/static/assets/fonts/logistify/OFL-RedHatMono.txt", "hosts/operator/priv/static/assets/fonts/logistify/RedHatMono-normal-400.woff2", "hosts/operator/storybook/dispatch_board.ex", "hosts/operator/storybook/operator_book.ex", "hosts/operator/test/canon_test.exs", "hosts/operator/test/catalog_reload_test.exs", "hosts/operator/test/catalog_ui_test.exs", "hosts/operator/test/dispatch_board_test.exs", "hosts/operator/test/fixtures/bundles/bulk_reassignment.json", "hosts/operator/test/fixtures/manifest/components.json", "hosts/operator/test/fixtures/manifest/index.json", "hosts/operator/test/operator_host_test.exs", "lib/fablebook/canon.ex", "lib/fablebook/canon/contrast.ex", "lib/fablebook/canon/entry.ex", "lib/fablebook/canon/frontmatter.ex", "lib/fablebook/canon/layers.ex", "lib/fablebook/canon/provenance.ex", "lib/fablebook/canon/scheme.ex", "lib/fablebook/canon/tokens.ex", "lib/fablebook/catalog.ex", "test/contract/canon_source_test.exs", "test/fablebook/canon/adr_amendments_test.exs", "test/fablebook/canon/catalog_integration_test.exs", "test/fablebook/canon/contrast_test.exs", "test/fablebook/canon/entry_test.exs", "test/fablebook/canon/frontmatter_test.exs", "test/fablebook/canon/layers_test.exs", "test/fablebook/canon/provenance_test.exs", "test/fablebook/canon/scheme_test.exs", "test/fablebook/canon/tokens_test.exs", "test/fixtures/canon/brand/glossary/delivered.md", "test/fixtures/canon/brand/glossary/shipment.md", "test/fixtures/canon/brand/rules/orange-not-status.md", "test/fixtures/canon/brand/tokens/acme.tokens.json", "test/fixtures/canon/brand/tokens/scheme.json", "test/fixtures/canon/brand/tone/console.md", "test/fixtures/canon/brand/twins/acme.md", "test/fixtures/canon/brand/voice/voice.md", "test/fixtures/canon/product/jobs/job-dispatcher.md", "test/fixtures/canon/product/journeys/dispatcher-recovery.md", "test/fixtures/canon/product/personas/persona-dispatcher.md", "test/fixtures/canon/product/rules/orange-not-status.md", "test/fixtures/canon/product/sections/operator-console.md", "test/fixtures/canon/product/tokens/board.tokens.json", "test/fixtures/canon/product/waivers.json", "test/fixtures/canon/provenance.json", "test/fixtures/canon/tokens/logistify.tokens.json", "test/fixtures/canon/tokens/scheme.json", "test/fixtures/canon/tokens/synthetic-cycle.tokens.json", "test/fixtures/canon/tokens/synthetic.tokens.json", "test/fixtures/canon/tokens/tracer.tokens.json", "test/support/fablebook/canon_fixtures.ex", "test/support/fablebook/canon_generators.ex"]
covered_digest: "v4:sha256:268caedc199aa0262b5ab93228491671a761cde94193f3f45a6ca6727727b7fc"
behavior_unverified: 1
overrides_applied: 0
decision_coverage:
  honored: null
  total: null
  not_honored: []
re_verification:
  previous_status: passed
  previous_score: 60/61
  gaps_closed: []
  gaps_remaining: []
  regressions: []
deferred:
  - truth: "The board renders without page overflow at the Canvas width"
    addressed_in: "Phase 29"
    evidence: "Phase 29 goal: 'Foundations, cheap checks and operator browser harness — Present the canon in Foundations, run the cheap canon checks in the existing lanes, and put the operator-host browser harness in place.' Phase 31 also proves the showcase in a browser."
behavior_unverified_items:
  - truth: "The board renders without page overflow at the Canvas width"
    test: "Open the operator dispatch board Canvas in a browser at the Canvas width and measure documentElement.scrollWidth <= clientWidth."
    expected: "scrollWidth is less than or equal to clientWidth; the narrow four-column table and wrapping filters keep the board inside the Canvas."
    why_human: "No operator-host browser harness exists until Phase 29, so the measurement was not-run. The structural invariants (minmax(0, 1fr) tracks, min-width: 0, nowrap with ellipsis, container queries at 900px and 560px) are present and asserted, but they are necessary rather than sufficient for runtime overflow. Per .planning/VERIFICATION.md item 6 and the phase policy, this is recorded as not-run with the Phase 29 harness as owner, not as an open human item and not as a pass."
---

# Phase 27: Canon foundation and operator board Verification Report

**Phase Goal:** The Logistify canon loads through Fablebook's own parser, token profile and scheme/role manifest as a brand canon layered under a product canon, and the operator dispatch board renders its happy state in the UI catalog as a real host-owned Screen.
**Verified:** 2026-12-21T03:32:34Z
**Status:** passed
**Re-verification:** Yes — refresh after the dialyzer cleanup at `3a886ec`
**Tested revision:** `3a886ece55b08bb7dfa0e5bd0f21989e774b26cc` (branch `phase-27-canon-foundation-and-operator-board`)

## Goal Achievement

### Observable Truths

#### Plan 01 — strict frontmatter parser and entry model (CANONCORE-01)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | A canon entry of each of the nine kinds loads from one Markdown file through `Frontmatter.parse/2` and `Entry.from_frontmatter/2` | ✓ VERIFIED | `test/fablebook/canon/entry_test.exs` one case per kind; 136 root canon tests pass at `3a886ec` |
| 2 | A malformed file returns `%Fablebook.Error{type: :canon_invalid}` naming file, line, key, value and a nonempty fix | ✓ VERIFIED | `frontmatter_test.exs` rejection table; `catalog_integration_test.exs:45-63` asserts all five details through `Catalog.build/1` |
| 3 | The parser rejects anchors, aliases, tags, block scalars, directives, flow maps, unquoted dates, YAML 1.1 booleans, duplicate keys, 3-space indentation and every cap; never creates an atom | ✓ VERIFIED | Rejection labels present for all constructs; `frontmatter_test.exs:200-205` refutes `to_atom`/YAML; grep finds no atom call in `lib/fablebook/canon/**` |
| 4 | Empty frontmatter or a missing required field fails naming kind, id, status, owner or reviewed | ✓ VERIFIED | `entry_test.exs` per-field cases; `Entry.from_frontmatter/2` names each field |
| 5 | A duplicate id within one layer fails `:canon_invalid` naming the id and file | ✓ VERIFIED | `Entry.validate_set/1` duplicate clause; `entry_test.exs` duplicate set |
| 6 | `Entry.sort/1` orders by declared kind order then id, stable under shuffling | ✓ VERIFIED | `entry_test.exs` 120-permutation shuffle test |
| 7 | The parser module is at most 500 non-comment, non-blank lines | ✓ VERIFIED | 401 lines; `frontmatter_test.exs:187-196` asserts `<= 500` |
| 8 | No YAML library is present in the dependency closure or referenced by the parser | ✓ VERIFIED | `grep yaml\|yamerl\|floki mix.lock mix.floor.lock` → none; parser references YAML only in rejection copy |

#### Plan 02 — DTCG token profile, scheme manifest and contrast (CANONCORE-02)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 9 | DTCG tokens load from `*.tokens.json` read-only with `$value`, group inheritance, `$description`, `$extensions`, `$deprecated` and documented types | ✓ VERIFIED | `tokens_test.exs` passes; `tokens.ex` has no write call |
| 10 | Color objects normalize to `%{color_space, components, alpha, hex, css}`; string colors normalize to the same shape | ✓ VERIFIED | `tokens_test.exs`; tracer asserts `#F4F6F8` → components |
| 11 | For srgb, `hex` matches components within 1/255; each contrast ratio matches its stated value within 0.05 | ✓ VERIFIED | `tokens.ex` hex check; `contrast_test.exs` all 16 ratios |
| 12 | Out-of-range component/alpha or an over-cap input fails `:invalid_token_set` | ✓ VERIFIED | `tokens_test.exs` bounds and cap cases |
| 13 | `$extensions` survive structurally and as canonical bytes from `Fablebook.Bundle.JSON.encode/1` | ✓ VERIFIED | `Tokens.canonical/1` delegates to `Bundle.JSON`; test asserts equality |
| 14 | Aliases resolve against the merged set with cycle detection and a 16-link cap | ✓ VERIFIED | `resolve_aliases/1`; cycle fixture and tests |
| 15 | Numeric contrast values are accepted only at `color.contrast-pairs.<pair>.<scheme>` | ✓ VERIFIED | `tokens.ex` annotation-position rule; `tokens_test.exs` |
| 16 | `fablebook-scheme/v1` declares `default: light`, both schemes and role maps; every role resolves in every scheme | ✓ VERIFIED | `scheme_test.exs`; `bin/verify_canon --check-canon` reports 6 groups, 31 roles per scheme |
| 17 | A `*.resolver.json` in a token root fails closed with the exact deferred fix | ✓ VERIFIED | `Scheme.reject_resolvers/1` over brand root, product root and design root; `scheme_test.exs` |
| 18 | The eight declared pairs recompute to their stated minimums with WCAG 2.2 | ✓ VERIFIED | `Contrast.check/1`; 8/8 pass in `--check-canon` |

#### Plan 03 — layering, provenance, Catalog and host canon (CANONCORE-03, LOGCANON-01)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 19 | A Book declaring `canon:` builds a Catalog with `%Fablebook.Canon{}`; a Book without it gets `canon: nil` | ✓ VERIFIED | `catalog_integration_test.exs`; `catalog.ex` `load_canon/1` |
| 20 | Product wins on same id/token path; entry and token overrides require waivers; no deletion; lists replaced | ✓ VERIFIED | `layers.ex`; `layers_test.exs` |
| 21 | `Canon.load/1` is the only caller-facing filesystem entry point; no cache path or write call exists | ✓ VERIFIED | Source-scan test over `lib/fablebook/canon.ex` and `lib/fablebook/canon/**`; grep finds no `.cache`/`brand_sources`/write call |
| 22 | A malformed canon file surfaces `:canon_invalid` through `Catalog.build/1`, not `:invalid_scenario` | ✓ VERIFIED | `catalog_integration_test.exs:45-75`; `normalize_build_result/1` `%Error{}` pass-through |
| 23 | `Catalog.membership/1` includes `canon:`-prefixed content digests and changes when a canon file changes | ✓ VERIFIED | `catalog_integration_test.exs:94-124` (entry and waivers digests change) |
| 24 | `Catalog.stop_metadata/3` keeps exactly `build_id`, `source`, `outcome`, `story_count`, `scenario_count` on success | ✓ VERIFIED | `catalog.ex:214-222`; test pins the exact key set |
| 25 | Absolute paths, `..`/`.` segments, NUL and symlinks in a canon root or provenance pointer fail `:canon_invalid`/`:path_rejected` | ✓ VERIFIED | `canon.ex` validators; `catalog_integration_test.exs:162-167`; `provenance_test.exs:95` symlink |
| 26 | Concurrent `Canon.load/1` calls return equal structs | ✓ VERIFIED | `catalog_integration_test.exs:170` `Task.async_stream` equality |
| 27 | The resolved canon is identical under shuffled directory enumeration, ordered by kind then id | ✓ VERIFIED | `canon.ex` sorts directory names; ordering test |
| 28 | The Logistify brand canon carries terms, voice, tone, rules, Twin, tokens; statuses are assumed/proposal; four font/license files only; notice in Book description and provenance | ✓ VERIFIED | `hosts/operator/test/canon_test.exs` (12 tests); `fonts/logistify/` holds exactly four files; 21 assumed / 5 proposal, 0 confirmed |
| 29 | Every required brand entry exists with a non-empty body; a missing required canon file fails the build with `:canon_invalid` | ✓ VERIFIED | `canon_test.exs` inventory and missing-file case |
| 30 | German and French Twin sample text is valid UTF-8 and round-trips through `Frontmatter.parse/2` | ✓ VERIFIED | `canon_test.exs` UTF-8 round-trip; twin entry labels both as layout samples |
| 31 | The product canon declares `persona-dispatcher`, `job-dispatcher`, the Operator console section and the five-step recovery journey | ✓ VERIFIED | `hosts/operator/design/product/**`; `canon_test.exs` |
| 32 | The product `typography.heading` override has a matching `product/waivers.json` entry and `type.heading` resolves to it | ✓ VERIFIED | `waivers.json` reason present; `canon_test.exs`; `--check-canon` scheme pass |

#### Plan 04 — operator dispatch board (SHOWCASE-01)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 33 | Opening the UI catalog shows `dispatch_board/dispatch_board` as the first Canvas through the host pipeline | ✓ VERIFIED | `dispatch_board_test.exs`; `bin/verify_operator_host` 47 passed; compiled IDs pin board first |
| 34 | The board renders the five literal source rows in order with the source's status words, ids, routes, drivers, windows and weights, exactly two selected | ✓ VERIFIED | Rows match source `shipmentIds` order and statuses; test asserts exact copy and 2 true / 3 false `aria-selected` |
| 35 | Every row has all six visible fields; every rail item has a label; no empty placeholder or dash | ✓ VERIFIED | `dispatch_board.ex` renders all fields; test asserts no "Not provided"/empty |
| 36 | The table uses `minmax(0, 1fr)`, `min-width: 0`, nowrap cells with ellipsis and wrapping filters; narrow four-column table is the default | ✓ VERIFIED | `app.css:449,453,495-509,601-603`; test asserts the exact track strings |
| 37 | The table is fixed at five rows and the rail at four items; the only count copy is `2 selected` | ✓ VERIFIED | Board renders 5 rows, 4 rail items, bulk count from `length(@selected_ids)` |
| 38 | Title and filter labels are fixed short strings; filters wrap; bulk bar wraps below 560px | ✓ VERIFIED | `app.css` container query; test |
| 39 | Board root carries `data-scheme="light"` and `data-case-id="case-console-board"`; top bar shows `Logistify` and `J. Okafor`; bulk bar reads `2 selected`, `Reassign`, `Retry`, `Export` | ✓ VERIFIED | `dispatch_board.ex:14-24,85-92`; test |
| 40 | Scenario data carries a `/cases/0` citation and the root carries `data-source-ref="/cases/0"` | ✓ VERIFIED | `dispatch_board.ex:137-144,18`; `dispatch_board_test.exs:102,109-115` |
| 41 | The board declares and uses the canon `--lx-space-1..4` and radius roles for padding and gaps | ✓ VERIFIED | `app.css:287-291` and repeated `var(--lx-space-*)`; test |
| 42 | The board renders the name-not-cleared notice footer once with `class="illustrative-notice"` and `role="contentinfo"` | ✓ VERIFIED | `dispatch_board.ex:96-99`; test extracts and matches the exact notice |
| 43 | Row height 32px, dense text 13px, labels 12px/600/0.12em, mono ids never wrap, weights right-aligned tabular | ✓ VERIFIED | `app.css` values; test asserts 32px/13px/18px and nowrap |
| 44 | No inline style, LiveView binding or event handler; no chrome property, no Signal hex, no motion; buttons inert | ✓ VERIFIED | Module and fragment scan in `dispatch_board_test.exs`; re-grep of module finds none; Signal hex absent |
| 45 | HEEx escapes cell text; a hostile shipment label injects no markup | ✓ VERIFIED | `dispatch_board_test.exs` hostile-label test |
| 46 | Board CSS is appended after `.operator-preview`; two `@font-face` rules load the copied woff2 subsets | ✓ VERIFIED | `app.css` board block at line 268, font faces at 10-29; host CSS scan green |
| 47 | Legacy `DispatcherRecovery` Scenarios and `operator_content/1` render unchanged; bundle goldens keep semantic content | ✓ VERIFIED | `bin/verify_operator_host` green; `bulk_reassignment.json` only `scenario_source.line` shifted |
| 48 | The `catalog_reload_test.exs` position pin and manifest fixtures are updated to the final Book | ✓ VERIFIED | Pin 35; `mix fablebook.manifest --check` → `Manifest is current` |
| 49 | Empty is a Phase 28 Scenario; Phase 27 renders no empty markup | ✓ VERIFIED | `dispatch_board_test.exs:419-430` refutes empty copy |
| 50 | Loading is a Phase 28 Scenario; Phase 27 contains no skeleton/spinner | ✓ VERIFIED | Same test refutes `lx-skeleton` and `aria-busy` |
| 51 | Error is a Phase 28 Scenario; Phase 27 contains no error block | ✓ VERIFIED | Same test refutes error copy and `role="alert"` |
| 52 | The board renders without page overflow at the Canvas width | ⚠️ PRESENT_BEHAVIOR_UNVERIFIED (not-run) | Structural invariants present and asserted; no browser measurement. Deferred to Phase 29's operator-host browser harness. See `behavior_unverified_items` |

#### Plan 05 — ADRs, `bin/verify_canon` and durable guard (CANONCORE-03, CANONCORE-06)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 53 | ADR 0012 records separate journey files (superseding 2026-10-28) and the DTCG token profile | ✓ VERIFIED | `docs/adr/0012-canon-format.md:42`; `adr_amendments_test.exs` |
| 54 | ADR 0012 records the scheme manifest, resolver fail-closed, the waived heading override, `--lx-*` and deterministic cache-free resolution | ✓ VERIFIED | Amendment text; docs scan 27 passed |
| 55 | ADR 0020 records one-Book/two-Sections, the later three-Book split, the cross-Book limitation and preserves the Phase 26 amendment | ✓ VERIFIED | `docs/adr/0020-host-apps-dogfood.md:45,55`; docs scan |
| 56 | The ADR amendments are text-only; the scan is order-independent and removes/lowers nothing | ✓ VERIFIED | `adr_amendments_test.exs` (5 passed); Phase 26 heading and strict-subset/500-line text present |
| 57 | `bin/verify_canon --check-canon` validates every entry, token, scheme, contrast pair and provenance hash and exits non-zero on failure | ✓ VERIFIED | Re-run at `3a886ec`: `canon check: 12/12 passed`, exit 0 |
| 58 | `bin/verify_canon --check-source` reads the pinned cache only at commit `6189eb2f…`; otherwise prints `not-run` and never `pass` | ✓ VERIFIED | Re-run with the cache present: `source check: 5/5 passed`, exit 0; the `not-run` branch is source-inspected and was probed in Plan 05 |
| 59 | `bin/verify_canon --self-test` proves the structured error renderer and report labels on inline fixtures | ✓ VERIFIED | Re-run: `self-test: 5/5 passed`, exit 0. The `bad contrast pair` case declares all eight pairs with only `body` stated 3.0 against a recomputed 21.0, and asserts the rendered `failures=`/`fix=` labels |
| 60 | The durable contract guard asserts provenance, copied bytes, fonts/licenses, the four-file allowlist, the notice, loader purity, the parser cap and board hygiene | ✓ VERIFIED | Re-run: `mix test test/contract/canon_source_test.exs` → 9 passed |
| 61 | The contract test lands as its own commit whose diff contains only `test/contract/canon_source_test.exs` | ✓ VERIFIED | `git show --name-only --format= ef2bccd` names only that file |

**Score:** 60/61 truths verified (1 present, behavior-unverified and deferred)

### Re-verification Summary

The previous report at `ffc5faf` passed with 60/61 after closing the `--self-test` gap. This refresh re-verifies the same must-haves at HEAD `3a886ec`, which removes two dialyzer-flagged dead clauses:

- `lib/fablebook/canon.ex`: `resolve_root/2`'s unreachable `_ -> {:error, path_rejected(path)}` else clause. The `with` chain calls only `safe_declared_path/1`, `expand_under/2` and `inspect_dirs/2`, each of which returns `:ok` or `{:error, %Error{}}`; the `%Error{}` clause already covers every failure.
- `lib/fablebook/catalog.ex`: `load_canon/1`'s unreachable catch-all. Both call sites (`build_raw/2` and `membership/1`) pass `book.canon` produced by `normalize_book/2` → `normalize_canon/1`, which returns `{:ok, nil}`, `{:ok, %{brand, product}}` or `{:error, %Error{}}`; the `nil` and `%{}` clauses cover every value that can reach it.

No behavior changed: the two deletions are the only `lib/` changes in `git diff ffc5faf..HEAD`, and every check below is green at `3a886ec`. No gap regressed and none remains.

### Roadmap Success Criteria

| SC | Statement | Status |
|----|-----------|--------|
| 1 | Each required kind loads from one Markdown file with the strict subset; malformed fails with file/line/key/value/fix; property-tested, no YAML, hostile pass | ✓ VERIFIED (truths 1-8) |
| 2 | DTCG tokens load with the profile and scheme/role manifest; object colors; `$extensions` round-trip; source never written; eight pairs recompute | ✓ VERIFIED (truths 9-18) |
| 3 | Host-owned product canon layered over brand; resolved canon on the Catalog; waiver-less override fails; provenance checked without `.cache/` at runtime | ✓ VERIFIED (truths 19-32) |
| 4 | ADR 0020 records the bounded topology, later split and cross-Book limitation; ADR 0012 records separate journeys and the token profile | ✓ VERIFIED (truths 53-56) |
| 5 | Brand canon carries terms, voice, rules, Twin and tokens with assumed/proposal status, the two OFL subsets and licenses, no logo/photo/sound, and the name-not-cleared notice | ✓ VERIFIED (truths 28-30) |
| 6 | Opening the UI catalog shows the dispatch board happy state with source copy and `caseId`, 32px rows, 13px dense text, status words, mono ids and no page overflow at the Canvas width | ✓ VERIFIED for the render/copy/geometry (truths 33-51); overflow is `not-run`, deferred to Phase 29 (truth 52) |

### Decision Coverage

The decision-coverage gate reported `skipped: true`, `reason: "no trackable decisions"` (CONTEXT.md uses a prose `<decisions>` block the handler does not parse). Decision coverage: not evaluated; no counts reported.

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `lib/fablebook/canon/frontmatter.ex` | strict parser | ✓ VERIFIED | 401 non-comment/non-blank lines; `parse/2`; `@moduledoc false` |
| `lib/fablebook/canon/entry.ex` | entry model | ✓ VERIFIED | `from_frontmatter/2`, `validate_set/1`, `sort/1`, nine kinds |
| `lib/fablebook/canon/tokens.ex` | DTCG profile | ✓ VERIFIED | `load/2`, `normalize_color/1`, `resolve_aliases/1`, `canonical/1` |
| `lib/fablebook/canon/scheme.ex` | scheme manifest | ✓ VERIFIED | `load/2`, `resolve/2`, `reject_resolvers/1` |
| `lib/fablebook/canon/contrast.ex` | WCAG check | ✓ VERIFIED | `check/1`, `ratio/2`, `relative_luminance/1` |
| `lib/fablebook/canon/layers.ex` | merge with waivers | ✓ VERIFIED | `merge/2` |
| `lib/fablebook/canon/provenance.ex` | provenance schema/verify | ✓ VERIFIED | `load/2`, `verify/2` |
| `lib/fablebook/canon.ex` | resolved canon + single boundary | ✓ VERIFIED | public moduledoc, `load/1`, struct; dead else clause removed at `3a886ec` |
| `lib/fablebook/catalog.ex` | canon seams | ✓ VERIFIED | `canon` key, `normalize_canon/1`, `load_canon/1`, `canon_digests/1`; dead catch-all removed at `3a886ec` |
| `hosts/operator/storybook/dispatch_board.ex` | board + Story | ✓ VERIFIED | `board/1`, `dispatch_board/0`, five rows, notice |
| `hosts/operator/storybook/operator_book.ex` | canon + board declarations | ✓ VERIFIED | `canon:` and `dispatch_board` component present |
| `hosts/operator/priv/static/assets/app.css` | board CSS + fonts | ✓ VERIFIED | `.lx-board` block after `.operator-preview`; two `@font-face` |
| `hosts/operator/design/**` | real canon | ✓ VERIFIED | 26 entry files (25 resolved after the product rule override), tokens, scheme, waivers, provenance |
| `hosts/operator/priv/static/assets/fonts/logistify/` | four allowlisted files | ✓ VERIFIED | two woff2 (90,096 / 22,392 bytes) and two OFL texts |
| `bin/verify_canon` | three modes | ✓ VERIFIED | `--check-canon` 12/12, `--check-source` 5/5, `--self-test` 5/5, usage exit 2 |
| `test/contract/canon_source_test.exs` | durable guard | ✓ VERIFIED | 9 tests pass |
| `docs/adr/0012-canon-format.md`, `docs/adr/0020-host-apps-dogfood.md` | Phase 27 amendments | ✓ VERIFIED | Both headings present once; prior text preserved |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `frontmatter.ex` | `entry.ex` | `Entry.from_frontmatter/2` consumes `%{data, key_lines, body, body_line}` | ✓ WIRED | `canon.ex:217` |
| `entry.ex` | `error.ex` | `Error.new(:canon_invalid, …, %{file, line, key, value, fix})` | ✓ WIRED | All error paths |
| `tokens.ex` | `bundle/json.ex` | `canonical/1` → `Bundle.JSON.encode/1` | ✓ WIRED | `tokens.ex:38` |
| `scheme.ex` | `tokens.ex` | role paths resolve against the merged token map | ✓ WIRED | `Scheme.load/2` |
| `contrast.ex` | `tokens.ex` | `color.contrast-pairs.<pair>.<scheme>` values | ✓ WIRED | `contrast.ex:186-203` |
| `catalog.ex` | `canon.ex` | `load_canon/1` in build and membership, `canon_digests/1` in membership | ✓ WIRED | `catalog.ex:125,240,243` |
| `canon.ex` | `layers.ex` | `Layers.merge/2` | ✓ WIRED | `canon.ex:63` |
| `canon.ex` | `provenance.ex` | `Provenance.load/2` + `verify/2` | ✓ WIRED | `canon.ex:69` |
| `operator_book.ex` | `design/brand` | `canon: [brand: "design/brand", product: "design/product"]` | ✓ WIRED | `operator_book.ex:28` |
| `operator_book.ex` | `dispatch_board.ex` | component subject `{DispatchBoard, :board, 1}` | ✓ WIRED | `operator_book.ex:13-14` |
| `dispatch_board.ex` | `app.css` | class vocabulary `lx-board`, `lx-row`, `lx-bulk`, … | ✓ WIRED | CSS selectors present |
| `app.css` | `fonts/logistify/*.woff2` | `@font-face src` | ✓ WIRED | `app.css:20,29` |
| `verify_operator_host_prod` | `operator_book.ex` | exact compiled ID pin | ✓ WIRED | `bin/verify_operator_host_prod:59` |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|--------------------|--------|
| `dispatch_board.ex` | `@rows` | literal `rows/0` transcribed from `records/logistify/logistify-records.json` | Yes (5 source shipments, statuses and ids match) | ✓ FLOWING |
| `dispatch_board.ex` | `@citations` | `dispatch_board/0` attrs with `/cases/0` | Yes (rendered `data-source-ref`) | ✓ FLOWING |
| `canon.ex` | `tokens` | `Tokens.load/2` over `design/brand/tokens/*.tokens.json` | Yes (real token file, pinned hash) | ✓ FLOWING |
| `canon.ex` | `scheme`/`contrast` | `Scheme.load/2` and `Contrast.check/1` over merged tokens | Yes (31 roles/scheme, 8 pairs) | ✓ FLOWING |
| `canon.ex` | `provenance` | `design/provenance.json` verified under host root | Yes (5 file hashes) | ✓ FLOWING |

### Behavioral Spot-Checks

All commands were run at `3a886ece55b08bb7dfa0e5bd0f21989e774b26cc`.

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Warnings-free compile | `mix compile --warnings-as-errors` | exit 0 | ✓ PASS |
| Dialyzer | `mix dialyzer` | `Total errors: 0, Skipped: 0, Unnecessary Skips: 0`, exit 0 | ✓ PASS |
| Root canon suite | `mix test test/fablebook/canon --warnings-as-errors` | 136 passed (1 property, 135 tests), exit 0 | ✓ PASS |
| Host canon + board | `cd hosts/operator && MIX_ENV=test mix test test/canon_test.exs test/dispatch_board_test.exs --warnings-as-errors` | 30 passed, exit 0 | ✓ PASS |
| Operator host full verification | `bin/verify_operator_host` | 47 passed, exit 0; production verification passed; compiled IDs start `dispatch_board/dispatch_board` | ✓ PASS |
| Durable guard | `mix test test/contract/canon_source_test.exs --warnings-as-errors` | 9 passed, exit 0 | ✓ PASS |
| Docs/ADR/planning scan | `mix test test/fablebook/canon/adr_amendments_test.exs test/contract/docs_drift_test.exs test/planning/contract_rule_test.exs --warnings-as-errors` | 27 passed, exit 0 | ✓ PASS |
| Manifest freshness | `cd hosts/operator && MIX_ENV=dev mix fablebook.manifest --check` | `Manifest is current`, exit 0 | ✓ PASS |

### Probe Execution

| Probe | Command | Result | Status |
|-------|---------|--------|--------|
| Canon check | `bin/verify_canon --check-canon` | `canon check: 12/12 passed`, exit 0 | ✓ PASS |
| Source check | `bin/verify_canon --check-source` | `source check: 5/5 passed`, exit 0 (cache present at pinned commit) | ✓ PASS |
| Self-test | `bin/verify_canon --self-test` | `self-test: 5/5 passed`, exit 0 | ✓ PASS |
| Usage guard | `bin/verify_canon --unknown` | Usage printed, exit 2 | ✓ PASS |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| CANONCORE-01 | 27-01 | Strict frontmatter parser and nine-kind entry model | ✓ SATISFIED | Truths 1-8; 136 root canon tests |
| CANONCORE-02 | 27-02 | DTCG profile, scheme/role manifest, eight contrast pairs | ✓ SATISFIED | Truths 9-18; token/scheme/contrast tests; `--check-canon` 8/8 pairs |
| CANONCORE-03 | 27-03, 27-05 | Layering, Catalog exposure, waivers, provenance without runtime cache, `bin/verify_canon` | ✓ SATISFIED | Truths 19-32, 57-61; all three verifier modes green |
| CANONCORE-06 | 27-05 | ADR 0012 and ADR 0020 amendments | ✓ SATISFIED | Truths 53-56; docs scan 27 passed |
| LOGCANON-01 | 27-03 | Real brand canon, statuses, fonts and licenses, no non-font asset, notice | ✓ SATISFIED | Truths 28-32; `hosts/operator/test/canon_test.exs` |
| SHOWCASE-01 | 27-04 | Host-owned presentational board, source copy, geometry invariants | ✓ SATISFIED (overflow not-run, deferred to Phase 29) | Truths 33-52; host tests and structural assertions |

All six phase requirement IDs are accounted for in PLAN frontmatter and REQUIREMENTS.md; no orphaned requirement was found. The REQUIREMENTS.md checkbox/status table is bookkeeping owned by the ship step and is not evidence of goal achievement either way.

### Policy-Resolved Items (not open human items)

These items were open in an earlier report. They are resolved by recorded authority or automation and are not carried as UAT:

| Item | Resolution |
|------|------------|
| Imported entries stay `assumed`/`proposal` | Set by LOGCANON-01 and INT-20261219-05; measured 21 `assumed` + 5 `proposal`, 0 `confirmed`, and asserted by `hosts/operator/test/canon_test.exs`. |
| The Logistify name is not presented as cleared | The notice is preserved verbatim in `operator_book.ex:9` and `provenance.json:59`; INT-20261110-08 records that the name is kept but not cleared. Both are asserted by the host test and the durable guard. |
| German/French samples are layout samples | `hosts/operator/design/brand/twins/logistify.md:10-13` labels both as layout samples and states they are "not translations or proof of localization"; Plan 03 carries the matching prohibition. |
| ADR amendments preserve prior text and lower no gate | Automated by `adr_amendments_test.exs` (5 passed) and the docs scan (27 passed); no human judgment remains. |

### Not-Run Items

| Item | Reason | Follow-up owner |
|------|--------|-----------------|
| Hosted exact-head CI run | The phase branch has not been pushed, so no hosted run link exists. This is `not-run`, not a pass. | Orchestrator's push/PR (standing authorization INT-20261109-01) |
| Local browser overflow measurement | No operator-host browser harness exists until Phase 29; `bin/verify_e2e` targets `hosts/vanilla` only. This is `not-run`, not a pass. | Phase 29 operator-host browser harness |

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `test/contract/canon_source_test.exs` | 169-173 | `regular_files/1` uses `Path.wildcard(match_dot: true)` without filtering dotfiles | ℹ️ Info (deferred) | A local `.DS_Store` could fail `mix ci`; the host half was fixed in `a7c4365`; the contract half is explicitly deferred to its own PR under ADR 0021 (`27-REVIEW.md` IN-06) |
| `test/support/fablebook/canon_generators.ex` | — | Intermittent `StreamData.TooManyDuplicatesError` in the property generator (roughly 1 run in 5-30) | ℹ️ Info (documented) | Recorded in `deferred-items.md` with cause and suggested fix; not observed in this verification's runs. Does not block the phase goal, but the generator should be hardened before it flakes the required `mix ci` gate |

No `TBD`/`FIXME`/`XXX` markers were found in the phase implementation files, including the two files changed at `3a886ec` (grep exit 1). No disabled tests, no circular test fixtures, no inline style or LiveView binding in the board.

### Gaps Summary

No gaps remain. The prior `--self-test` gap stayed closed, and the `3a886ec` dialyzer cleanup changed no behavior: the two removed clauses were unreachable given the return types of every `with` clause and the `normalize_canon/1` contract, and the full check set is green at that revision.

The canon foundation and the operator board are present, wired and behaviorally exercised: 136 root canon tests, 30 host canon/board tests, 47 operator-host verification tests, 9 durable-guard tests and 27 docs/ADR/planning tests pass; `bin/verify_canon --check-canon` is 12/12 and `--check-source` is 5/5; the manifest is current; `mix dialyzer` reports zero errors.

One truth is not browser-verified: no page overflow at the Canvas width. It is recorded as `not-run` with the Phase 29 operator-host browser harness as owner, and as a deferred item rather than an open human test. No browser pass is claimed.

---

_Verified: 2026-12-21T03:32:34Z_
_Verifier: Claude (gsd-verifier)_

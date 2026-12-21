---
phase: "27"
slug: "canon-foundation-and-operator-board"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-20"
---

# Phase 27 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit + StreamData 1.4 (root); ExUnit + PhoenixTest/LazyHTML (operator host) |
| **Config file** | root `mix.exs` `elixirc_paths(:test)`; `hosts/operator/mix.exs` `elixirc_paths(:test) = ["lib", "storybook"]` |
| **Quick run command** | `mix test test/fablebook/canon --warnings-as-errors` |
| **Quick host command** | `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs test/canon_test.exs --warnings-as-errors` |
| **Full suite command** | `mix ci` (root) and `bin/verify_operator_host` (host) |
| **Estimated runtime** | focused canon tests ~60 s; host board tests ~60 s; full suites minutes (see CI history) |

---

## Sampling Rate

- **After every task commit:** Run the quick command for the lane the task touched.
- **After every plan wave:** Run `mix ci` (root) and `bin/verify_operator_host` (host).
- **Before `/gsd-verify-work`:** Both full suites must be green, plus `mix fablebook.manifest --check` and `bin/verify_operator_host_prod`.
- **Max feedback latency:** 120 seconds for the focused command.

---

## Per-Task Verification Map

Task IDs are assigned by the phase plans; each plan task maps to one row below by requirement.

| Requirement | Wave | Test Type | Automated Command | File Exists | Status |
|-------------|------|-----------|-------------------|-------------|--------|
| CANONCORE-01 | 1 | unit + property + hostile | `mix test test/fablebook/canon/frontmatter_test.exs test/fablebook/canon/entry_test.exs --warnings-as-errors` | ❌ W0 | ⬜ pending |
| CANONCORE-02 | 2 | unit + property | `mix test test/fablebook/canon/tokens_test.exs test/fablebook/canon/scheme_test.exs test/fablebook/canon/contrast_test.exs --warnings-as-errors` | ❌ W0 | ⬜ pending |
| CANONCORE-03 | 3 | unit + integration | `mix test test/fablebook/canon/layers_test.exs test/fablebook/canon/provenance_test.exs test/fablebook/canon/catalog_integration_test.exs --warnings-as-errors` | ❌ W0 | ⬜ pending |
| CANONCORE-06 | 5 | docs/source scan | `mix test test/fablebook/canon/adr_amendments_test.exs --warnings-as-errors` | ❌ W0 | ⬜ pending |
| LOGCANON-01 | 3 | integration | `cd hosts/operator && MIX_ENV=test mix test test/canon_test.exs --warnings-as-errors` | ❌ W0 | ⬜ pending |
| SHOWCASE-01 | 4 | integration + structural CSS | `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs --warnings-as-errors` | ❌ W0 | ⬜ pending |
| SHOWCASE-01 | 4 | existing host behavior | `bin/verify_operator_host` | ✅ update pins | ⬜ pending |
| SHOWCASE-01 | 4 | recorded output + script | `cd hosts/operator && MIX_ENV=dev mix fablebook.manifest --check`; `bin/verify_operator_host_prod` | ✅ regenerate/update | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `test/fablebook/canon/frontmatter_test.exs` — parser property, hostile table, 500-line guard
- [ ] `test/fablebook/canon/entry_test.exs` — kinds, required fields, quoted date, id/basename
- [ ] `test/fablebook/canon/tokens_test.exs` — color normalization, `$extensions`, aliases, canonical bytes
- [ ] `test/fablebook/canon/scheme_test.exs` — schema, default, both schemes, every role resolves
- [ ] `test/fablebook/canon/contrast_test.exs` — WCAG math, eight pairs, minimums
- [ ] `test/fablebook/canon/provenance_test.exs` — schema, commit, hashes, paths, symlinks, no `.cache`
- [ ] `test/fablebook/canon/layers_test.exs` — brand/product precedence, waivers, replacement, no deletion
- [ ] `test/fablebook/canon/catalog_integration_test.exs` — `canon` key, `nil` for canon-less Books, membership digests, `:canon_invalid` pass-through
- [ ] `test/support/fablebook/canon_generators.ex` — independent generator and reference encoder
- [ ] `test/fixtures/canon/**` — checked-in fixture canon and fixture Book
- [ ] `hosts/operator/test/canon_test.exs` — real host canon data, statuses, fonts, notice, source `not-run`
- [ ] `hosts/operator/test/dispatch_board_test.exs` — catalog resolution, Canvas render, structural CSS, no style/phx/signal, contrast, fonts
- [ ] `bin/verify_canon` — scaffold with `--check-source`, `--check-canon`, `--self-test`

No framework install is needed; `stream_data` and `lazy_html` already exist.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Board has no page overflow at the Canvas width | SHOWCASE-01 | The hosted operator browser lane is Phase 29; a local browser may be unavailable | Attempt a local measurement of `documentElement.scrollWidth <= clientWidth` at the Canvas width; if no browser runner is available, record `not-run` with the reason and rely on the structural CSS invariants. Never claim a browser pass. |
| `bin/verify_canon --check-source` against the pinned brand repository | CANONCORE-03 | The `.cache/` checkout may be absent or at a different commit | Run `bin/verify_canon --check-source`; when the cache is absent or at a different commit, record `not-run`, never `pass`. |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 120s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-12-20

---

## Validation Audit Trail

| Audit Date | Requirements | Covered | Partial | Missing | Run By |
|------------|--------------|---------|---------|---------|--------|
| 2026-12-20 | 6 | 6 | 0 | 0 | gsd-validate-phase (artifact cross-reference) |

Coverage evidence at the audit: `test/fablebook/canon/{frontmatter,entry,tokens,scheme,contrast,layers,provenance,catalog_integration,adr_amendments}_test.exs` (136 passed), `hosts/operator/test/canon_test.exs` and `dispatch_board_test.exs` (30 passed), `test/contract/canon_source_test.exs` (9 passed), and `bin/verify_operator_host` (47 passed). The local browser overflow measurement remains `not-run` (no operator harness until Phase 29); the structural invariants are the automated evidence.

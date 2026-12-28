---
phase: 31-recovery-journey-and-evidence
verified: 2026-12-23T02:08:44Z
status: human_needed
score: 9/10 must-haves verified
covered_files: [".planning/phases/31-recovery-journey-and-evidence/31-01-PLAN.md", ".planning/phases/31-recovery-journey-and-evidence/31-01-SUMMARY.md", ".planning/phases/31-recovery-journey-and-evidence/31-02-PLAN.md", ".planning/phases/31-recovery-journey-and-evidence/31-02-SUMMARY.md", ".planning/phases/31-recovery-journey-and-evidence/31-03-PLAN.md", ".planning/phases/31-recovery-journey-and-evidence/31-03-SUMMARY.md", ".planning/phases/31-recovery-journey-and-evidence/31-04-PLAN.md", ".planning/phases/31-recovery-journey-and-evidence/31-04-SUMMARY.md", ".planning/phases/31-recovery-journey-and-evidence/31-05-PLAN.md", ".planning/phases/31-recovery-journey-and-evidence/31-05-SUMMARY.md", "assets/css/fablebook.css", "bin/verify_operator_host", "hosts/operator/design/product/journeys/dispatcher-recovery.md", "hosts/operator/lib/operator_host.ex", "hosts/operator/storybook/driver_app.ex", "hosts/operator/storybook/operator_book.ex", "hosts/operator/test/canon_test.exs", "hosts/operator/test/catalog_reload_test.exs", "hosts/operator/test/catalog_ui_test.exs", "hosts/operator/test/controls_security_test.exs", "hosts/operator/test/controls_url_test.exs", "hosts/operator/test/fixtures/manifest/index.json", "hosts/operator/test/journey_action_test.exs", "hosts/operator/test/journey_catalog_test.exs", "hosts/operator/test/operator_browser_test.exs", "hosts/operator/test/operator_host_test.exs", "hosts/vanilla/lib/vanilla_web/router.ex", "hosts/vanilla/test/fixtures/long_names_canon/brand/tokens/long-names.tokens.json", "hosts/vanilla/test/fixtures/long_names_canon/brand/tokens/scheme.json", "hosts/vanilla/test/fixtures/long_names_canon/product/jobs/job-driver.md", "hosts/vanilla/test/fixtures/long_names_canon/product/journeys/long-names.md", "hosts/vanilla/test/fixtures/long_names_canon/product/personas/persona-driver.md", "hosts/vanilla/test/fixtures/long_names_canon/provenance.json", "hosts/vanilla/test/support/long_names.ex", "hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs", "hosts/vanilla/test/vanilla_web/long_names_canon_test.exs", "hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs", "lib/fablebook/book_live.ex", "lib/fablebook/canon/entry.ex", "lib/fablebook/catalog.ex", "priv/static/fablebook.css", "test/fablebook/book_live_cardinality_test.exs", "test/fablebook/canon/catalog_integration_test.exs", "test/fablebook/canon/entry_test.exs", "test/fablebook/catalog_test.exs", "test/fixtures/canon/provenance.json", "test/support/fablebook/canon_fixtures.ex"]
covered_digest: "v4:sha256:81847b07e6191dfb44f6c0ef10e8435e64e46694536afba7c3801d0d8a7b65eb"
behavior_unverified: 0
overrides_applied: 0
human_verification:
  - test: "Open the eight named routes at their listed viewports from the exact-head checkout and review the Journeys listing, the Journey detail, Foundations and the board/driver screens."
    expected: "The owner can tell what Fablebook is, what the current Book is, what is selected and where the UI renders; the first viewport shows useful content; navigation and copy follow Book to Journey to Scenario; the neutral chrome stays out of the Canvas; keyboard order, focus, wrapping, empty and error states are clear. The owner confirms or leaves each `assumed`/`proposal` entry on Foundations, the Journeys listing and the Journey detail."
    why_human: "Visual and product judgment plus owner authority; the automated structural and browser checks already passed and cannot decide whether the showcase is acceptable or confirm canon status."
    class: judgment
  - test: "Confirm or leave each of the nine `assumed`/`proposal` canon entries listed in 31-UAT.md."
    expected: "Each entry is confirmed (recorded in the canon entry status or an intent source) or explicitly left as `proposal`; the outcome is never invented in the UI."
    why_human: "Owner authority; ADR 0012 keeps agent-written entries proposal until a person confirms them."
    class: authority
---

# Phase 31: Recovery Journey and evidence Verification Report

**Phase Goal:** The recovery Journey is a first-class canon entry that renders end to end with zero gaps, a real browser proves the showcase, and the owner reviews it.
**Verified:** 2026-12-23T02:08:44Z
**Status:** human_needed
**Re-verification:** No — initial verification

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | **RECOVERY-01** — The operator canon carries a `journey` entry `dispatcher-recovery` linked to `job-dispatcher`, `provenance: ["persona-driver"]`, title `Dispatcher recovery`, status `proposal`, and exactly five story-qualified steps in declared order. | ✓ VERIFIED | `hosts/operator/design/product/journeys/dispatcher-recovery.md:1-30`; `hosts/operator/test/canon_test.exs:140-171` asserts all five references in order and the resolved Scenario ids; test passed. |
| 2 | **RECOVERY-01** — The catalog fails closed: a missing Scenario yields `:broken_citation` naming journey id, step, reference, file, line and fix; zero steps, missing `title`/`job`/`provenance`, a non-canon job/persona, a step without a scenario, a duplicate Scenario and an unknown kind each fail with a typed error. `Entry.key_lines` supplies the real line; no new error type and no atom creation. | ✓ VERIFIED | `lib/fablebook/catalog.ex:1058-1439` (`resolve_journeys/2`, shape checks, `journey_error`/`step_error` using `key_lines`); `lib/fablebook/canon/entry.ex:20,27,53`; eight resolver cases in `test/fablebook/catalog_test.exs:241-499`; `entry_test.exs:36-37`. Root suite 68 passed. |
| 3 | **RECOVERY-02** — The Journey detail renders five steps with real Scenarios, zero `.journey-step-gap`, five Scenario links, the four canon action labels on forward fragment links, and a terminal fifth step with no action. | ✓ VERIFIED | `lib/fablebook/book_live.ex:725-773`; `journey_catalog_test.exs:32-75` asserts five headings, `tabindex="-1"`, zero gaps, five scenario links, the four labels, and `End of journey.`; operator suite 29 passed. |
| 4 | **RECOVERY-02** — Each declared action is the exact accessible name of an interactive element on its rendered Scenario, and the check cannot pass vacuously. | ✓ VERIFIED | `hosts/operator/test/journey_action_test.exs:11-57` renders each Scenario through `Fablebook.Render.render/3` and compares `LazyHTML` accessible names, with a bogus-label negative control; test passed. |
| 5 | **RECOVERY-03** — The Journey is a first-class catalog entry with its own id and route: `?view=journeys` listing, `/journeys/:journey_id` detail, overview cards, and a childless sidebar Journeys group above Screens with `aria-current`. | ✓ VERIFIED | `lib/fablebook/book_live.ex:544-673,694-773,1581-1597`; route `hosts/operator/lib/operator_host.ex:152`; tests `journey_catalog_test.exs:77-125`; cardinality `test/fablebook/book_live_cardinality_test.exs:44-145` proves 0/1/3 and the single current cue. |
| 6 | **RECOVERY-03** — The host-session `journey_previews` map is removed everywhere; `journey_steps/1` and `.journey-step-gap` are deleted; the Story route renders `Available states` with no step ids; the shipped `FablebookJourneySteps` hook asset is retained. | ✓ VERIFIED | `grep -rn journey_previews lib hosts` → none; `grep -rn journey-step-gap lib` → none; `grep -c phx-hook lib/fablebook/book_live.ex` → 2 (`FablebookCopyScenario`, `FablebookCanvas`); `journey_catalog_test.exs:10-30`; asset-content contract stays in `mix ci`. |
| 7 | **RECOVERY-03** — The Book is titled `Logistify`; the recorded manifest is regenerated; no stale title remains; ADR 0021's enforced `test/contract/**`/`test/planning/**` table is untouched and the title-pin sequencing deviation is recorded. | ✓ VERIFIED | `hosts/operator/storybook/operator_book.ex:7`; `mix fablebook.manifest --check` → "Manifest is current"; `git grep 'Logistify operator console'` → none; `git diff main...HEAD -- test/contract test/planning` → empty; Q48 in `.planning/intent/OPEN-QUESTIONS.md:78` records the accepted deviation and `INT-20261222-01` records the rename. |
| 8 | **EVID-01** — The operator-host `e2e` leg proves the catalog chrome, Journeys listing, five-step detail, five frames, driver and board geometry, 320px fit, `document.fonts.ready`, and zero console/page errors; the receipt is a hosted exact-head CI run. | ✓ VERIFIED | `hosts/operator/test/operator_browser_test.exs` (13 browser tests, no sleep/`setTimeout`/`async: true`/`bypass_csp`; `assert_no_errors/0` at :485); hosted run `https://github.com/szTheory/fablebook/actions/runs/51223694271` at head `cb745d5ef7110d8dc114ca203c7c5b37b0230503`, `conclusion: success`, `e2e` job 2m16s, `ci-gate` success — verified with `gh run view` and `gh pr view 194`. |
| 9 | **EVID-02 (prepared artifact)** — `31-UAT.md` records the eight named routes and viewports, the five-question adversarial pass, a canon-caught-issues table with actual findings only, the `assumed`/`proposal` confirmation prompt, a not-run ledger, local screenshots outside git, and no accepted visual baseline. | ✓ VERIFIED | `31-UAT.md:63-164`; all eight routes present; `git ls-files` shows no review screenshots; `grep` finds no `not-run` row recorded as pass; no baseline/snapshot files added by this phase. |
| 10 | **EVID-02 (performed)** — The owner reviews the showcase at the exact head and confirms or leaves the nine `assumed`/`proposal` canon entries. | ? HUMAN NEEDED | `31-UAT.md` frontmatter `owner_review: not-run`; the not-run ledger records both items as pending owner judgment/authority. See Human Verification Required. |

**Score:** 9/10 truths verified (0 present, behavior-unverified; 1 human-needed)

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `lib/fablebook/catalog.ex` | `journeys` field, `@type journey()`, fail-closed `resolve_journeys/2` | ✓ VERIFIED | Field documented at module doc; type at :50-66; resolver :1058-1439; wired in `build_raw/2` :189,199. |
| `lib/fablebook/canon/entry.ex` | `key_lines` struct/type/assignment | ✓ VERIFIED | :20,27,53; populated from parsed frontmatter and asserted. |
| `hosts/operator/design/product/journeys/dispatcher-recovery.md` | Five story-qualified steps, actions, provenance | ✓ VERIFIED | :1-30 matches the UI-SPEC order; step 5 has no action. |
| `lib/fablebook/book_live.ex` | Detail action/view, listing, childless sidebar, overview | ✓ VERIFIED | :544-773, :1235-1236, :1357-1382, :1581-1597. |
| `hosts/operator/lib/operator_host.ex` | `/journeys/:journey_id` route before `*rest` | ✓ VERIFIED | :152 inside the `live_session`. |
| `hosts/operator/storybook/operator_book.ex` | `Logistify` title | ✓ VERIFIED | :7. |
| `hosts/operator/test/fixtures/manifest/index.json` | Regenerated manifest | ✓ VERIFIED | `mix fablebook.manifest --check` → current. |
| `hosts/vanilla/test/fixtures/long_names_canon/**` | Test-only long-title canon | ✓ VERIFIED | Valid scheme, tokens, provenance; `long_names_canon_test.exs` 5 passed. |
| `hosts/vanilla/lib/vanilla_web/router.ex` | Detail route before `*rest`; `VanillaWeb.Book.Session` | ✓ VERIFIED | :42-44 and :104-106; preview plug removed. |
| `hosts/operator/test/operator_browser_test.exs` | Full showcase browser proof | ✓ VERIFIED | 13 browser tests; hosted `e2e` green. |
| `assets/css/fablebook.css` / `priv/static/fablebook.css` | Journey chrome, byte-identical | ✓ VERIFIED | `cmp` → identical; no Signal hex; no inline style. |
| `bin/verify_operator_host` | Dispatches `journey_action_test` and `journey_catalog_test` | ✓ VERIFIED | Both files in the explicit lists. |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `hosts/operator/design/product/journeys/dispatcher-recovery.md` | `lib/fablebook/catalog.ex` | `resolve_journeys/2` indexes built Scenarios by `{story_id, scenario_id}` | ✓ WIRED | `canon_test.exs:159-171` resolves all five Scenario ids. |
| `lib/fablebook/canon/entry.ex` | `lib/fablebook/catalog.ex` | `entry.key_lines` supplies `details.line` | ✓ WIRED | `entry_test.exs:36-37`; resolver error tests assert `file`/`line`/`fix`. |
| `hosts/operator/test/journey_action_test.exs` | `hosts/operator/storybook/driver_app.ex` / `dispatch_board.ex` | `Fablebook.Render.render/3` + `LazyHTML` accessible names | ✓ WIRED | Action test passes with a negative control. |
| `lib/fablebook/book_live.ex` | `lib/fablebook/catalog.ex` | `catalog.journeys` and `catalog.canon.entries` | ✓ WIRED | Detail/listing render from those assigns; no second design-directory read. |
| `hosts/operator/lib/operator_host.ex` | `lib/fablebook/book_live.ex` | `live ... :journey_detail` | ✓ WIRED | Route declared; detail test returns 200. |
| `hosts/operator/storybook/operator_book.ex` | `hosts/operator/test/fixtures/manifest/index.json` | `mix fablebook.manifest` | ✓ WIRED | `--check` current. |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|--------------------|--------|
| Journey detail title/body/status/steps | `@selected_journey` | `catalog.journeys` ← `resolve_journeys(canon.entries, stories)` | Yes | ✓ FLOWING |
| Job title / persona `who` | `@selected_journey.job_id` / `provenance_ids` | `catalog.canon.entries` by kind/id, raw-id fallback | Yes | ✓ FLOWING |
| Step Scenario link and frame | `step.scenario` | `index_scenarios(built stories)` | Yes | ✓ FLOWING |
| Frame `src` | `canvas_src(@canvas_signer, canvas_path(@book_info, step.scenario))` | Host canvas route | Yes | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Canon resolver, integration and cardinality | `mix test test/fablebook/catalog_test.exs test/fablebook/canon/catalog_integration_test.exs test/fablebook/canon/entry_test.exs test/fablebook/book_live_cardinality_test.exs` | 68 passed | ✓ PASS |
| Operator Journey detail/listing/actions/canon | `cd hosts/operator && MIX_ENV=test mix test test/journey_catalog_test.exs test/journey_action_test.exs test/canon_test.exs --warnings-as-errors` | 29 passed | ✓ PASS |
| Vanilla long-title canon | `cd hosts/vanilla && MIX_ENV=test mix test test/vanilla_web/long_names_canon_test.exs --warnings-as-errors` | 5 passed | ✓ PASS |
| Manifest current after rename | `cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check` | Manifest is current | ✓ PASS |
| Hosted showcase browser proof | `gh run view 51223694271 --json headSha,conclusion,jobs` | `success` at `cb745d5`; `e2e` 2m16s; `ci-gate` success | ✓ PASS |

**Recorded local evidence not re-run in this verification (hosted run is the receipt):** `mix ci` 1500, `bin/verify_operator_host` 136, `bin/verify_vanilla_host` 55, `bin/verify_e2e` vanilla 11 / operator 13. These are recorded in the SUMMARY/UAT and superseded by the green hosted run at the exact head.

### Probe Execution

N/A — this is a UI/canon phase, not a migration or CLI phase; no `scripts/*/tests/probe-*.sh` exists and the phase declares no probes. The browser `e2e` leg is the equivalent runtime proof and is recorded above.

### Test Quality Audit

| Test File | Linked Req | Active | Skipped | Circular | Assertion Level | Verdict |
|-----------|-----------|--------|---------|----------|-----------------|---------|
| `hosts/operator/test/journey_catalog_test.exs` | RECOVERY-02, RECOVERY-03 | 5 | 0 | No | Behavioral | PASS |
| `hosts/operator/test/journey_action_test.exs` | RECOVERY-02 | 3 | 0 | No | Behavioral (negative control) | PASS |
| `test/fablebook/catalog_test.exs` | RECOVERY-01 | 8 journey cases | 0 | No | Value/error-detail | PASS |
| `test/fablebook/book_live_cardinality_test.exs` | RECOVERY-03 | 3 | 0 | No | Value (0/1/3) | PASS |
| `hosts/operator/test/operator_browser_test.exs` | EVID-01 | 13 | 0 | No | Behavioral (computed geometry/fonts/errors) | PASS |
| `hosts/vanilla/test/vanilla_web/long_names_canon_test.exs` | RECOVERY-03 | 5 | 0 | No | Behavioral | PASS |

**Disabled tests on requirements:** 0 → no blocker.
**Circular patterns detected:** 0 → no blocker.
**Insufficient assertions:** 0.

### Decision Coverage

No trackable decisions in CONTEXT.md (`check.decision-coverage-verify` returned `skipped: true`, `total: 0`, `honored: 0`, `not_honored: []`).

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| RECOVERY-01 | 31-01 | Canon journey linked to `job-dispatcher`, driver persona provenance, five story-qualified steps, build fails on a missing Scenario. | ✓ SATISFIED | Truths 1-2; resolver tests passed. |
| RECOVERY-02 | 31-01, 31-02 | Five steps with real Scenarios, zero gaps, actions with matching accessible names, honestly terminal read step. | ✓ SATISFIED | Truths 3-4; detail test and action test passed. |
| RECOVERY-03 | 31-02, 31-03, 31-04 | First-class entry with its own id/route, steps linked to Scenarios, sidebar separates Screens from Journeys, `journey_previews` removed, contract-test rename rule honored. | ✓ SATISFIED | Truths 5-7; no contract/planning edits; Q48 recorded. |
| EVID-01 | 31-05 | Operator-host `e2e` proves catalog/board/driver/Journey with geometry, fonts and zero errors; hosted exact-head receipt. | ✓ SATISFIED | Truth 8; hosted run 51223694271 green at `cb745d5`. |
| EVID-02 | 31-05 | Owner reviews named routes/viewports, records canon-caught issues, confirms `assumed`/`proposal` entries; no baseline auto-accepted; unrun is `not-run`. | ? NEEDS HUMAN | Truth 9 (record prepared) VERIFIED; truth 10 (review performed) is `not-run` and awaits the owner. |

No orphaned requirements: every ID mapped to Phase 31 appears in a plan's `requirements` field.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| — | — | No `TBD`/`FIXME`/`XXX` debt markers in changed source files | — | None |
| — | — | No `TODO`/`HACK`/`PLACEHOLDER`/`coming soon` in changed source files | — | None |
| — | — | No stub returns, hardcoded-empty props, or unwired artifacts in the Journey path | — | None |
| — | — | Zero Signal hex in `assets/css/fablebook.css`; no `style=`/`<style>` in `book_live.ex` | — | None |
| — | — | No review screenshots tracked; no visual baseline added | — | None |

**Warnings (non-blocking):**
- `31-UAT.md` frontmatter and hosted-receipt table still cite the pre-review head `fcb2d9f` and run `51216671282`. The final reviewed head `cb745d5` has its own green hosted run (`51223694271`), verified directly, but that final receipt is not transcribed into `31-UAT.md`. This does not fail EVID-01 (the receipt exists and is green), but the phase artifact is one review round stale.
- `31-UAT.md`'s not-run ledger does not carry the `.planning/VERIFICATION.md` `class` label (`judgment`/`authority`); this report supplies them.

### Human Verification Required

#### 1. Owner visual review of the showcase

**Test:** Open the eight named routes at their listed viewports from the exact-head checkout (`cb745d5`) and review the Journeys listing, the Journey detail, Foundations and the board/driver screens.
**Expected:** The owner can tell what Fablebook is, what the current Book is, what is selected and where the UI renders; the first viewport shows useful content; navigation and copy follow Book → Journey → Scenario; the neutral chrome stays out of the Canvas; keyboard order, focus, wrapping, empty and error states are clear. The owner confirms or leaves each `assumed`/`proposal` entry on Foundations, the Journeys listing and the Journey detail.
**Why human:** Visual and product judgment plus owner authority; the automated structural and browser checks already passed and cannot decide whether the showcase is acceptable or confirm canon status.
**Class:** judgment

#### 2. Owner confirmation of the nine `assumed`/`proposal` canon entries

**Test:** Confirm or leave each of the nine entries listed in `31-UAT.md`.
**Expected:** Each entry is confirmed (recorded in the canon entry status or an intent source) or explicitly left as `proposal`; the outcome is never invented in the UI.
**Why human:** Owner authority; ADR 0012 keeps agent-written entries `proposal` until a person confirms them.
**Class:** authority

### Gaps Summary

No automated gap blocks the phase goal. The Journey is a real canon entry, resolves fail-closed to five built Scenarios, renders as a first-class listing and detail with zero gaps and honestly terminal copy, and the whole showcase is proven in a real browser at a hosted exact head (`cb745d5`, run `51223694271`, `e2e` 2m16s). The two review rounds' findings (UI: duplicated numbering, mobile dead band, missing active cue, `scroll-margin-top`; code: unvalidated step strings, terminal-action dead anchor, sidebar ordering, unreachable branch, formatting) are fixed in `e23e8ac` and `cb745d5`.

The remaining phase-goal clause — "the owner reviews it" — is `not-run`. `31-UAT.md` prepares every artifact (eight routes/viewports, 15 local screenshots outside git, adversarial pass, canon-caught issues, confirmation prompt, not-run ledger) but does not perform the owner's judgment. Per `.planning/VERIFICATION.md`, that is an irreducible `judgment`/`authority` hand-off, not a gap, so the phase is `human_needed`, not `gaps_found` and not `passed`.

---

_Verified: 2026-12-23T02:08:44Z_
_Verifier: Claude (gsd-verifier)_

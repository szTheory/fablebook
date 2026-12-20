# Milestone history

## v0.18 Chrome Asset Delivery (Shipped: 2026-12-20)

**Phases completed:** 2 phases, 9 plans, 23 tasks

**Key accomplishments:**
- ADR 0005, ADR 0003 and ADR 0019 now record the authored-asset drift check, the digest-addressed placement-CSS channel and the hook-registration notice before implementation lands
- Two contract tests now stay green before either shipped asset exists and become strict exactly when `mix.exs` lists them, while the Book finder tolerates the future session MFA and asset `get` routes.
- The UI catalog's chrome CSS now lives as an authored `assets/css/fablebook.css` copied byte-for-byte to `priv/static/fablebook.css`, guarded by a content contract and a drift test, with the operator host stylesheet untouched.
- Both shipped assets now travel end-to-end from committed bytes through `Fablebook.Assets`, the digest routes and the session MFA to nonce'd `BookLive` tags, with the three-hook classic bundle as the single source of truth and exactly the two assets in the package.
- `csp_nonce_assign_key` is now a validated router option threaded through both session MFAs, proven end to end to place a host-configured nonce on the stylesheet link and the classic script.
- Vanilla consumes the shipped hook bundle and a real Chromium proof asserts the shipped stylesheet's computed chrome, all three hook mounts and zero console/page errors.
- The operator host now spreads `window.FablebookHooks`, serves the shipped stylesheet and classic script from its own digest routes with one shared nonce, and carries no chrome CSS or hook copy, guarded by a new seeded-negative contract test.
- The README and usage rules now describe the shipped digest asset path, the one-line `window.FablebookHooks` merge and the three real router options, the stale ADR 0005 option list and ADR 0020 copied-hook wording are corrected, and a new docs drift contract test fails on any divergence.
- Four inherited UI-contract backstops now have automated evidence: 320px overflow, short-viewport sidebar scroll, long-name wrapping, and the expired-token plus three render-error panels, with zero/one/many cardinality and a single selection cue proved directly.

---

## v0.17 Canvas Browser Fidelity (Shipped: 2026-12-19)

**Phases completed:** 2 phases, 9 plans, 17 tasks

**Key accomplishments:**
- ci.yml shrinks from 247 to 219 lines by moving step bodies into four bin/ scripts, with every job, pin, timeout and contract test unchanged.
- phoenix_test_playwright 0.19.0 drove a real browser from the workbench to a hosts/vanilla canvas; navigation, the CSP listener and the hook mount passed, and every spike edit was reverted.
- ADR 0011 amended with the pinned `phoenix_test_playwright == 0.19.0` runner, a missing-baseline guard and the `@playwright/test` fallback, then merged to main as `4ffc0dc` after a green exact-head run.
- Host-only Playwright harness with a readiness hook and browser smoke, plus one digest-pinned `e2e` CI job that runs `bin/verify_e2e`.
- A runtime-gated nonce CSP wired through the host pipeline, the library dead render and the root layout, plus a real-browser FIDEL-03 proof of the host's parsed CSS, computed utility styles, font stack and zero violations.
- The FablebookCanvas hook absorbs same-origin link clicks and form submits and records "Would navigate to /x" on the signed topic, with browser proofs of the real ready postMessage and an independent canvas event reaching the log.
- Real-browser FIDEL-04 containment proof (failing panel, mutating canvas and a live sibling in separate documents) and the row 8 one-reload observation of the canvas iframe src.
- The eight v0.16 browser-proof rows settled with hosted evidence, the host README and ADR 0020 test-only wiring record, and the exact-head e2e lane measured as parallel and off the critical path.

---

## v0.16 Canvas Containment (Shipped: 2026-12-09)

**Phases completed:** 1 phases, 5 plans, 0 tasks

**Key accomplishments:**
- (none recorded)

---

## v0.15 Test-Suite Efficiency (Shipped: 2026-12-09)

**Phases completed:** 4 phases, 16 plans, 0 tasks

**Closeout:** `verified_closeout` for the phases (Phases 18 to 21 verification passed, each with an exact-head hosted run); the scoped audit is `tech_debt` with 8/8 requirements, 4/4 phases, 5/5 integration checks and 5/5 flows and no blockers, listed in the [v0.15 audit](milestones/v0.15-MILESTONE-AUDIT.md). Known verification overrides: 0 newly acknowledged, 9 carried forward (suppressed by earlier closes). No release, tag push, Hex publish or version bump occurred.

**Key accomplishments:**
- Phase 18 replaced the wall-clock assertions in `RedactTest`, `CatalogPerformanceTest`, `MarkupTest` and `EntitiesTest` with deterministic reductions budgets, each with a failing control, and recorded a disposition for every tight deadline in `test/**` and `hosts/*/test/**` (SUITE-01, SUITE-02, SUITE-08).
- Phase 19 memoized `verify_receipt_lines!` through `Fablebook.Test.Memo` with a content-digest key; warm `assert_receipt!` fell from 6.60 s to 1.19 s on core (6.53 s to 1.35 s on floor) and every rejection still reaches the real verifier. The ranked cost profile and Muex blind-spot review name each candidate trim (SUITE-03, SUITE-04).
- Phase 20 made `ci_shape_test` accept a conditional `lint` job with in-memory controls, made `HexPublishTest` and `IntentTest` cheaper with the same assertions, and merged one duplicate test against a parity record; Muex floors and goldens held (SUITE-05).
- Phase 21 added a fast `lint` job to `ci.yml` (247 lines, every gate, lane and job kept) and measured it: a Credo error fails in a median 40 s, a format error in 36 s (SUITE-06, SUITE-07).
- The hosted critical path did not shrink: median 319 s against 273 s for v0.14, inside the 293 to 321 s range of same-era runs without lint, so no saving is claimed; lint adds about 37 s of runner time per run.

**Stats:** 4 phases, 16 plans, 8 requirements (SUITE-01 to SUITE-08), delivered through PRs #146 (milestone start and Phase 18), #147 and #149 (Phase 19), #150 and #151 (Phase 20) and #152 and #157 (Phase 21), from selection on 2026-12-06 to the Phase 21 closeout on 2026-12-09.

**Git range:** `731fa2d` (Phase 17 merge) → `98fdb7d` (Phase 21 closeout).

---

## v0.14 CI Critical Path (Shipped: 2026-12-06)

**Phases completed:** 3 phases, 10 plans, 0 tasks

**Closeout:** the scoped audit is `tech_debt` with 5/5 requirements, 6/6 wired connections and no blockers, listed in the [v0.14 audit](milestones/v0.14-MILESTONE-AUDIT.md). No release, tag push, Hex publish or version bump occurred.

**Key accomplishments:**
- Phase 15 recorded eleven exact-head `core` and `floor` durations (floor maximum 14:55 against its 15-minute timeout, 5 s of headroom) and memoized the tier-sweep derivations in `test/support/memo.ex` with every negative control unedited (CIPATH-01, CIPATH-02).
- Phase 16 split `TierSweepTest` into four modules with the same 76 tests (109 in the file) and a proven parity record, and the CI shape pin accepts the partition-ready commands (CIPATH-03).
- Phase 17 ran `core` and `floor` as a pinned 4-leg `--partitions` matrix with every gate kept and `ci.yml` at 243 lines; median critical path 4:33 against 11:21 before, a 6:48 saving (CIPATH-04, CIPATH-05).
- Next bottleneck named: floor leg 3 (operator host check plus a quarter of the suite), 1.57x headroom under its 10-minute literal.

---

## v0.13 Fresh-Host Consumer Proof (Shipped: 2026-12-05)

**Phases completed:** 1 phases, 4 plans, 0 tasks

**Closeout:** `verified_closeout` for the phase (verification passed 5/5, security SECURED 15/15, Nyquist compliant); the scoped audit is `tech_debt` with 4/4 requirements, 12/12 wired connections and no blockers, listed in the [v0.13 audit](milestones/v0.13-MILESTONE-AUDIT.md). No release, tag push, Hex publish or version bump.

**Key accomplishments:**
- `hosts/vanilla`: literal `phx.new 1.8.16 --no-ecto --no-mailer` output hand-wired with the Fablebook mount, `compilers` entry and `storybook/` path, a Book and `header` and `icon` Stories, its own lockfile, warning-free dev and test compile (QA-04).
- `bin/smoke_consumer` generates a fresh host, renders and bundles a Scenario with `mix fablebook.bundle`, asserts a "no-browser" `bundle.json`, and reports `not-run` steps in its verdict (LLM-01).
- Install and Authoring in `README.md` and `usage-rules.md`, drift-tested against `hosts/vanilla` (DOCS-01).
- `ci.yml` back to 230 lines with every gate, lane and job kept: shared `bin/verify_operator_host`, a vanilla compile check in `core`, and a corrected mutation label (CI-01).
- First hosted Muex run found and fixed two latent nightly defects; five-lens CI efficiency fan-out recorded for the next milestone.

---

## v0.12 Library Scenario Bundle (Shipped: 2026-12-05)

**Phases completed:** 1 phases, 5 plans, 0 tasks

**Key accomplishments:**
- (none recorded)

---

## v0.11 Controls and URL State (Shipped: 2026-12-04)

**Phases completed:** 1 phases, 4 plans, 9 tasks

**Closeout:** `verified_closeout`; the scoped audit records 4/4 requirements, 1/1 phase, 6/6 wired paths, and 4/4 flows, with zero scoped blockers. Its `tech_debt` status preserves the accepted unobserved viewport check and nine earlier acknowledgements.

**Delivery:** Phase 12 shipped through PR #120, reviewed head `695f738fe716ec09c8a73f23b7484f5aa6abb8d1`, after exact-head hosted CI [47460596093](https://github.com/szTheory/fablebook/actions/runs/47460596093), and squash-merged as `de4492fe19618bd8d7c14580dc7d88a8c686c2f1`. The merge tree matches the reviewed tree; no redundant full main workflow was dispatched.

**Archive closeout:** Phase 12 evidence, the audit, roadmap and requirements are archived under `milestones/`. Archive PR #121 reviewed head `2d98f64deed39128c0379b48e586105e9231adf2` passed exact-head CI [47466034011](https://github.com/szTheory/fablebook/actions/runs/47466034011) and merged as `3261cedeecfe5a332f9997f43cf6a47d50e9561d`; the merged tree matches the tested tree. Main CI [47467439211](https://github.com/szTheory/fablebook/actions/runs/47467439211) passed. Release-please run [47467439241](https://github.com/szTheory/fablebook/actions/runs/47467439241) succeeded with publishing skipped. The local annotated `v0.11` tag points to the archive merge and is unpushed. The accepted responsive Inspector/Canvas/media and long-content check remains unobserved; no visual pass is claimed and no further UAT action is pending. The final closeout receipt and CI efficiency review are recorded in [v0.11-CLOSEOUT.md](milestones/v0.11-CLOSEOUT.md) and [CI-PERFORMANCE.md](CI-PERFORMANCE.md).

**What's next:** No next milestone is selected. Preserve the wider guard, Walking Skeleton, candidate, implementation, R9, SEC-04, `act`, release and deployment stops.

**Key accomplishments:**
- Compiled Scenario declarations now drive safe typed controls that update the selected Canvas while preserving invalid drafts.
- Canonical URL state now restores the selected Scenario, typed overrides, and validated view settings through reload and LiveView navigation.
- The Inspector now copies safe Draft Scenario source from accepted values and gives clear clipboard success or failure feedback.
- Hostile URL and control input now has real-boundary property coverage, fail-first Credo-ban checks, and independent Cast and URLState mutation floors.

---

## v0.10 Render Seam, Rules and Generated Tests (Shipped: 2026-12-04)

**Delivered:** The host Canvas, generated tests, strict rules and deterministic local Manifest now share compiled Scenario identity and preserve explicit evidence limits.

**Phases completed:** 1 phases, 5 plans, 14 tasks

**Closeout:** `verified_closeout`; the scoped audit records 6/6 requirements, 1/1 phase, 6/6 wired paths, and 4/4 flows, with zero blockers. Its `tech_debt` status preserves historical evidence and carried acknowledgements without reopening implementation.

Known verification overrides: 0 newly acknowledged, 9 carried forward from earlier closes (see STATE.md Deferred Items).

**Delivery:** Phase 11 shipped through PR #117, reviewed head `b4f108fc8b9a9c8eef251325a631d76fd5029790`, after exact-head hosted CI [47251706305](https://github.com/szTheory/fablebook/actions/runs/47251706305), and merged as `1b4386219d4639b983770eac4851b27afa6fa31a`. Full CI on the merged main commit passed in [47253782693](https://github.com/szTheory/fablebook/actions/runs/47253782693). The Phase 10 prerequisite binding was repaired through PR #116 before this phase.

**Archive closeout:** PR #118 reviewed head `3b5f0093ffa4346bc7b92e9113701442d25e5f41` passed exact-head CI [47258759428](https://github.com/szTheory/fablebook/actions/runs/47258759428) after the cancelled floor job alone was rerun within the existing 15-minute limit, then merged as `d4b5487e6315f81eef614db7989d6605366d75f6`. Post-merge main CI [47262430599](https://github.com/szTheory/fablebook/actions/runs/47262430599) passed. The annotated `v0.10` tag points to that merge locally and was not pushed. Release-please's publish job was skipped; its existing PR #21 was left untouched. See the [closeout receipt](milestones/v0.10-CLOSEOUT.md).

**Key accomplishments:**
- Compiled Scenarios now render through one Canvas and detached path, with typed evidence boundaries and stable content comparison.
- Compiled declaration evidence now feeds bounded rules whose strictness and Waivers cannot hide missing render proof.
- Compiled Scenarios now produce named ExUnit cases and mount through an independent LiveView fixture on both pinned host lanes.
- A compiled Catalog now produces stable local Manifest files, and the operator Mix task detects stale output without rewriting it.
- The failed-shipment Scenario now carries matching provenance through generated tests, Manifest, and Bundle, and both Dispatcher states are verified in the live Canvas iframe.

**Stats:** 49 files changed, 7,591 insertions and 129 deletions from the delivered Phase 10 prerequisite baseline to the Phase 11 merge; 1 phase, 5 plans, and 14 tasks. The bounded scope ran from approval on 2026-12-03 to merged delivery on 2026-12-04.

**Git range:** `32fc982` → `1b43862` (Phase 10 prerequisite fix through Phase 11 delivery).

**What's next:** No next milestone is selected. Future work remains directional until typed prerequisites pass and the owner chooses a bounded scope.

---

## v0.9 Story Model and Catalog (Shipped: 2026-12-03)

**Phases completed:** Phase 10, five plans and 15 tasks. All scoped requirements passed. No new verification override was needed.

- Authors can compile typed Stories and inspect deterministic Scenarios by stable URL. The Catalog reloads with changes and shows only declared values for components without Stories.
- The owner accepted the focused Dispatcher Screen with selectable states and the ordered Dispatcher recovery Journey with two rendered steps and three explicit preview gaps.
- The operator Canvas and fixed bundle retain their parity and development-only boundary. Both supported CI lanes and the LiveView canary passed on the reviewed head of [PR #114](https://github.com/szTheory/fablebook/pull/114).

[Closeout](milestones/v0.9-CLOSEOUT.md) · [archive](milestones/v0.9-ROADMAP.md) · [requirements](milestones/v0.9-REQUIREMENTS.md) · [audit](milestones/v0.9-MILESTONE-AUDIT.md)

---

## v0.8 Fixed Logistify Scenario Bundle (Shipped: 2026-12-01)

**Phases completed:** Phase 9 (1 phase, 3 plans, 7 tasks)

**Closeout:** `override_closeout`; the scoped audit is `tech_debt` with 5/5 requirements, 1/1 phase, 1/1 integration, and 3/3 end-to-end flows satisfied; no scoped blockers.

Known verification overrides: 1 newly acknowledged, 8 carried forward from a prior close (see STATE.md Deferred Items). The new acknowledgement records medium advisories on the existing floor dependency pins `phoenix_live_view` 1.2.9 and `plug` 1.20.3; the pins remain unchanged.

**Delivery:** Phase 9 was delivered through PR #110, reviewed head `d7968d5ebd74d2ab8e82c4bfca9b977c32636ac2`, after green exact-head hosted CI [46686867353](https://github.com/szTheory/fablebook/actions/runs/46686867353), and squash-merged as `941e670c60bfcffbd084e2ecc228b37e159365b1`. Post-merge main CI [46689183116](https://github.com/szTheory/fablebook/actions/runs/46689183116) passed. Archive closeout PR [#112](https://github.com/szTheory/fablebook/pull/112), final head `f5c586597a87bdfb81a156d89008808fa59b1c7a`, passed exact-head hosted CI [46702713146](https://github.com/szTheory/fablebook/actions/runs/46702713146), was squash-merged as `1d2916f64089636d0ad190796443d0ee4382a1d6`, and passed post-merge main CI [46705515722](https://github.com/szTheory/fablebook/actions/runs/46705515722). The annotated `v0.8` tag points to the closeout merge locally and remains unpushed.

**Key accomplishments:**
- A fixed, source-pinned operator Scenario bundle now shares the Canvas renderer and publishes a sanitized Markdown/JSON pair under the local operator build directory.
- The approved required `:scenario` map declaration now drives the bundle Contract, and the sanitized render digest and clean-run bytes are protected by focused tests and a reviewed Markdown golden.
- The local operator command is documented, both host lanes include bundle tests, and clean production builds prove the Book and bundle entry point stay out of production.

**Known non-blocking debt:** Plan-summary `requirements-completed` metadata remains empty despite the manual cross-check against phase verification and task coverage; the source-only UI review records three advisory presentation follow-ups; the locked floor pins have medium advisories. The audit preserves all three items and records no scoped gaps.

**Stats:** 35 files changed in the delivery diff from v0.8 activation to Phase 9 merge; Elixir files changed by +1,630/-48 lines, including tests. One phase, 3 plans, 7 tasks. Five days from activation (2026-11-26) to merged delivery (2026-12-01).

**Git range:** `7d4ff2a` → `941e670`

See [v0.8 closeout](milestones/v0.8-CLOSEOUT.md), [archive roadmap](milestones/v0.8-ROADMAP.md), [requirements](milestones/v0.8-REQUIREMENTS.md), [audit](milestones/v0.8-MILESTONE-AUDIT.md), and [phase evidence](milestones/v0.8-phases/).

**What's next:** No next milestone is selected. Future scope remains directional until its typed prerequisites pass and the owner chooses a bounded milestone.

---

## v0.7 First Inspectable Book (Shipped: 2026-11-26)

**Phases completed:** Phase 8 (1 phase, 6 plans, 15 tasks)

**Closeout:** `override_closeout`; scoped audit status is `tech_debt` with 8/8 requirements, 1/1 phase, 1/1 integration, and 5/5 end-to-end flows satisfied; no scoped blockers.

Known verification overrides: 1 newly acknowledged, 7 carried forward from prior closes (see STATE.md Deferred Items). The new acknowledgement is the dormant agent CLI/API seed; the seven existing acknowledgements remain unchanged.

**Delivery:** Phase 8 was delivered through PR #106, reviewed head `4f6648234530cff9de65a09fa7aa370aa4151b43`, after green exact-head hosted CI [45756117110](https://github.com/szTheory/fablebook/actions/runs/45756117110), and squash-merged as `3cb5a52bf7faf97ba5fb2c38783a58ebe116b413`. Post-merge main CI [45757588558](https://github.com/szTheory/fablebook/actions/runs/45757588558) passed. The paired release-please run [45757588572](https://github.com/szTheory/fablebook/actions/runs/45757588572) completed successfully with its publish job skipped; no package release or deployment occurred.

**Key accomplishments:**
- Reproduced seven pinned public source repositories and verified the minimal cited Logistify excerpt capsule before creating Book content.
- Hardened the literal-only Book mount contract, kept its implementation and contract test in separate PRs, and passed development/test inclusion plus clean and reachable-negative production controls.
- Delivered the fixed operator Book through the compiled Story/Scenario catalog, stable navigation, and same-origin Phoenix host Canvas.
- Closed the approved Canvas footer and catalog accessibility/layout gaps while preserving the owner's accepted browser baseline.
- Recorded the CI/CD speed and resource-hygiene policy in durable project instructions; measured exact-head and post-merge CI and found no safe coverage-preserving workflow change from these runs.

**Known non-blocking debt:** Nyquist validation is partial; the UI audit retains two low-level layout/target warnings and a token ambiguity; the Canvas JavaScript ready/failure transition has owner-accepted Chrome evidence but no automated transition test; a pre-merge summary note and one summary metadata omission remain documented.

**Stats:** The delivery diff from the v0.7 activation base contains 102 files, 7,967 insertions, and 344 deletions; Elixir changes total +2,432/-69 lines. Five days elapsed from activation on 2026-11-21 to merged delivery.

See [v0.7 closeout](milestones/v0.7-CLOSEOUT.md), [archive roadmap](milestones/v0.7-ROADMAP.md), [requirements](milestones/v0.7-REQUIREMENTS.md), [audit](milestones/v0.7-MILESTONE-AUDIT.md), and [phase evidence](milestones/v0.7-phases/).

**What's next:** No next milestone is selected. The v0.7 exception expired at closeout. Future scope begins with recommendation-first research and owner selection after typed prerequisites pass.

---

## v0.6 Guard Scope Reconciliation (Shipped: 2026-11-20)

**Phases completed:** Phase 7 (1 phase, 5 plans, 12 tasks)

**Closeout:** `override_closeout`; scoped audit status is `tech_debt` with 4/4 requirements, 1/1 phase, 1/1 integration, and 1/1 evidence flow satisfied; no scoped blockers.

Known verification overrides: 3 inherited v0.1 deferred items newly acknowledged for carry-forward; 4 acknowledgement records carried forward from earlier closes. All three v0.1 items remain unresolved. The 01.1-01 legacy table row was represented as a bullet with its item, evidence URL, and rationale intact so the canonical writer could record the acknowledgement.

**Key accomplishments:**
- Reconciled all 226 saved identity rows on both lanes, recorded the proposed CN-002–CN-006 family and complete complements, and preserved the limits of the unavailable historic whole-library inventory.
- Reviewed and approved the ten-entry source schedule; recorded bounded source/caller/delegate observations, explicit no-retry gaps, refreshed sizing, and the owner-decision boundary.
- Applied only the owner-authorized `phoenix_live_view` 1.2.13-to-1.2.14 lock update, with no new package; refreshed and reviewed core evidence while retaining the accepted floor evidence unchanged.
- Delivered Phase 7 through PR #96 after green exact-head hosted CI; post-merge main CI also passed. Candidate remains null, implementation unauthorized, and the aggregate gate remains open.
- Preserved all wider safety stops and recorded that no Fablebook catalog, applied brand canon, Books, Logistify scenarios, or runnable demos were built.

**Archive closeout:** The archive delivery is tracked by [PR #97](https://github.com/szTheory/fablebook/pull/97); exact-head checks and merge history are visible there. The annotated local `v0.6` tag points to its merge and remains unpushed. See [v0.6 closeout](milestones/v0.6-CLOSEOUT.md) and [archive](milestones/v0.6-ROADMAP.md).

**What's next:** No next milestone is selected. The owner chooses a future bounded scope after its typed prerequisites pass; the [rolling product roadmap](references/PRODUCT-ROADMAP.md) is directional, not approved executable scope.

---

## v0.5 Bounded EX-177 Provenance Follow-through (Shipped: 2026-11-19)

**Delivered:** Exactly four reviewed EX-177 source/caller observations and their saved provenance are machine-readable; the exact 9,712-row complement and all existing safety stops remain preserved.

**Phases completed:** Phase 6 (1 phase, 1 plan, 1 task)

**Closeout:** `override_closeout`; scoped audit status is `tech_debt` with 1/1 requirement, 1/1 phase, 1/1 integration, and 1/1 evidence flow satisfied; no critical gaps.

Known verification overrides: 0 newly acknowledged; 3 inherited v0.1 deferred records remain unresolved under the prior immutable-source exception; 4 acknowledgement records from earlier closes remain carried forward.

**Key accomplishments:**
- Four reviewed EX-177 source/caller observations are machine-readable, with the 9,712-row complement and all existing stops preserved.
- Added a standard-library checker that validates lane facts, exact membership, the pending complement, and preserved stops while keeping Phoenix source paths as values.
- Delivered Phase 6 through reviewed PR #93 with green exact-head hosted CI; separately merged test compatibility PR #94 with green hosted CI.
- Archived the complete phase evidence and audit without changing historical Phase 4/5 evidence or the three inherited v0.1 deferred records.

| Delivery | PR | Reviewed head | Merged commit | Exact-head CI |
|---|---:|---|---|---|
| Phase 6 | [#93](https://github.com/szTheory/fablebook/pull/93) | `3970a381945cfcf63eb69c456a5b2a7465d8352d` | `b8852ac22aac1cb2b8151d85b189889ca0774aa8` | [44589600030](https://github.com/szTheory/fablebook/actions/runs/44589600030) |
| Test compatibility | [#94](https://github.com/szTheory/fablebook/pull/94) | `2165c89843837705670a5b54756705ab3eee4e0a` | `6ca51acdc00f2bfa586aea6b4d68167c7974cfec` | [44582183055](https://github.com/szTheory/fablebook/actions/runs/44582183055) |

**Archive closeout:** [PR #95](https://github.com/szTheory/fablebook/pull/95), reviewed head `860f080add7e2b0c333b2748a6d4ed0e020510aa`, squash-merged as `d5a8dc0b856e5c8223524c4fd3f849bd27c4c859` after green [hosted CI 44599528602](https://github.com/szTheory/fablebook/actions/runs/44599528602). The annotated `v0.5` tag points to this merge and remains local.

[Roadmap](milestones/v0.5-ROADMAP.md), [requirements](milestones/v0.5-REQUIREMENTS.md), [audit](milestones/v0.5-MILESTONE-AUDIT.md), [phase evidence](milestones/v0.5-phases/), and [closeout receipt](milestones/v0.5-CLOSEOUT.md).

**What's next:** No next milestone is selected; the owner chooses the next bounded scope after its typed prerequisites pass.

---

## v0.4 Guard Aggregate Reconciliation — Fablebook (Shipped: 2026-11-19)

**Phases completed:** 3 phases, 9 plans, 14 tasks

**Closeout:** `override_closeout`; scoped audit is `tech_debt` with 6/6 requirements satisfied. The historical Phase 3 pass is preserved under the approved stale-fingerprint override; the wider guard aggregate remains open.

Known verification overrides: 1 newly acknowledged stale Phase 4 gap report, 3 legacy items carried forward from the v0.2 immutable-source exception, and 3 prior writer acknowledgements still suppressed. The Phase 4 report keeps its original `gaps_found` verdict; no archived v0.1 source was changed.

**Key accomplishments:**
- Rejoined all 226 original identities on each pinned lane and preserved exact live, delivered, historical, and pending MFA partitions without selecting a candidate.
- Produced lane-pinned source, caller, and delegate provenance or explicit keyed gaps; the complete pending provenance partition remains visible and the legacy digest remains unresolved.
- Validated the Phase 4 ENV06 evidence package and stable consumer aliases; the saved `gaps_found` report is historical, and the current alias bytes match the validated generation.
- Bound exactly four EX-177 rows while preserving the 9,712-row complement. The later bounded discovery located the exact helper span and one direct caller per lane; it did not establish package-wide caller closure or consume R9.
- Delivered Phases 3–5 through reviewed, green PRs #90–#92 with exact-head hosted CI receipts. Candidate remains null; implementation remains unauthorized; the aggregate gate remains open.

| Phase | PR | Merged commit | Exact-head CI |
|---|---:|---|---|
| 3 | [#90](https://github.com/szTheory/fablebook/pull/90) | `488387b1d446f5c03bdf11bb20e7f0c1e7087b88` | [44438380336](https://github.com/szTheory/fablebook/actions/runs/44438380336) |
| 4 | [#91](https://github.com/szTheory/fablebook/pull/91) | `b1cd9b410b556608c87047bd871fa38bf954e32e` | [44451045250](https://github.com/szTheory/fablebook/actions/runs/44451045250) |
| 5 | [#92](https://github.com/szTheory/fablebook/pull/92) | `df9bba9fbf5fa6efd665e7d5bfea7e827d3035c0` | [44475714163](https://github.com/szTheory/fablebook/actions/runs/44475714163) |

[Roadmap](milestones/v0.4-ROADMAP.md), [requirements](milestones/v0.4-REQUIREMENTS.md), [audit](milestones/v0.4-MILESTONE-AUDIT.md), [phase evidence](milestones/v0.4-phases/), [closeout](milestones/v0.4-CLOSEOUT.md).

---

## v0.3 Bounded ASN.1 RTT Guard Evidence (Shipped: 2026-11-13)

**Delivered:** Source-backed static evidence for the approved three-function ASN.1 RTT slice on both pinned lanes, with review and green delivery receipts; wider safety boundaries remain open.

**Phases completed:** Phase 2 (1 phase, 5 plans, 10 tasks)

**Closeout:** `override_closeout`; scoped audit status remains `tech_debt` with 3/3 requirements and no critical gaps.

Known verification overrides: 2 newly acknowledged, 5 carried forward from the v0.2 closeout (see STATE.md Deferred Items and the closeout receipt). The six audit debt items remain recorded.

**Key accomplishments:**
- Core ASN.1 RTT evidence binds all three approved functions and direct callers to the pinned OTP archive, with independent controls and a byte-only table check.
- Floor archive citations and individual static controls now cover all three selected RTT functions, with `code/0` validated as bytes only.
- The integration contract verifies exact EX-107 lane membership, independent 3/174 and 13/164/161 partitions, and six lane-specific static controls.
- The five lane and integration outputs pass independent static-security review, with lane-correct focused checks and all wider safety stops preserved.
- The original core/floor failures remain recorded; the separately delivered prerequisite, lane ownership and bounded timeout fixes were followed by passing full suites on a PR-shaped tested tree. Candidate and merged-main delivery remain separate gates.

**Stats:**
- 86 files in the Phase 2 delivery diff, including planning and archive records; focused test/support changes were 5 files and 816 added lines.
- 1 phase, 5 plans, 10 tasks.
- One day from approved v0.3 scope (2026-11-12) to merged delivery and verification (2026-11-13).

**Git range:** PR #87 prerequisite delivery → PR #88 phase delivery and final verification closeout.

[Roadmap](milestones/v0.3-ROADMAP.md), [requirements](milestones/v0.3-REQUIREMENTS.md), [audit](milestones/v0.3-MILESTONE-AUDIT.md), [phase evidence](milestones/v0.3-phases/), [closeout](milestones/v0.3-CLOSEOUT.md).

**Post-close worktree reconciliation:** [checkout inventory and active planning path](references/WORKTREE-RECONCILIATION-2026-11-13.md).

**What's next:** `$gsd-new-milestone` — the owner chooses and defines the next bounded scope. No next milestone is selected automatically.

---

## v0.2 Guard coverage recovery (Shipped: 2026-11-11)

**Phases completed:** 1 phase, 3 plans, 6 tasks

**Closeout:** `override_closeout` for acknowledged older artifacts; scoped audit passed.

Known verification overrides: 5 newly acknowledged, 0 carried forward from a prior close (see STATE.md Deferred Items). Two writer acknowledgements and three immutable-source acknowledgements remain unresolved.

[Roadmap](milestones/v0.2-ROADMAP.md), [requirements](milestones/v0.2-REQUIREMENTS.md), [audit](milestones/v0.2-MILESTONE-AUDIT.md), [phase evidence](milestones/v0.2-phases/), [closeout and full deferrals](milestones/v0.2-CLOSEOUT.md). This completes a bounded development milestone, not a package release.

**Key accomplishments:**
- The core EX-010 row now has exact OTP source findings and independently falsifiable archive, graph, citation, and matcher-removal controls.
- OTP 27.3.4.9 floor EX-010 findings now have exact archived source authority, complete matcher equality, per-MFA removal witnesses, and falsifiable adverse controls.
- Both EX-010 exports retain source-backed callback-front dispositions with individual lane witnesses; the exact reviewed candidate passes local and hosted checks.

---

## v0.1 Legacy planning cycle (Superseded: 2026-11-11)

**Status:** SUPERSEDED — INCOMPLETE. This is an archive label for the formerly unversioned planning cycle, not a new software release or a claim that the whole product shipped.

Release infrastructure and bounded guard deliveries have merged receipts. The parent source audit, installed-scope acceptance, SEC-01 properties and future product remain incomplete. Nine historical fingerprints were stale and three reports missing at migration. Their historical claims are preserved; none is refreshed to manufacture a pass.

[Original roadmap](milestones/v0.1-ROADMAP.md), [requirements](milestones/v0.1-REQUIREMENTS.md), [state](milestones/v0.1-STATE.md), [phase evidence](milestones/v0.1-phases/), and [carry-forward register](migrations/2026-11-11-milestone-reset/CARRY-FORWARD.md). Archive hashes verify every moved file. The dirty primary checkout and its extra uncommitted evidence are preserved separately.

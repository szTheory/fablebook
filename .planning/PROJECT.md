# Fablebook

> **Precedence:** verbatim intent (`.planning/intent/sources/`) > ADR (`docs/adr/`) > REQUIREMENTS > this file. `GLOSSARY.md` is the only vocabulary. Citations: `INT-YYYYMMDD-NN` → `.planning/intent/sources/`; `ADR NNNN` → `docs/adr/`. Every requirement keeps its citations.

## What This Is

Fablebook is a Storybook-style workbench for Phoenix LiveView. It renders every real state of a UI, from a single primitive to a whole screen, through the app's own layout, CSS and hooks. It also catalogs the design system's knowledge (tokens, brand, voice, a user-facing glossary, personas and jobs) and is being built to turn authored scenarios into high-signal context bundles for LLM-assisted design. (INT-20261028-01, INT-20261028-04)

## Core Value

> **Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.**

If everything else fails, a scenario must still render with production fidelity and export an accurate context bundle. The owner keeps using phoenix_storybook until Fablebook clears `.planning/intent/CLEARANCE.md`. (INT-20261028-04)

**Design canon milestone / local slot 4 input (legacy Phase 17):** Before planning or implementing the Logistify brand canon and its three Books, read `.planning/references/logistify-brand-intake.md` (`INT-20261110-08`). Brand sourcebooks are now reproducible from the public repositories and exact commits in `brand_sources.lock.json` (`INT-20261121-01`); this does not apply them as Fablebook canon or resolve reuse rights, font/artwork rights, or name clearance.

**Product North Star:** Given a business name, brand book and industry, help a small team and its AI turn explicit personas, jobs, Journeys and vocabulary into a faithful, tested Phoenix LiveView interface. Use structured context, real renderings and repeatable checks to reduce routine steering and bring consequential design decisions to the owner with evidence. [North Star](intent/NORTH-STAR.md#from-a-brand-brief-to-a-tested-interface) · [Verbatim owner direction](intent/sources/2026-12-02-07-brand-brief-to-verified-ui.md)

## Last Completed Milestone: v0.18 Chrome Asset Delivery (Shipped 2026-12-20)

**Goal:** Ship the UI catalog's chrome CSS and the three canvas hooks from the package as committed, digest-addressed, drift-checked assets, and prove on a fresh host that the catalog renders styled with every hook mounted.

**Target features:**
- `priv/static/fablebook.css` (chrome, extracted from the operator fixture) and `priv/static/fablebook.js` (the three hooks, including Phase 24 navigation interception), served digest-addressed
- A drift check that fails CI when the committed asset differs from its source
- `csp_nonce_assign_key` as a validated router option (default `:csp_nonce`), adopted by the workbench dead render
- Both hosts consume the shipped assets with no hand copies, and a drift test proves no divergence
- `tarball_test` allows exactly the two asset paths while still denying the rest of `priv/` (its own PR, ADR 0021)
- Browser proof in the existing `e2e` lane: styled UI catalog on `hosts/vanilla`, all hooks mounted, zero console/page errors
- ADR amendments recording the delivery decision (ADR 0005 asset shape, ADR 0003 placement-CSS channel, ADR 0019 hook registration), with docs and `usage-rules.md` brought back in line

Selected in INT-20261219-04. Scope, evidence and non-goals: [recommendation](research/2026-12-19-chrome-asset-delivery-recommendation.md). Non-goals: Placement (CORE-10), static render (CORE-14), the installer (INST-01), workbench UX features, visual baselines, Firefox/WebKit, and any release, tag, publish or deployment. Placement and static render remain the next directional milestone once the delivery channel exists. Product maturity stays at Runnable demo; it is not dogfood.

**v0.18 shipped 2026-12-20 (PRs #177, #178, #179):** the package ships `priv/static/fablebook.css` and `fablebook.js` as byte-copies of the authored `assets/` sources, served at `<mount>/assets/css-:digest` and `js-:digest` with immutable caching and stale-digest 404s; the workbench and Canvas emit nonce'd link and classic script tags; `csp_nonce_assign_key` is a validated option; the drift test and tarball allowlist are in the existing `mix ci` lane. Phase 26 remains: host consumption with no hand copies, and the hosted `e2e` browser proof (ASSET-07..09).

**v0.19 is fixed by owner direction (INT-20261219-05): Logistify Showcase and Design Canon.** A `design/` canon (user-facing glossary, personas, jobs, DTCG tokens) plus the Logistify operator and driver screen set with real happy, empty, error and boundary states and the recovery Journey, cited to that canon and reviewed in the UI catalog. New reviewable UI is its exit test; Placement and static render follow the showcase.

## Current Milestone: v0.19 Logistify Showcase and Design Canon

**Goal:** Apply the pinned Logistify v1.0 brand book as a real host-owned `design/` canon, then build the Logistify operator and driver screen sets with real situations and the recovery Journey — cited to that canon and reviewed in the UI catalog. New reviewable UI is the exit test. (INT-20261219-05)

**Target features:**
- A host-owned canon (`hosts/operator/design/`) parsed by Fablebook itself: the documented strict frontmatter subset, term/persona/job/twin/rule/section/journey entries, and DTCG tokens through a compatibility profile plus a scheme/role manifest; canon-backed persona/job citation resolution.
- A Logistify product canon applied to one Book with two Sections (Operator console, Driver app): the pinned brand's terms, voice, rules, personas, jobs, tokens and the two OFL font subsets with their licenses, with the name-not-cleared notice kept; ADR 0020 records the bounded topology.
- The operator dispatch board and the driver stop, hand-over and failed-reason screens as real host-owned presentational components, carrying the source's fidelity (32 px rows, 13 px dense text, status words, mono ids; 56 px driver targets, 17 px text, 24 px address, 20 px instruction) and its declared situations.
- The recovery Journey as a first-class canon entry linked to `job-dispatcher`, rendered end to end with zero gaps and each declared action present; the terminal read step is honestly terminal.
- Foundations (tokens, type scale, glossary, persona/job cards, the eight declared contrast pairs and known source differences) and cheap canon checks in the existing lanes, plus an operator-host browser leg in the existing `e2e` job.

**Adopted scope decisions:** one Logistify Book with two Sections and one product canon (ADR 0020 amendment; the v1 three-Book split stays later); canon is Logistify-only and host-owned; the token reader uses a compatibility profile plus a scheme/role manifest rather than a strict resolver; the two OFL fonts are copied with their licenses and no logo, photo, sound or other asset is; all source-declared states per surface with reasoned Waivers; minimal Foundations, not the full CANON-05/06/07 lints, Themes, Directions or `mix fablebook.tokens`.

**Progress:** Phase 27 delivered (PR #185, merge `9a69a51`): the own-code canon parser, DTCG token profile, scheme/role manifest, brand→product layering with waivers, provenance without a runtime cache read, the real host canon, and the operator dispatch board as the opening Canvas. Phase 28 delivered (PR #186, merge `a681c41`; guard PR #188): citation existence enforcement, the coverage/orphan report, Story Sections, the Driver app canon entries, and the ten-case operator state set with a pairwise render proof. Phases 29 to 31 remain.

**Non-goals:** shipper portal, print, other twins, Placement/static render (they follow the showcase), full workbench UX, bundle-with-canon, a strict DTCG resolver, axe/sweep/visual baselines, installer, and any release, tag, publish or deployment. Product maturity moves to applied canon, Book/Scenarios and runnable demo; it is not dogfood.

## Last Completed Milestone: v0.17 Canvas Browser Fidelity

Phases 23 and 24 recovered `ci.yml` headroom and proved the Canvas in a real browser on `hosts/vanilla`: rendered-iframe fidelity under a nonce CSP, DOM isolation, navigation interception, the ready postMessage and the signed-topic event log, plus one digest-pinned `e2e` job that runs 101–133 s off the critical path. All eight requirements passed with hosted evidence; the audit is `tech_debt` with no blockers. Its material debt is the install/DX follow-up: the library emits the canvas hooks but ships no registration, the operator host's hook copy lacks the navigation interception, and the nonce assign key is hardcoded. [Audit](milestones/v0.17-MILESTONE-AUDIT.md) · [requirements](milestones/v0.17-REQUIREMENTS.md) · [roadmap](milestones/v0.17-ROADMAP.md)

## Previous Milestone: v0.16 Canvas Containment

Phase 22 made the Canvas a macro-owned route served by `hosts/vanilla`, with typed error panels for Scenario failures, a `Phoenix.Token`-signed topic, a string-only truncated event log and catch-alls (PRs #159 to #163, green exact-head CI). The audit is `tech_debt` without blockers: CTAIN-05 deferred, the CTAIN-06 security-guide clause not met (INT-20261209-06), Q47 residual accepted (INT-20261209-07), Q46 pending, and eight browser-level rows `not-run`. [Audit](milestones/v0.16-MILESTONE-AUDIT.md) · [roadmap](milestones/v0.16-ROADMAP.md) · [requirements](milestones/v0.16-REQUIREMENTS.md)

## Previous Milestone: v0.15 Test-Suite Efficiency

Phases 18 to 21 made the suite cheaper to trust and gave PRs an early lint signal without lowering a gate. Phase 18 replaced four hosted wall-clock assertions (`RedactTest`, `CatalogPerformanceTest`, `MarkupTest`, `EntitiesTest`) with deterministic reductions budgets, each with a failing control, and recorded a disposition for every tight deadline; Phase 19 memoized `verify_receipt_lines!` (warm `assert_receipt!` 6.60 s to 1.19 s on core) and ranked the suite's cost and blind spots; Phase 20 made `ci_shape_test` accept a `lint` job and trimmed on evidence with a parity record; Phase 21 added the `lint` job (`ci.yml` at 247 lines, Credo error fails in a median 40 s). The critical path did not shrink: median 319 s against 273 s, inside the 293 to 321 s range of same-era runs without lint, stated plainly. The audit is `tech_debt` without blockers ([v0.15 audit](milestones/v0.15-MILESTONE-AUDIT.md)); the debt is the ADR 0015 amendment (Q44), the contract-test deadline at `tier_sweep_test.exs:851` (Q43), no durable pin that keeps `lint`, and lint duplicated on each `mix ci --partitions 4` leg. No release, tag push, Hex publish or version bump occurred. [v0.15 closeout](milestones/v0.15-CLOSEOUT.md)

## Previous Milestone: v0.14 CI Critical Path

Phases 15 to 17 shortened the hosted critical path without lowering a gate. Phase 15 recorded eleven exact-head baselines (floor maximum 14:55 against a 15-minute timeout) and memoized the tier-sweep derivations; Phase 16 split `TierSweepTest` into four modules with proven parity; Phase 17 ran `core` and `floor` as a pinned 4-leg `--partitions` matrix, `ci.yml` at 243 lines, median critical path 4:33 against 11:21 (6:48 saved). The audit is `tech_debt` without blockers ([v0.14 audit](milestones/v0.14-MILESTONE-AUDIT.md)); the debt is two hosted wall-clock assertions that flaked, the next memoization candidate, floor leg 3 headroom of 1.57x and the missing fast lint job. No release, tag push, Hex publish or version bump occurred.

## Previous Milestone: v0.13 Fresh-Host Consumer Proof

Phase 14 proved the hand-wired path on a fresh `phx.new` host: `hosts/vanilla` compiles warning-free in development and test with no Fablebook route in production, `bin/smoke_consumer` generates a fresh host and bundles a Scenario through `mix fablebook.bundle` with a "no-browser" `bundle.json`, and the README and `usage-rules.md` Install and Authoring section is drift-tested against the committed host. `ci.yml` regained headroom (246 to 230 lines) with no gate removed. The audit is `tech_debt` without blockers ([v0.13 audit](milestones/v0.13-MILESTONE-AUDIT.md)); the mounted page render, Igniter install and release-lane smoke stay `not-run`. No release, tag push, Hex publish or version bump occurred.

## Previous Milestone: v0.12 Library Scenario Bundle

Phase 13 promoted the host-private v0.8 bundle into a library feature: `mix fablebook.bundle <book>/<story>/<scenario> [--out DIR]` runs in any host app that mounts Fablebook (development and test only) and writes a redacted, deterministic `BUNDLE.md` and `bundle.json` (`fablebook.bundle/1`) labelled "no-browser", through a vendored pure-Elixir `Fablebook.HTML.Tokenizer` (ADR 0030, `lazy_html` is a test-only oracle). Whole-bundle redaction, a `redact:` hook and path containment (`:path_rejected`) ship with property tests and mutation floors (Tokenizer, Markup and Redact 100, Publish 82). The audit records 4/4 requirements, 1/1 phase, 12/16 wired connections (3 partial, none broken) and 7/9 flows, with no blockers; see the [v0.12 audit](v0.12-MILESTONE-AUDIT.md). A deep code review and a security audit inside the phase found and fixed two critical redaction bypasses and a family of character-reference decoding differentials before close. PRs #123 to #127 each merged on green exact-head CI. No release, tag publication or deployment occurred.

## Previous Milestone: v0.11 Controls and URL State

Phase 12 delivered typed Scenario controls, canonical URL state with reload and browser history, safe Draft Scenario copy, and hostile-input security proofs. PR #120 reviewed head `695f738fe716ec09c8a73f23b7484f5aa6abb8d1` passed exact-head CI [47460596093](https://github.com/szTheory/fablebook/actions/runs/47460596093) and merged as `de4492fe19618bd8d7c14580dc7d88a8c686c2f1`. The merged tree matches the tested tree. The scoped audit reports 4/4 requirements, 1/1 phase, 6/6 wired paths, and 4/4 flows with no blockers. Seven responsive/long-content backstops remain unobserved under the Owner's accepted risk; no visual pass is claimed. Archive PR #121 passed exact-head CI [47466034011](https://github.com/szTheory/fablebook/actions/runs/47466034011), merged as `3261cedeecfe5a332f9997f43cf6a47d50e9561d`, and passed main CI [47467439211](https://github.com/szTheory/fablebook/actions/runs/47467439211). The annotated `v0.11` tag points to the archive merge locally and is unpushed; release-please's publish job was skipped. [v0.11 closeout](milestones/v0.11-CLOSEOUT.md) · [audit](milestones/v0.11-MILESTONE-AUDIT.md) · [archive roadmap](milestones/v0.11-ROADMAP.md) · [requirements](milestones/v0.11-REQUIREMENTS.md) · [phase delivery receipt](references/PHASE-DELIVERIES.json)

## Delivered Scope: v0.11 Controls and URL State

**Delivered:**
- Typed Inspector controls derive from compiled Scenario declarations; invalid typed input retains its text and error while the Canvas and URL hold the last valid value.
- Canonical URL state restores the selected Scenario and settings through reload and Back/Forward, while malformed or oversized overrides are rejected atomically.
- “Copy as scenario” generates safe Draft Elixir from accepted values through a fixed serializer and click-bound clipboard feedback; it does not write to disk.
- Real callback security properties, Credo negative controls, and independent Cast/URLState mutation floors protect the no-eval and no-input-atoms boundary.

The Phase 12 UAT has 12 automated passes and one accepted skipped viewport check. Responsive Inspector/Canvas/media and long-content behavior remains unobserved, as recorded in [INT-20261204-07](intent/sources/2026-12-04-07-accept-phase12-responsive-uat-risk.md). The scoped audit is `tech_debt` only for that accepted residual and nine previously acknowledged artifacts; it found no blocking gaps. No separate merged-main CI dispatch was started because the merge tree is identical to the green reviewed tree. No package release, tag publication, or deployment occurred.

## Previous Milestone: v0.10 Render Seam, Rules and Generated Tests

Phase 11 delivered shared compiled-Scenario rendering for the host Canvas and detached consumers, generated ExUnit cases and isolated mounting, the bounded strict-rule registry, deterministic local Manifest output, and Dispatcher/Bundle continuity. PR #117 passed exact-head hosted checks and merged; the merged main commit passed the full hosted CI workflow. The scoped audit covers six requirements, one verified phase, six wired requirement paths, and four end-to-end flows. No blocking gap was found. [v0.10 closeout](milestones/v0.10-CLOSEOUT.md) · [audit](milestones/v0.10-MILESTONE-AUDIT.md) · [archive roadmap](milestones/v0.10-ROADMAP.md) · [requirements](milestones/v0.10-REQUIREMENTS.md) · [phase delivery receipt](references/PHASE-DELIVERIES.json)

## Previous Delivered Scope: v0.10 Render Seam, Rules and Generated Tests

**Goal:** Make authored Scenarios reusable and checkable across the host Canvas, generated tests, strict rules and a deterministic local Manifest, while keeping unsupported behavior and missing evidence explicit.

**Delivered:**
- Shared detached rendering for arity-0 attrs/slots and arity-1 HEEx Scenarios, while retaining the host Canvas layout and existing operator-data compatibility.
- One generated ExUnit test per compiled Scenario, a separate isolated mounting helper, and an independent Phoenix component/endpoint fixture.
- A bounded strict-rule registry with observable Story/Scenario-scoped Waivers, Draft warnings, and explicit gaps for missing authority or unsupported rendering.
- Stable local Manifest files with relative source provenance and drift checking.
- Dispatcher Screen/Journey continuity, fixed Bundle identity/provenance checks, and Playwright verification of both actual Canvas states.

PR #117 reviewed head b4f108fc8b9a9c8eef251325a631d76fd5029790 passed [exact-head hosted CI](https://github.com/szTheory/fablebook/actions/runs/47251706305) and merged as 1b4386219d4639b983770eac4851b27afa6fa31a. Full CI passed on the merged main commit in [run 47253782693](https://github.com/szTheory/fablebook/actions/runs/47253782693). The milestone audit is tech_debt only for a historical pre-ship report statement and nine previously acknowledged artifacts; it found no new open items or blockers.

The slice added no dependencies and remains in development/test. Broader rule coverage, general Journey authoring, full Manifest routing, and broader Bundle selection remain future scope. The guard aggregate stays open, Walking Skeleton remains blocked, candidate remains null, guard implementation remains unauthorized, R9 remains denied and unconsumed, SEC-01 and SEC-04 remain Pending, and the local act no-retry stop remains in force. At v0.10 closeout no next milestone had been selected; the owner later selected Controls and URL State for v0.11. See the [approved v0.10 direction](intent/sources/2026-12-03-04-approve-render-seam-successor.md), [scope research](research/2026-12-03-render-seam-successor.md), and [v0.11 selection](intent/sources/2026-12-04-01-approve-controls-and-url-state.md).

## Previous Milestone: v0.9 Story Model and Catalog

Phase 10 delivered typed Story declarations and a deterministic Catalog with tier navigation, reload, honest Unstoried entries, scoped fallback controls, typed errors and telemetry. The accepted Dispatcher Screen previews its states individually. The Dispatcher recovery Journey follows the sourced job and identifies the three steps whose Screen previews remain unauthored. All scoped requirements and hosted checks passed. [Closeout](milestones/v0.9-CLOSEOUT.md) · [audit](milestones/v0.9-MILESTONE-AUDIT.md)

## Earlier Milestone: v0.8 Fixed Logistify Scenario Bundle

v0.8 closed on 2026-12-01 as a bounded development milestone. Phase 9 delivered one deterministic, source-cited bundle for “A failed shipment,” sharing the renderer with the host Canvas and keeping its command and Book out of production. All five scoped requirements passed; phase verification passed 8/8 must-haves, Nyquist validation is compliant, and the audit records 1/1 phase, 1/1 integration and 3/3 end-to-end flows. The audit remains `tech_debt` for plan-summary traceability metadata, three source-only UI advisories, and medium advisories on the existing floor pins. PR #110 reviewed head `d7968d5ebd74d2ab8e82c4bfca9b977c32636ac2` passed exact-head hosted CI [46686867353](https://github.com/szTheory/fablebook/actions/runs/46686867353) and merged as `941e670c60bfcffbd084e2ecc228b37e159365b1`; post-merge main CI [46689183116](https://github.com/szTheory/fablebook/actions/runs/46689183116) passed. Archive closeout PR [#112](https://github.com/szTheory/fablebook/pull/112), final head `f5c586597a87bdfb81a156d89008808fa59b1c7a`, passed exact-head CI [46702713146](https://github.com/szTheory/fablebook/actions/runs/46702713146), merged as `1d2916f64089636d0ad190796443d0ee4382a1d6`, and passed post-merge main CI [46705515722](https://github.com/szTheory/fablebook/actions/runs/46705515722). The annotated `v0.8` tag points to the closeout merge locally and was not pushed. No dependency pins, package release, deployment, or remote artifact publishing were included. See the [v0.8 archive](milestones/v0.8-ROADMAP.md), [requirements](milestones/v0.8-REQUIREMENTS.md), [audit](milestones/v0.8-MILESTONE-AUDIT.md), [phase evidence](milestones/v0.8-phases/), and [closeout receipt](milestones/v0.8-CLOSEOUT.md).

## Previous Milestone: v0.7 First Inspectable Book

v0.7 closed on 2026-11-26 after delivering one source-grounded operator Book through the compiled catalog and development/test-only host Canvas. Phase 8 satisfied all eight scoped requirements and passed 46/46 verification must-haves; UAT passed 6/6. PR #106 reviewed head `4f6648234530cff9de65a09fa7aa370aa4151b43` passed exact-head CI [45756117110](https://github.com/szTheory/fablebook/actions/runs/45756117110) and merged as `3cb5a52bf7faf97ba5fb2c38783a58ebe116b413`; post-merge main CI [45757588558](https://github.com/szTheory/fablebook/actions/runs/45757588558) and release workflow [45757588572](https://github.com/szTheory/fablebook/actions/runs/45757588572) succeeded. The scoped audit is `tech_debt`: Nyquist validation is partial, two UI warnings and a low-priority token ambiguity remain, and the owner-accepted Chrome check is the evidence for the Canvas JavaScript ready/failure transition. The dormant LLM-agent CLI/API idea is preserved as [SEED-261125-rga](seeds/SEED-261125-rga-fablebook-agent-cli.md); no API, authentication, or write authority was selected. See the [v0.7 archive](milestones/v0.7-ROADMAP.md), [requirements](milestones/v0.7-REQUIREMENTS.md), [audit](milestones/v0.7-MILESTONE-AUDIT.md), [phase evidence](milestones/v0.7-phases/), and [closeout receipt](milestones/v0.7-CLOSEOUT.md).

## Previous Milestone: v0.6 Guard Scope Reconciliation

v0.6 closed as a bounded evidence milestone on 2026-11-20. Phase 7 reconciled current core membership against retained floor evidence, defined one proposed family and its complete complement, recorded bounded observations and gaps, refreshed sizing, and ended at an owner decision. PR #96 exact-head CI [44827619883](https://github.com/szTheory/fablebook/actions/runs/44827619883) passed before merge as `0ea95d4c8cdf6ce9a1af363c7ea0033d632b0e6d`; post-merge main CI [44828949627](https://github.com/szTheory/fablebook/actions/runs/44828949627) also passed. The planning archive closeout is tracked in [PR #97](https://github.com/szTheory/fablebook/pull/97). The aggregate remains open; candidate null, implementation unauthorized, and all wider stops remain in force. Three inherited v0.1 deferrals remain unresolved and documented. See the [v0.6 archive](milestones/v0.6-ROADMAP.md), [requirements](milestones/v0.6-REQUIREMENTS.md), [audit](milestones/v0.6-MILESTONE-AUDIT.md), [phase evidence](milestones/v0.6-phases/), and [closeout receipt](milestones/v0.6-CLOSEOUT.md).

## Previous Milestone: v0.5 Bounded EX-177 Provenance Follow-through

v0.5 closed locally on 2026-11-19 as a bounded evidence milestone. Phase 6 delivered the four-key EX-177 supplement and preserved the exact 9,712-row complement through PR #93, reviewed head `3970a381945cfcf63eb69c456a5b2a7465d8352d`, green [exact-head hosted CI 44589600030](https://github.com/szTheory/fablebook/actions/runs/44589600030), and squash merge `b8852ac22aac1cb2b8151d85b189889ca0774aa8`. The compatibility fix was reviewed and merged separately through PR #94 with green hosted CI. The archive closeout was squash-merged through [PR #95](https://github.com/szTheory/fablebook/pull/95) as `d5a8dc0b856e5c8223524c4fd3f849bd27c4c859` after green [exact-head hosted CI 44599528602](https://github.com/szTheory/fablebook/actions/runs/44599528602); the `v0.5` tag remains local. Its one requirement is satisfied; caller closure and the wider guard/security obligations remain open. This is not a package release or runtime-safety proof. See the [v0.5 archive](milestones/v0.5-ROADMAP.md), [requirements](milestones/v0.5-REQUIREMENTS.md), [audit](milestones/v0.5-MILESTONE-AUDIT.md), [phase evidence](milestones/v0.5-phases/), and [closeout receipt](milestones/v0.5-CLOSEOUT.md).

## Milestone State

v0.15 closed as a bounded development milestone on 2026-12-09: Phases 18 to 21 and SUITE-01 to SUITE-08 are delivered through PRs #146, #147, #149 to #152 and #157 with green exact-head CI; the audit is `tech_debt` without blockers. Before that, v0.14 closed as a bounded development milestone on 2026-12-06: Phases 15 to 17 and CIPATH-01 to CIPATH-05 are delivered through PRs #138 to #143 with green exact-head CI; the audit is `tech_debt` without blockers. Before that, v0.13 closed as a bounded development milestone on 2026-12-05: Phase 14 and QA-04, LLM-01, DOCS-01 and CI-01 are delivered through PRs #133 to #135 with green exact-head CI; the audit is `tech_debt` without blockers. Before that, v0.12 closed as a bounded development milestone on 2026-12-05. Phase 13 and all four scoped requirements (LLM-01, LLM-02, LLM-04, SEC-04) are delivered through PRs #123 to #127 with green exact-head CI. The audit is `tech_debt` without blockers; the debt is listed in the [v0.12 audit](v0.12-MILESTONE-AUDIT.md), and its two owner decisions (Q39 destination layout and the form-like allowlist) were resolved in [INT-20261205-01](intent/sources/2026-12-05-01-follow-recommendations-on-bundle-questions.md) and delivered in PRs #129 and #130. The Owner then selected v0.13 Fresh-Host Consumer Proof, and after its closeout v0.14 CI Critical Path ([INT-20261205-05](intent/sources/2026-12-05-05-approve-ci-critical-path.md)), then v0.15 Test-Suite Efficiency ([INT-20261206-01](intent/sources/2026-12-06-01-select-v015-test-suite-efficiency.md)). [rolling product roadmap](references/PRODUCT-ROADMAP.md)

## Current State

v0.15 Test-Suite Efficiency is complete and archived; no milestone is active. Later work remains directional until the Owner selects a bounded scope whose typed prerequisites pass. The wider guard aggregate remains open, Walking Skeleton remains blocked, candidate remains null, guard implementation remains unauthorized, R9 remains denied and unconsumed, and the local `act` no-retry stop remains in force. The annotated `v0.12` to `v0.15` tags are local and unpushed; no package release or deployment occurred. The scoped SEC-04 requirement is satisfied for the one-Scenario bundle; selectors beyond one Scenario, `--browser` capture, the budget allocator and the workbench Copy for LLM button remain future scope.

v0.8 delivered the fixed operator Scenario bundle from the compiled catalog. Its Markdown and JSON artifacts include the situation, Contract, sanitized markup and pinned citations; both Canvas and bundle use the shared renderer. Generation is local to development/test, deterministic for identical inputs, and excluded from production. No browser check, publication, package release or deployment was part of the scope. The audit records all five requirements, the phase, integration and three expected flows as satisfied, with non-blocking traceability, UI and floor dependency debt; see the [v0.8 closeout receipt](milestones/v0.8-CLOSEOUT.md).

v0.7 delivered the first inspectable Book: a fixed, source-cited Logistify operator flow in the local catalog and real host Canvas, with illustrative records/actions and no backend or external writes. Its one milestone exception has expired. The dormant LLM-agent CLI/API idea remains unselected. See the [v0.7 closeout receipt](milestones/v0.7-CLOSEOUT.md).

v0.2 Guard coverage recovery is complete and archived (2026-11-11 local).
Its selected EX-010 tracing-front static source coverage passed the scoped
milestone audit and was delivered through approved PR #85 with green actual
main CI. Five older artifacts remain explicitly acknowledged and unresolved;
see [the closeout receipt](milestones/v0.2-CLOSEOUT.md). This was a bounded
development milestone, not a package release or runtime-safety proof.

v0.3 is archived locally as a bounded development milestone. Its audit confirms
3/3 requirements and no critical gaps; six nonblocking debt items remain recorded.
The closeout is `override_closeout` for two newly acknowledged artifacts and five
items carried from v0.2. The frozen v0.1 source and all wider owners remain intact.
The complete guard aggregate and installed-wide remainder stay open; Walking
Skeleton remains blocked; SEC-01 remains Pending with Controls and URL State /
global Phase 12. See the [v0.3
requirements](milestones/v0.3-REQUIREMENTS.md), [audit](milestones/v0.3-MILESTONE-AUDIT.md),
[phase evidence](milestones/v0.3-phases/), [closeout receipt](milestones/v0.3-CLOSEOUT.md),
[full product register](references/PRODUCT-REQUIREMENTS.md), and [future product
roadmap](references/PRODUCT-ROADMAP.md).

v0.4 is archived as a bounded static-evidence milestone: Phase 3 rejoined the
two-lane identity and MFA sets; Phase 4 preserved a complete typed-gap package
with open source, caller, and digest gaps; Phase 5 selected four EX-177 rows and
kept the other 9,712 rows as the exact complement. The later authorized discovery
identified the exact Phoenix helper span and one direct caller on each lane, but
did not establish package-wide caller closure. The owner approved the stale
Phase 3 fingerprint override and chose to carry the stale Phase 4 gap report and
three existing v0.1 deferrals. Candidate remains null, implementation remains
unauthorized, and the aggregate gate stays open. See [INT-20261119-02](intent/sources/2026-11-19-02-v04-closeout-and-continuation.md).

v0.5 is archived as a bounded static-evidence milestone. Phase 6 made exactly
four reviewed EX-177 source/caller observations machine-readable and retained
the exact 9,712-row complement. PR #93 passed exact-head hosted CI and merged;
the separate compatibility PR #94 also passed and merged. The scoped audit
satisfied GSR-07 with no critical gaps. Three inherited v0.1 deferred records
remain unresolved, and all wider stops remain unchanged. No next milestone is
selected; see the [v0.5 closeout receipt](milestones/v0.5-CLOSEOUT.md).

## Earlier Milestone Scope: v0.8 Phase 9

The approved scope delivered one fixed, source-cited Scenario bundle through the existing compiled Logistify operator Book. It shares the host Canvas renderer, writes deterministic sanitized `BUNDLE.md` and `bundle.json` files only under the local development/test project, and keeps the operator Book and bundle task out of production. Browser verification, broader Scenario selection, remote publishing, package release, deployment, the guard aggregate, and the wider product roadmap were not included. See the [v0.8 requirements](milestones/v0.8-REQUIREMENTS.md), [phase evidence](milestones/v0.8-phases/), and [owner-approved scope](intent/sources/2026-11-26-02-select-fixed-logistify-scenario-bundle.md).

## Previous Milestone Scope: v0.7 Phase 8

The approved scope delivered the fixed operator Book and its cited source capsule, literal mount contract, development/test production controls, compiled catalog, and host Canvas flow. It did not include other Books, Controls, arbitrary runtime values/code, backend state, external writes, release, deployment, or a follow-on milestone. The exception expired at v0.7 closeout. See the [v0.7 requirements](milestones/v0.7-REQUIREMENTS.md), [phase evidence](milestones/v0.7-phases/), and [owner scope](intent/sources/2026-11-20-14-approve-first-book-gate-exception.md).

## Earlier Milestone Scope: v0.6 Phase 7

The completed scope was a read-only reconciliation. It did not authorize runtime
probes, R9 consumption, exhaustive caller searches, candidate promotion, guard
implementation, aggregate closure, Walking Skeleton work, or product UI/brand
integration. It ended at an owner decision; any additional guard increment needs
separate bounded justification and authorization. See [INT-20261119-05](intent/sources/2026-11-19-05-select-v06-guard-reconciliation.md)
and [the research synthesis](research/2026-11-19-v0.6-guard-scope-reconciliation.md).

## Requirements

The lists below summarize the wider v1 product vision; they are not a live progress ledger. Use the archived [v0.11 requirements](milestones/v0.11-REQUIREMENTS.md), [v0.10 requirements](milestones/v0.10-REQUIREMENTS.md), [v0.9 requirements](milestones/v0.9-REQUIREMENTS.md), [v0.8 requirements](milestones/v0.8-REQUIREMENTS.md), [v0.7 requirements](milestones/v0.7-REQUIREMENTS.md), [v0.6 requirements](milestones/v0.6-REQUIREMENTS.md), [v0.5 requirements](milestones/v0.5-REQUIREMENTS.md), [v0.4 requirements](milestones/v0.4-REQUIREMENTS.md), [v0.3 requirements](milestones/v0.3-REQUIREMENTS.md), and [v0.2 requirements](milestones/v0.2-REQUIREMENTS.md) for bounded milestone acceptance; use references/PRODUCT-REQUIREMENTS.md for carried product status and citations. Historical phase numbers in decision rows refer to milestones/v0.1-phases; PHASE-MAP.json and CARRY-FORWARD.md own their current addresses.

### Validated

- ✓ **SRC-01** Public source pins and cited Logistify excerpts are reproducible and SHA-256 checked — v0.7 Phase 8; final delivery PR #106 and hosted CI [45756117110](https://github.com/szTheory/fablebook/actions/runs/45756117110).
- ✓ **MOUNT-01** Public Book mount accepts literal module alias/reference forms and rejects computed expressions before expansion — v0.7 Phase 8; implementation and contract-test PRs remained separate.
- ✓ **HOST-01** Production excludes Fablebook routes and compiled Book/Story modules while development/test can load the fixed Book — v0.7 Phase 8.
- ✓ **HOST-02** A reachable production mount raises the canonical compile error, proven by a negative control — v0.7 Phase 8.
- ✓ **CAT-01** A developer can open the local catalog and navigate the fixed operator Book's addressable screens — v0.7 Phase 8.
- ✓ **CAT-02** The operator Book is compiled from fixed developer-authored Story/Scenario modules and never loads runtime-selected modules — v0.7 Phase 8.
- ✓ **CANVAS-01** Each screen renders in the same-origin host Canvas and inherits the host pipeline, root layout, assets, hooks, fonts, and CSP — v0.7 Phase 8; the owner accepted Chrome evidence for ready/failure transitions.
- ✓ **BOOK-01** The Book uses fixed cited normal/edge-state data and illustrative actions, with no persistence or external writes — v0.7 Phase 8.
- ✓ **BND-01** The fixed compiled “A failed shipment” Scenario produces the local Markdown and JSON bundle — v0.8 Phase 9 (INT-20261126-02, INT-20261126-03, ADR 0010).
- ✓ **BND-02** Bundle content includes the situation, declared Contract, sanitized markup and pinned source citations; browser checks remain `not-run` — v0.8 Phase 9 (INT-20261126-03, ADR 0010).
- ✓ **BND-03** Canvas and bundle share the presentational renderer and agree on Scenario content — v0.8 Phase 9 (INT-20261126-03, ADR 0003, ADR 0022).
- ✓ **BND-04** Identical inputs produce byte-identical artifacts and a changed Scenario value changes the render digest — v0.8 Phase 9 (INT-20261126-03, ADR 0010, ADR 0014).
- ✓ **BND-05** Bundle output stays in the local development/test project and the Book and command remain absent from production — v0.8 Phase 9 (INT-20261126-03, ADR 0004, ADR 0006, ADR 0027).
- ✓ **GRC-01** Exact-lane source identities, selected/remainder membership, caller/delegate paths and inherited limits bound the selected increment — v0.2 (INT-20261111-01, INT-20261110-01, ADR 0021).
- ✓ **GRC-02** Selected static dispositions and non-vacuous positive/negative controls passed on both lanes and delivered through reviewed green PR #85 — v0.2 (INT-20261111-01, INT-20261029-02, ADR 0004, ADR 0021).
- ✓ **GRC-03** Original exclusion identities, pending complement, prior evidence, owners and wider safety gates remain preserved — v0.2 (INT-20261111-01, INT-20261029-02, ADR 0021).
- ✓ **GRC-04** Revalidated the complete EX-107 lane sets, selected three functions, exact complement, and lane source identities — v0.3 (INT-20261111-13, INT-20261111-01, ADR 0021).
- ✓ **GRC-05** Recorded source spans, direct callers, individual controls, and the byte-only table check while keeping runtime behavior unproven — v0.3 (INT-20261111-13, INT-20261110-01, ADR 0004, ADR 0021).
- ✓ **GRC-06** Delivered the selected slice through review, exact-head CI, merged PR, and main CI while preserving all wider stops — v0.3 (INT-20261111-13, INT-20261112-03, ADR 0021).
- ✓ **GSR-07** Bound exactly four reviewed EX-177 rows, both lane identities and spans, the 9,712-row complement, and the preserved open stops — v0.5; Phase 6 verification passed 5/5 and PR #93 merged after green exact-head hosted CI (INT-20261119-01, INT-20261119-02, ADR 0021).

- ✓ **SEC-02** In prod the router macro raises a `CompileError`, with no override in 1.0. Stories and canon never compile in prod. The CI prod build asserts there are no Fablebook routes and no story beams. — Phase 01.1 (ADR 0006)
- ✓ **REL-01** release-please publishes to Hex via the bootstrap skill. Phase 1 publishes 0.1.0 to reserve the name. Includes a post-publish smoke test, a recovery workflow and an SBOM. — Phase 01.1 (ADR 0017, INT-20261028-01)
- ✓ **CTRL-01** Scenario controls derive from compiled attr metadata and return typed errors for invalid input — v0.11 Phase 12; exact-head CI [47460596093](https://github.com/szTheory/fablebook/actions/runs/47460596093).
- ✓ **CTRL-03** Selected Scenario and view state round-trip through canonical URLs, reload, and browser history, with atomic 2 KiB override rejection — v0.11 Phase 12; exact-head CI [47460596093](https://github.com/szTheory/fablebook/actions/runs/47460596093).
- ✓ **CTRL-06** Accepted typed values generate safe Draft Scenario Elixir for user-initiated copy without file writes — v0.11 Phase 12; exact-head CI [47460596093](https://github.com/szTheory/fablebook/actions/runs/47460596093).
- ✓ **SEC-01** No runtime eval or compilation from input; no input-derived atoms across the tested control/URL boundaries — v0.11 Phase 12 scoped acceptance; wider guard aggregate remains open.
- ✓ **QA-04** (`hosts/vanilla` half) `hosts/vanilla` is literal `phx.new --no-ecto --no-mailer` output, hand-wired with the mount, `compilers` entry and `storybook/` path, with its own lockfile and a warning-free dev and test compile; the adversarial `hosts/operator` fidelity receipt stays with Canvas fidelity — v0.13
- ✓ **LLM-01** (fresh-host evidence) `bin/smoke_consumer` bundles a Scenario in a fresh `phx.new` host and in `hosts/vanilla`, asserting a "no-browser" `bundle.json`; unmounted steps report `not-run` — v0.13
- ✓ **DOCS-01** (install and authoring slice) README and `usage-rules.md` carry the hand-wired install and authoring path, drift-tested against `hosts/vanilla`; the twelve guides and `llms.txt` stay open — v0.13
- ✓ **CI-01** `ci.yml` is 230 lines with every gate, lane and job kept: shared `bin/verify_operator_host`, a vanilla compile check in `core`, corrected mutation label — v0.13
- ✓ **CIPATH-01** to **CIPATH-05** Baseline, memoized tier-sweep derivations, a four-module `TierSweepTest` split with parity, a pinned 4-leg `--partitions` matrix on `core` and `floor`, and the measured before and after critical path (median 4:33 against 11:21) — v0.14 Phases 15 to 17; exact-head CI [47607858919](https://github.com/szTheory/fablebook/actions/runs/47607858919).
- ✓ **SUITE-01** to **SUITE-08** Deterministic reductions proxies replace wall-clock assertions in four test files with failing controls and a deadline audit, `verify_receipt_lines!` is memoized with a ranked cost profile, `ci_shape_test` accepts a `lint` job, and a fast `lint` job fails a Credo error in a median 40 s; the critical path is recorded honestly (median 319 s against 273 s, no attributable change) — v0.15 Phases 18 to 21; exact-head CI [48432137344](https://github.com/szTheory/fablebook/actions/runs/48432137344).
- ✓ **LLM-01** `mix fablebook.bundle <book>/<story>/<scenario>` resolves one compiled Scenario in any mounting host; unknown or non-Scenario selectors return typed errors and write nothing — v0.12 Phase 13; exact-head CI [47511992568](https://github.com/szTheory/fablebook/actions/runs/47511992568). Wider selectors and the workbench button remain open below.
- ✓ **LLM-02** `BUNDLE.md` and `bundle.json` (`fablebook.bundle/1`) with situation, generic Contract, sanitized markup and citations; byte-identical reruns and two committed goldens — v0.12 Phase 13. `context/` and `scenarios/<id>/` layouts remain open below.
- ✓ **LLM-04** No-browser capture through the vendored `Fablebook.HTML.Tokenizer`, labelled no-browser, browser evidence `not-run` — v0.12 Phase 13 (ADR 0030). `--browser` capture remains open below.
- ✓ **SEC-04** Whole-bundle redaction, a `redact:` hook and output containment with property and mutation-proven tests — v0.12 Phase 13; security audit threats_open 0.

### Active

**v0.19 Logistify Showcase and Design Canon** owns its milestone requirements in [REQUIREMENTS.md](REQUIREMENTS.md): the `design/` canon and DTCG token reader, canon-backed citation resolution, the Logistify product canon, the operator and driver screen sets, the recovery Journey, the minimal Foundations section, and the cheap canon checks. It advances CANON-01/02/03/04 (partial)/08/09, CORE-03/06 (partial)/08, and JOURNEY-01/02 (partial); the remaining canon lints, Themes, Directions, `mix fablebook.tokens`, the shipper portal and the v1 three-Book split stay later. Placement (CORE-10) and static render (CORE-14) follow the showcase.

The remaining entries below record the wider v1.0 commitments and are not a live progress ledger. v0.15 bounded acceptance is archived in [v0.15 requirements](milestones/v0.15-REQUIREMENTS.md). v0.14 bounded acceptance is archived in [v0.14 requirements](milestones/v0.14-REQUIREMENTS.md). v0.13 bounded acceptance is archived in [v0.13 requirements](milestones/v0.13-REQUIREMENTS.md). v0.11 bounded acceptance is complete and archived in [v0.11 requirements](milestones/v0.11-REQUIREMENTS.md); earlier milestone acceptance remains in its corresponding archive. The original product wording and citations remain in [PRODUCT-REQUIREMENTS.md](references/PRODUCT-REQUIREMENTS.md).

**CORE: story model and catalog**
- [ ] **CORE-01** Authors declare stories as compiled `.ex` modules in `storybook/` (dev/test `elixirc_paths` only) with `use Fablebook.Story, subject:, tier:`. The macro injects at most 20 lines. (ADR 0001, INT-20261028-01)
- [ ] **CORE-02** Scenarios are plain functions. Arity 0 returns attrs/slots data; arity 1 returns a `~H` template. Slots are never strings: plain text is escaped, and rich slots are captured functions. (ADR 0002, INT-20261028-01)
- [ ] **CORE-03** Each scenario has a required situation `desc` plus `persona:`, `job:`, `twin:` (a fixed citation: the "Sample data" control filters by it and never swaps data), `state:` (one or more state classes), `group:` and `tags:`. Citation shape is checked at compile time and existence when the catalog is built. Persona and job citations are required on Area and Screen scenarios: a warning until the canon has its first persona, an error after that, waivable per scenario only. A scenario may cite several jobs. (ADR 0002, INT-20261028-04)
- [ ] **CORE-04** The catalog is a pure function that behaves the same in dev and test. It is assembled once per workbench mount and rebuilt on code reload; there is no cache process, ETS or `:persistent_term`. Ids come from module namespace plus function name, and every scenario has a stable URL, including scenarios inside groups. (ADR 0008)
- [ ] **CORE-05** Components with no story come from the Book's `components:` list and render as **Unstoried** auto-stories. Required attrs are filled from the declared `default`, then `examples`, then `values`; if none of these exist, the component shows a "Needs a story" tile. Fablebook never invents a value. (ADR 0008, INT-20261028-01)
- [ ] **CORE-06** Four tiers, each answering one question: Primitive · Pattern · Area (the Shell is an Area) · Screen. The sidebar is tier-first, with product-noun Section folders inside each tier. Foundations is a separate section that presents the canon. (ADR 0023, INT-20261028-04, INT-20261028-07)
- [ ] **CORE-07** Every story has exactly one subject, and every component has at most one story. Area and Screen subjects must be presentational function components. LiveComponents (with declared controls) are allowed up to Area. A LiveView subject needs a Waiver. Pages (Markdown/HEEx) are catalog entries without a subject. (ADR 0002, INT-20261028-06)
- [ ] **CORE-12** Strict by default: every rule in ADR 0024 is on, the only escape hatch is a per-story or per-scenario **Waiver** with a written reason, waivers are visible and counted, and there is no global off switch. (ADR 0024, INT-20261028-07, INT-20261028-08)
- [ ] **CORE-13** **Draft** stories and scenarios turn strict-rule errors into warnings and stay listed in To review. `mix fablebook.gen.screens` scaffolds a Shell plus one Draft Screen story per canon job, for greenfield work. Bundles accept `--focus explore`. (ADR 0024, INT-20261028-09, INT-20261028-11)
- [ ] **CORE-14** Render mode `render: :live | :static`. A static story is served by a controller with no LiveSocket, exactly as a dead view runs in production. A check flags `phx-*` LiveView bindings in static stories. (ADR 0022, INT-20261028-10, INT-20261028-11)
- [ ] **CORE-08** A coverage matrix crosses stories with the closed state-class set (happy, empty, one, many, boundary, loading, error, denied, stale, long, intl, huge). Each cell is a scenario or a reasoned **waiver**, and gaps are reported. (GLOSSARY, INT-20261028-04)
- [ ] **CORE-09** A render seam, `Fablebook.Render.render(scenario, globals, purpose)`, runs outside any LiveView and is shared by the canvas, tests and bundles (later also export). (ADR 0022)
- [ ] **CORE-10** Stories and the Book can wrap scenarios in containers. Placement is `:centered`, `:padded` or `:fullscreen`. (ADR 0002)
- [ ] **CORE-11** Pages can embed live scenarios, so guides stay accurate. (ADR 0013, INT-20261028-04)

**CTRL: controls and URL state**
- [ ] **CTRL-02** An override shows an "Edited" chip and offers **Restore scenario**. Attrs that can't be edited say "Set in the story file" and offer Open in editor. (ADR 0013)
- [ ] **CTRL-04** Globals are a closed set: theme, design direction (a candidate look), color scheme (light/dark/system), locale (Gettext), text direction, viewport, device frame and motion (full/reduce/off). (ADR 0002, INT-20261028-13)

**CANVAS: fidelity and isolation**
- [ ] **CANVAS-01** Scenarios always render in an iframe that goes through the host's own pipeline and root layout, so they get the real `app.css`, `app.js`, colocated hooks, fonts and CSP. (ADR 0003, INT-20261028-01)
- [ ] **CANVAS-02** The All-scenarios grid stacks a story's scenarios in one iframe and lazy-loads the tiles. (ADR 0003)
- [ ] **CANVAS-03** A scenario that raises, throws, exits, times out (2 s) or exceeds its heap shows an error panel. The workbench keeps running and other tiles keep rendering. (ADR 0003, INT-20261028-01)
- [ ] **CANVAS-04** The workbench and canvas talk over a `Phoenix.Token`-signed topic. The event log keeps string names only, truncates payloads, and is scoped to the canvas. (ADR 0004)
- [ ] **CANVAS-05** When the canvas fails to connect, a diagnostic names the likely causes (`window.liveSocket`, `frame-ancestors`). (ADR 0003)
- [ ] **CANVAS-06** Recompiling a story or component updates the open workbench without a restart. (ADR 0008, INT-20261028-01)
- [ ] **CANVAS-07** The canvas absorbs events and navigation it has no handler for (catch-all `handle_event/3`, `handle_info/2`, `handle_params/3`, `layout: false`) and logs "Event recorded" or "Would navigate to /x" instead of crashing or leaving. (ADR 0003, ADR 0004, INT-20261028-16)

**WB: workbench UX**
- [ ] **WB-01** The workbench has three panes. The toolbar belongs to the canvas, every tool shows its value as text, and a tool appears only when it applies. (ADR 0013, INT-20261028-01)
- [ ] **WB-02** **All scenarios** grid by default. The story page *is* the docs: description, citations, attr/slot Reference, then the grid. (ADR 0013)
- [ ] **WB-03** A ⌘K palette searches stories, scenarios, pages, canon and commands; `/` filters the sidebar. (ADR 0013)
- [ ] **WB-04** The full keyboard map from UX-DESIGN. Single-key shortcuts can be turned off and are suspended while focus is in the preview. (ADR 0013)
- [ ] **WB-05** Inspector tabs: Attrs · HEEx (copy the exact call) · Events · Checks. (ADR 0013)
- [ ] **WB-06** Toolbar tools (ADR 0013, INT-20261028-04):
  - Width presets 320/375/768/1280/1440, Fill and custom, opening at 375 (mobile first).
  - Color scheme, theme, direction, zoom, outline, measure.
  - Background (shown only for transparent subjects), Isolate (canvas only) and fullscreen.
  - Light/dark side by side.
- [ ] **WB-07** Below 768 px the workbench switches to Mobile layout. "Show on phone" offers a QR code, and says plainly when it can't. (ADR 0013)
- [ ] **WB-08** The workbench's **Appearance** (System/Light/Dark) is a separate control from the preview's **Theme**. (ADR 0013)
- [ ] **WB-09** Chrome visual system: ink on neutral, `fb-` OKLCH tokens, Tailwind namespaces reset, system fonts, two density modes, no daisyUI. The workbench never animates the canvas itself (render swaps are instant), but the subject's own motion always plays unless the Motion global is `reduce` or `off`. (ADR 0013, INT-20261028-01)
- [ ] **WB-10** Canonical microcopy for every empty, error and disconnected state, as listed in UX-DESIGN. (ADR 0013, INT-20261028-01)
- [ ] **WB-11** Open in editor, restricted to localhost and to paths inside the project root. (ADR 0004)
- [ ] **WB-13** **Compare** mode: renditions side by side that differ in exactly one respect (a global, a theme, or a revision against main), at any tier. Bundles accept `--focus compare`. (ADR 0013, INT-20261028-09, INT-20261028-10)
- [ ] **WB-14** **To review** page (the Review queue) with a sidebar count badge and no pop-ups. It lists proposals, stale or assumed canon, findings without a verdict, coverage gaps and waivers due for review. (ADR 0013, INT-20261028-09)
- [ ] **WB-15** **Device frames**: none, phone, tablet, laptop or desktop. Generic outlines (not branded device art). Phone and tablet show safe areas, a status bar and standalone (PWA) display. (ADR 0013, INT-20261028-12, INT-20261028-14)
- [ ] **WB-16** **Export image**: a framed, high-resolution PNG of any scenario, optionally on a background, from the workbench or `mix fablebook.shot <scenario> --frame phone --scheme dark`. It uses browser capture (opt-in). (ADR 0011, INT-20261028-14)
- [ ] **WB-12** A dev Diagnostics page: catalog build time, scenario count, recent crashes, evidence staleness. (ADR 0016)
- [ ] **WB-17** Sidebar dots and tile status read the latest Evidence keyed by render hash and show "Not run" until Evidence exists, never a green dot. "Run checks" runs the probe for the open rendition (and at story level across the width presets) in the user's browser. (ADR 0011, ADR 0010, INT-20261028-04, INT-20261028-16)
- [ ] **WB-18** Width presets carry a height and a rotate action (an `orient` URL parameter). Workbench settings (Appearance, density, single-key shortcut switch, pane sizes) persist and are listed. (ADR 0013, INT-20261028-16)

**CANON: design-system knowledge as content**
- [ ] **CANON-01** The `design/` canon is one Markdown file per entry with strict-subset frontmatter, parsed by our own parser (property-tested, no YAML dependency). (ADR 0012, INT-20261028-05)
- [ ] **CANON-02** Entry kinds: term (user-facing ↔ internal, avoid, retired), voice, tone, microcopy rules, persona, job, twin, imagery. (ADR 0012, INT-20261028-04)
- [ ] **CANON-03** Tokens are DTCG 2025.10 (`design/tokens/*.tokens.json` plus a light/dark resolver). abracabrand's `brandbook/tokens/identity.json` is read, with `$extensions` preserved, and never written. (ADR 0012)
- [ ] **CANON-04** Foundations pages: token swatches, type scale, radius/shadow/motion specimens, contrast cards, the glossary table, voice, and persona/job/twin cards linking to the scenarios that cite them. (ADR 0012, INT-20261028-04)
- [ ] **CANON-05** abracabrand interop: BRAND.md and direction-note sections become Voice, Imagery and Applications pages; logos are filtered by `rights/assets.json`; bundles pin the brand by its `inventory.json` hash. (ADR 0012)
- [ ] **CANON-06** Fablebook generates `DESIGN.md` (Google design.md spec) and `.impeccable/design.json` from tokens plus **rendered** primitives. Both carry an ownership header, and Fablebook refuses to overwrite files it doesn't own. `mix fablebook.tokens` generates and checks CSS from the tokens. (ADR 0012)
- [ ] **CANON-07** Pure-Elixir lints in the PR lane (ADR 0012, INT-20261028-04):
  - Glossary and retired-wording checks over rendered text and accessible names.
  - Deterministic voice rules.
  - Token conformance and drift from DTCG to CSS.
  - A WCAG 2.2 contrast matrix.
- [ ] **CANON-09** Canon layers: a **brand canon** shared by a product family, and **product canons** that inherit it. A Book points at one product canon, and overriding a brand rule needs a Waiver. (ADR 0012, INT-20261028-10)
- [ ] **CANON-10** Themes: a Book can render under several named themes, and a twin may bring its own theme (white-label). **Guardrails** turn unreadable theme choices into findings. (ADR 0012, INT-20261028-10)
- [ ] **CANON-11** **Directions**: named candidate looks and voices (`proposal` until chosen) that can be selected in the toolbar and compared across the catalog. abracabrand's routes import as Directions. Choosing one makes it the canon and archives the rest. (ADR 0012, INT-20261028-09, INT-20261028-11)
- [ ] **CANON-12** The brand canon can come from a path or a dependency (`canon: [brand: {:logistify_brand, "design"}, product: "design"]`), so product families can span repos. (ADR 0012, INT-20261028-11)
- [ ] **CANON-08** Intent coverage: broken citations, orphan personas, uncovered jobs, and persona/job citation enforcement. (ADR 0002, INT-20261028-04)

**CHECK: probe, sweep, findings**
- [ ] **CHECK-01** A probe script with vendored axe-core collects (ADR 0011, INT-20261028-04):
  - axe results (incomplete counts as a finding)
  - overflow, target size and 200% text
  - focus walk and computed-style token conformance
  - contrast and the ARIA snapshot
  The output follows a versioned Evidence schema.
- [ ] **CHECK-02** The Checks tab runs the same probe live, needs no Node, and finds exactly what CI finds. Each finding has "Copy finding link". (ADR 0011)
- [ ] **CHECK-03** Simulations: reduced motion, 200% text, text expansion +35% (readable, no pseudo-accents), forced colors, RTL, vision-deficiency filters, keyboard-only. (ADR 0013)
- [ ] **CHECK-04** A sweep driven by the manifest covers 320/375/768/1280/1440 × light/dark, plus reduced motion. Findings are fingerprinted, and a ratchet ensures the count only shrinks. (ADR 0017, INT-20261028-04)
- [ ] **CHECK-05** `Fablebook.Testing.generate_tests(book)` creates one ExUnit test per scenario (renders, attrs valid, desc present, citations resolve). `mount_scenario/2` uses `live_isolated`. (ADR 0014)
- [ ] **CHECK-06** A verdicts log in the repo records each finding's fingerprint, verdict and reason. A rejected finding is suppressed in later reports and bundles. (ADR 0010, INT-20261028-04)

**VIS: visual regression**
- [ ] **VIS-01** Pixel diffs run in a pinned Playwright container with a deterministic recipe: fonts ready, DPR 1, animations off, a ready attribute, a frozen clock. (ADR 0011, INT-20261028-04)
- [ ] **VIS-02** Baselines are **never auto-accepted**. CI fails if a baseline is missing, if `git status` changes, or if the baseline set doesn't match the manifest. Only a human, via `bin/visual update`, accepts baselines. (ADR 0011)
- [ ] **VIS-03** PRs run visual-core (≤40 renditions). Nightly and release runs cover the full set (≤400). A determinism self-test (identical hashes) blocks release. (ADR 0017)

**LLM: context bundles (core)**
- [ ] **LLM-01** (scenario selector delivered in v0.12; remaining: story, section, tier, tag, all) `mix fablebook.bundle <selector>`, plus **Copy for LLM** and **Download context** in the workbench. Selectors: scenario, story, section, tier, tag, all. (ADR 0010, INT-20261028-04)
- [ ] **LLM-02** (`BUNDLE.md` and `bundle.json` delivered in v0.12; remaining: `context/` and `scenarios/<id>/`) Bundle layout (ADR 0010):
  - `BUNDLE.md` and `bundle.json` (schema `fablebook.bundle/1`)
  - `context/`: DESIGN.md, the tokens used, glossary hits, voice, personas/jobs, a PRODUCT.md excerpt
  - `scenarios/<id>/`: PNG shots, `aria.yaml`, markup, styles, measurements, a11y, copy
- [ ] **LLM-03** A token-budget allocator with summary/standard/full detail levels. It tiles tall views by viewport height, switches to grid contact sheets past 20 images, and reports what it dropped. (ADR 0010)
- [ ] **LLM-04** (no-browser level delivered in v0.12; remaining: `--browser`) Two capture levels: no-browser capture in pure Elixir, and opt-in `--browser` capture that shares the visual capture pipeline. (ADR 0010, ADR 0018)
- [ ] **LLM-05** Evidence is keyed by render hash. Stale or missing evidence is labelled and never presented as current. (ADR 0010)
- [ ] **LLM-06** The manifest (`index.json`, `components.json`) is served at the mount and written by `mix fablebook.manifest`, with drift checking. `llms.txt` and `llms-full.txt` are included. (ADR 0009)
- [ ] **LLM-07** A committed JSON Schema with a `Fablebook.Bundle.validate/1` round-trip, three golden bundles, a determinism property, and size budgets (≤~7.5k text tokens and ≤1.5 MB per scenario). (ADR 0010)
- [ ] **LLM-08** Bundles take one `--focus` from the closed list (explore, critique, copy, a11y, layout, consistency, brand, compare, journey, motion). Each focus has its own rubric digest and reading order in `BUNDLE.md`. Adding a focus requires an ADR. (ADR 0010, INT-20261028-12)

**JOURNEY: transitions between screens**
- [ ] **JOURNEY-01** **Journeys** are linear lists of **Steps** (each a scenario plus the user action that leads on), declared in the job's canon file. Each alternative path is its own journey. The catalog build checks that every referenced scenario exists. (ADR 0012, INT-20261028-12, INT-20261028-14)
- [ ] **JOURNEY-02** Step checks: the step's action must exist as an interactive element with that accessible name in the step's rendition (dead-end check), and its label must match (copy-drift check). Across steps, the Shell's navigation must be identical, and the same terms must be used for the same things. (ADR 0024, INT-20261028-14)
- [ ] **JOURNEY-03** The workbench shows a journey as a filmstrip of its steps. The `journey` bundle focus sends the whole flow to an LLM. (ADR 0010, INT-20261028-12)

**MOTION: animation as a first-class lane** (ADR 0025)
- [ ] **MOTION-01** The workbench has a Motion panel. It can pause and scrub every canvas animation on a timeline, play at 0.1×, 0.25× or 0.5× (a time shim stops LiveView timers from cutting animations short), and show a filmstrip at 0/50/100/150/200/300 ms plus the settled state. (ADR 0025, INT-20261028-12, INT-20261028-13)
- [ ] **MOTION-02** The canon has motion tokens, with strong default easing curves that override Tailwind's weak default. Computed durations and easings must be on-token. (ADR 0025, INT-20261028-13)
- [ ] **MOTION-03** Strict motion checks: no `transition: all`, no animated layout properties, no ease-in on enter, no `scale(0)`, UI motion at most 300 ms unless tagged marketing, hover motion only inside `(hover:hover)`, and nothing moves under reduced motion. (ADR 0025, INT-20261028-13)
- [ ] **MOTION-04** LiveView motion lints: `JS` `time:` must equal the CSS duration; `blocking: true` is flagged on decorative transitions; `JS.show` without `display:` is flagged on flex or grid; `stream_delete` without an exit animation is flagged. (ADR 0025, INT-20261028-13)
- [ ] **MOTION-05** Scenarios carry a `motion_tier:` (keyboard, frequent, occasional, rare), linted against the frequency gate. (ADR 0025, INT-20261028-13)
- [ ] **MOTION-06** A CI motion lane baselines and diffs seeked filmstrips. Ordinary visual diffs keep animations off. The installer adds the reduced-motion custom variant and the doctor checks for it. (ADR 0025, ADR 0011, INT-20261028-13)
- [ ] **MOTION-07** The `motion` bundle focus provides `motion.json` (keyframes, timing, easing, 16 ms samples), a filmstrip contact sheet, and reduced-motion frames, never video. The bundle says that judging feel needs a person watching at 0.25×. (ADR 0025, ADR 0010, INT-20261028-13)

**UX: additional quality dimensions** (`docs/research/MOTION-AND-UX-DIMENSIONS.md`)
- [ ] **UX-01** Any scenario can be viewed in forced interaction states (hover, focus-visible, active, disabled) without a mouse. A check confirms each state looks different from rest and that `phx-click-loading` is styled. (ADR 0024, INT-20261028-13)
- [ ] **UX-02** Form checks: label association, `aria-invalid`/`aria-describedby`, errors only after a field is touched (`used_input?`), autocomplete and inputmode, no placeholder-only labels. (ADR 0024, INT-20261028-13)
- [ ] **UX-03** A layout-shift check during a scripted load, and a check that skeletons match the final content size. (ADR 0024, INT-20261028-13)
- [ ] **UX-04** An RTL logical-property lint (`ms-`/`start`, not `ml-`/`left`) and locale-formatting checks: flag English-formatted numbers and dates under non-English locales, and require `<time datetime>`. (ADR 0024, INT-20261028-13)
- [ ] **UX-07** An optional Credo check for apps whose Book declares Gettext: it flags user-visible literal text in `~H` not wrapped in `gettext`. Waivable with a reason, e.g. for brand names. (ADR 0024, INT-20261028-12, INT-20261028-14)
- [ ] **UX-05** A destructive-dialog guard: cancel must not be visually weaker than a destructive confirm. Plus a glossary-based confirmshaming lint. (ADR 0024, INT-20261028-13)
- [ ] **UX-06** Copy lint benchmarks: button word count, title and error length, sentence length, reading grade per persona, and generic labels such as "Click here" or "Submit". (ADR 0024, INT-20261028-13)
- [ ] **UX-08** Feedback and focus checks: toasts use a live region with the right politeness, never steal focus, last at least 5 s or can be paused, and can be dismissed; modals trap focus and return it on close; focus survives a LiveView patch; every error state offers an action. (ADR 0024, INT-20261028-13, INT-20261028-14)

**SKILL: agent skills**
- [ ] **SKILL-01** Fablebook ships small skills (`fablebook`, `fablebook-review`, `fablebook-motion`, `fablebook-canon`), installed via `usage_rules` sync or `mix fablebook.skills.install`. Installs are version-stamped and never overwrite user edits. (ADR 0010, INT-20261028-12, INT-20261028-13)
- [ ] **SKILL-02** Rules live in checks with stable ids, and bundles carry a short, credited digest for each focus. Upstream skills (impeccable, ux-writing, review-animations, emil-design-eng) are named when installed and suggested as optional otherwise. They are never installed silently. (ADR 0010, INT-20261028-13)

**SEC: security**
- [ ] **SEC-03** CSP nonces everywhere (`csp_nonce_assign_key`). No `eval` or `new Function`. The Canvas is a same-origin iframe: `frame-ancestors 'self'` is its framing control, and no iframe attribute is claimed as confinement because same-origin content can undo it. The real controls are no eval, the signed topic, the dev-only mount, CSP nonces and `frame-ancestors 'self'`. (ADR 0005, ADR 0003, INT-20261209-04)
- [ ] **SEC-04** (delivered for the one-Scenario bundle in v0.12; reaffirm for wider selectors) Bundle redaction strips paths, env values, hosts, secret-shaped strings and session/CSRF tokens. A `redact:` hook is available. (ADR 0010)
- [ ] **SEC-05** Size caps per control type (`:state_too_large`), path containment for `--out` and the editor (`:path_rejected`), and descriptions/Markdown escaped by default. (ADR 0004)

**PERF: deterministic gates**
- [ ] **PERF-01** Catalog scaling: t(5000)/t(500) < 15, 5000 scenarios ≤ 1.5 s, no `Code` calls during the build. (ADR 0015, INT-20261028-01)
- [ ] **PERF-02** Mount and render reductions stay within 1.25× the committed reference measurement, and the maximum render over 10k iterations is ≤ 50 ms. (ADR 0015)
- [ ] **PERF-03** A control change produces a WebSocket diff ≤ 4 KB, and the sidebar is never re-sent. (ADR 0015)
- [ ] **PERF-04** Session heap ≤ 3 MB. A leak test over 10k events stays within 1.2× steady state. Fablebook adds 0 ETS tables and 0 processes to the host. (ADR 0015)
- [ ] **PERF-05** Host compile overhead ≤ 15% with 500 stories (nightly/release lane). Touching one component recompiles at most one story. (ADR 0015)
- [ ] **PERF-06** A sibling `bench/` project (Benchee) tracks p50/p99/p99.9/max against committed reference measurements with sensitivity controls. It is advisory only. (ADR 0015, INT-20261028-01)

**TEL: telemetry and errors**
- [ ] **TEL-01** Spans named `[:fablebook, domain, action, *]` are catalogued in `Fablebook.Telemetry.events/0`. A test confirms every listed event is emitted and nothing unlisted is. (ADR 0016, INT-20261028-01)
- [ ] **TEL-02** Metadata is whitelisted to ids, counts and enums. Fablebook never attaches handlers. A LiveDashboard metrics recipe is documented. (ADR 0016)
- [ ] **TEL-03** Errors use `%Fablebook.Error{type:}` with the closed set in DOMAIN-MODEL §2. Declaration mistakes raise `CompileError` with file, line, value and a fix. Error messages have snapshot tests. (ADR 0016)

**INST: install, generators, upgrade**
- [ ] **INST-01** `mix igniter.install fablebook` mounts `/dev/fablebook` inside `dev_routes` and sets up `elixirc_paths`, live_reload, the formatter, the Book (`components:` seeded), a welcome page and a sample story. It never touches `app.js` or the Tailwind config. (ADR 0019, INT-20261028-01)
- [ ] **INST-02** `mix fablebook.gen.story Module.fun`. (ADR 0019)
- [ ] **INST-03** `mix fablebook.doctor [--ci]`, built as a pure core with a thin shell. (ADR 0019)
- [ ] **INST-04** `mix fablebook.migrate.phoenix_storybook`, an Igniter converter (Variation → Scenario, VariationGroup → Group). (ADR 0019, ADR 0023)
- [ ] **INST-05** The day-0 "aha" comes in under 5 minutes: auto-discovered components rendering in the host's real CSS. (ADR 0019, INT-20261028-01)
- [ ] **INST-06** `docker compose up` runs a demo of the operator host app, with no database and pinned image digests. (ADR 0019, INT-20261028-01)
- [ ] **INST-07** A documented convention, with a small helper, so that libraries generating UI into a host (sigra, Crosswake) also generate host-owned Fablebook stories for it. Dogfooded first in sigra. (ADR 0019, INT-20261028-12)

**DOCS**
- [ ] **DOCS-01** Exactly the 12 ExDoc guides listed in ADR 0019, plus cheatsheets and `llms.txt`. Troubleshooting headings are the canonical error strings. (ADR 0019, INT-20261028-01)
- [ ] **DOCS-02** Comparison and migration content for phoenix_storybook and Storybook, plus security-model and limits sections. (ADR 0019)
- [ ] **DOCS-03** `UPGRADING.md` per minor release, a compatibility matrix, and a deprecation policy. (ADR 0019, ADR 0007)
- [ ] **DOCS-04** Fablebook's own brand book is made with abracabrand through the two-session process. It covers the mark, docs site, README, Hex page and social card. The workbench chrome stays ink-on-neutral. (ADR 0013, INT-20261028-15)

**A11Y**
- [ ] **A11Y-01** The workbench chrome meets WCAG 2.2 AA (ADR 0013, INT-20261028-04):
  - landmarks and skip links
  - a disclosure-list sidebar and live regions
  - keyboard-resizable separators and a combobox palette
  - 24 px targets and reflow at 320 px
  - a computed contrast matrix across light, dark and high contrast
- [ ] **A11Y-02** The chrome passes Fablebook's own sweep (dogfooding). (ADR 0013)

**QA**
- [ ] **QA-01** StreamData invariants: cast, URL state, id stability, manifest determinism, no new atoms, bounded render, frontmatter, contrast maths, telemetry metadata. (ADR 0014, INT-20261028-01)
- [ ] **QA-02** Muex mutation testing runs weekly on the critical modules. Score floors only go up, and dropping below one blocks the release PR. (ADR 0014, INT-20261028-01)
- [ ] **QA-03** Igniter.Test golden and idempotency tests, a clean-room tarball consumer, a tarball allowlist test and an API-surface snapshot test. (ADR 0014, ADR 0019)
- [ ] **QA-04** Two host apps: `hosts/vanilla`, and an adversarial `hosts/operator` that exists as a skeleton from phase 1. (ADR 0020, INT-20261028-01)
- [ ] **QA-06** Five showcase twins in `hosts/operator`, one Book per product (seven Books: Logistify has three): Chatly, Logistify, Finanza, Shopadelic, Clinicly. Each has an abracabrand-built brand book, full canon, Shell, Areas and Screens, and a visually distinct style. Logistify, Chatly and Clinicly are built in the design-canon phase; the rest come before 1.0. They power the demo, docs screenshots and golden bundles, and never ship in the package. (docs/research/TWINS.md, INT-20261028-08)
- [ ] **QA-05** One regression test per phoenix_storybook footgun listed in CLEARANCE C2. (ADR 0014, INT-20261028-04)

**CI / REL / COMPAT**
- [ ] **CI-01** Exactly three workflows; `ci.yml` stays ≤250 lines with one required `ci-gate` check. A test enforces these caps. PR p50 ≤ 7 min is a feedback-time objective measured from CI history; weekly p50/p95 reports keep overages visible without making timing a release or phase-closure gate. (ADR 0017, INT-20261028-02, INT-20261106-01)
- [ ] **CI-02** Nightly runs the full suite, Firefox/WebKit and the canary. Release PRs run the heavy suite, and any open `quality-regression` issue blocks the release. (ADR 0017, INT-20261028-04)
- [ ] **COMPAT-01** Floor: Elixir 1.18 / OTP 27, Phoenix 1.8.17, LiveView 1.2.9 (`mix.floor.lock`). Latest lane: Elixir 1.20 / OTP 29. Canary: LiveView main. The `ComponentInfo` contract test runs on all three. Phoenix 1.8.17 is the current security minimum under later owner authorization INT-20261121-03, superseding the historical 1.8.9 wording. (ADR 0007, ADR 0008, INT-20261028-18, INT-20261121-03)

**INTENT**
- [ ] **INTENT-01** `.planning/intent/` stays authoritative. `test/planning/intent_test.exs` enforces that sources are add-only, that INT ids are valid in full form, and that every REQ line cites at least one INT or ADR. (ADR 0021, INT-20261028-04)

### Out of Scope

**Deferred on purpose.** They are named here so they don't get lost.
- Static export with a "Needs server" badge: deferred to v1.x. The render seam ships now. (ADR 0022, INT-20261028-05)
- An MCP adapter over bundles: deferred to v1.x. The manifest and bundles are the 1.0 contract. (ADR 0009)
- An L4 LLM-judge recipe built on impeccable: deferred to v1.x. Fablebook produces the context; judging stays advisory. (ADR 0010)
- Discovering stories shipped inside dependencies (`priv/fablebook`): deferred to v1.x. (LESSONS-LEARNED)
- A public `Fablebook.Panel` behaviour: deferred until two real external requests. (ADR 0009)
- A hosted interactive mode (a prod mount behind auth): deferred to v2. 1.0 refuses to compile in prod. (ADR 0006)
- Print-style, data-visualization, content-density, information-scent and pre-checked-consent checks: deferred to v1.x. (INT-20261028-13)
- Event record/replay for interactivity in static exports: deferred to v2.

**Not doing:**
- Inline (non-iframe) rendering in 1.0. It is the incumbent's root cause of CSS and hook breakage. (ADR 0003)
- An addon/plugin marketplace. Storybook's addons break on every upgrade. (ADR 0009)
- White-labelling the workbench chrome. By the Pareto principle, there's no payoff for this audience. (INT-20261028-01)
- An MDX-style docs format. Plain Markdown and HEEx pages are enough, and docs come from source. (ADR 0013)
- Saving playground edits to disk from the browser. That would add a write surface with risk close to eval. (ADR 0004)
- Auto-permutation and knob-combination grids. Scenarios are equivalence classes for real situations. (INT-20261028-04)
- Comments or collaboration inside Fablebook. Use the PR. (ADR 0013)
- A hosted visual-regression service, or auto-accepted baselines. Humans accept baselines. (ADR 0011)
- React or any JS framework in the chrome. We dogfood LiveView. (INT-20261028-01)
- LiveView 1.1 or older Phoenix. No legacy support. (ADR 0007, INT-20261028-01)
- A Node toolchain for adopters. Playwright is opt-in and dev/CI-only. (ADR 0018, INT-20261028-02)
- Rendering anything the Phoenix app doesn't render. Native iOS/Android previews, LiveView Native, and pre-rendered external artifacts are out of scope. Renderers are dispatched by subject kind internally, so Elixir-rendered emails and PDFs could become subject kinds later. Mobile means mobile web and PWAs in 1.0. Crosswake interop is limited to web-only shell-frame previews. (INT-20261028-10)
- Figma or Sketch integration. Fablebook replaces the need for design tools for solo developers and tiny teams. (INT-20261028-10)
- A watch device frame. Watches don't run web apps or PWAs. (INT-20261028-14)
- Video capture as review evidence. Filmstrips and `motion.json` are the evidence; video is at most an optional artifact for people. (ADR 0025)
- Localized chrome in 1.0. Copy is English-first, with i18n-ready strings. (ADR 0013)
- Any LLM API dependency, or a paid service in CI. Fablebook produces context; the judge is advisory. (ADR 0010)

## Context

- **Delivered v0.12:** Phase 13 lifted the bundle into the library (`mix fablebook.bundle`), vendored the HTML tokenizer, and added whole-bundle redaction, the `redact:` hook and containment. Review and security audit found and fixed critical character-reference and redaction bypasses before close. PRs #123 to #127 merged on green exact-head CI; the audit is `tech_debt` with no blockers.
- **Delivered v0.11:** Phase 12 added typed Scenario controls, canonical URL state and history, safe Draft Scenario copy, and hostile-input security coverage. PR #120 and exact-head CI [47460596093](https://github.com/szTheory/fablebook/actions/runs/47460596093) delivered the scope. The audit records four requirements and four flows complete, with no blockers; seven responsive/long-content viewport checks remain explicitly unobserved under Owner acceptance. No new dependency enters production. See the [v0.11 closeout](milestones/v0.11-CLOSEOUT.md).
- **Delivered v0.8:** One fixed, source-pinned operator Scenario now generates a deterministic Markdown/JSON context bundle through the shared Canvas renderer. The implementation was delivered in PR #110 with green exact-head and post-merge main CI; the [milestone audit](milestones/v0.8-MILESTONE-AUDIT.md) records full scoped coverage and its non-blocking debt. Existing floor pins `phoenix_live_view` 1.2.9 and `plug` 1.20.3 have medium advisories recorded for a separate follow-up. No dependency pins changed, and no browser run, release, deployment or remote publishing occurred. See the [v0.8 closeout](milestones/v0.8-CLOSEOUT.md).
- **Delivered v0.7:** The first local Fablebook catalog and compiled Logistify operator Book are delivered through the real Phoenix host Canvas in development/test only. PR #106 and its exact-head receipt are in the delivery registry; post-merge main and release-workflow receipts are in the v0.7 closeout. No backend, persistence, external writes, release, or deployment was included. The audit's accepted debt and preserved limits are in [v0.7-CLOSEOUT.md](milestones/v0.7-CLOSEOUT.md).
- **Delivered v0.2:** Contract/static evidence only; no production code, workflow or dependency changes. Independent exact-lane findings and symmetric selection feed the existing Elixir/Phoenix core/floor test lanes. Full delivery and diff measurements are in milestones/v0.2-CLOSEOUT.md.
- **Delivered v0.3:** Five test/support files add 816 lines of source-backed static evidence and controls; no runtime library code changed. The existing Elixir/Phoenix core/floor lanes and their hosted delivery gates remain in use.
- **Delivered v0.4:** Planning and evidence artifacts only; no application source, dependencies, or runtime behavior changed. Three phases, nine plans and 14 tasks delivered through PRs #90–#92. The aggregate gate, candidate-null decision, actual-library collision stop, Macro checkpoints, SEC-01 owner and Walking Skeleton block remain unchanged.
- **Delivered v0.6:** Evidence and one existing dependency lock patch only; no application behavior, product UI, Book, or runnable demo was added. Phase 7 passed 4/4 goal verification, Nyquist validation, and its declared security review. PR #96 and post-merge main CI passed; the exact receipts and all bounded limits are in the v0.6 archive. Three inherited deferred records remain unresolved and acknowledged for carry-forward.
- **Delivered v0.5:** Planning and test-support evidence only; no application source, dependencies, or runtime behavior changed. Phase 6 delivered the exact four-key supplement and checker through PR #93; PR #94 separately fixed the archived-evidence test path. The 9,712-row complement and every prior safety stop remain unchanged.
- **Milestone review:** Product description and Core Value remain applicable; the description distinguishes the intended authored-Scenario bundle capability from the single fixed Scenario delivered in v0.8. Out of Scope decisions and constraints remain applicable. No Business Context section exists. The wider v1 commitments remain directional; no next milestone is selected. The dormant CLI/API seed preserves the owner's operator-UI-first sequencing and the distinction between coding-agent and operations-agent jobs. v0.11 did not close the guard aggregate or unblock `walking-skeleton`.

- **Ecosystem (verified 2026-10-28):**
  - Phoenix 1.8.16 and LiveView 1.2.13 are current; there is no Phoenix 1.9.
  - Tailwind v4 plus daisyUI are the generator defaults.
  - Colocated hooks and CSS work only through the host's `app.js`/`app.css`.
  - `__components__/0` exposes attr/slot metadata, but it is undocumented and sorted by name.
  - Details: `docs/research/STACK-FACTS.md`.
- **The incumbent, phoenix_storybook 1.5:**
  - Its playground allowed remote code execution until 1.1 (CVE-2026-8467).
  - Inline CSS isolation is its most common pain.
  - Hooks, slots and complex attrs break.
  - It breaks on every Phoenix/LiveView minor.
  - It has no manifest in test, no viewport control and weak CSP.
  - Open asks include auto-generated stories, agent export and visual regression.
  - Details: `docs/research/LESSONS-LEARNED.md`; Fablebook's audit of the 2026-11-18 Scrypath handoff is in [SCRYPATH-HANDOFF-AUDIT-2026-11-18.md](research/SCRYPATH-HANDOFF-AUDIT-2026-11-18.md).
- **Other ecosystems:**
  - Storybook 9–10 reorganized around "stories as tests" and AI manifests/MCP after criticism of its bloat.
  - Ladle showed that batteries included, URL state and instant boot win users.
  - Lookbook (Rails) is the closest server-rendered analog. Its top asks: theme switcher, viewport presets, several examples per window, deployability.
  - Histoire contributes the grid of variants; React Cosmos, the renderer seam; Widgetbook, the lesson that visual tests need fixed states.
- **The owner's prior work:**
  - The owner already uses phoenix_storybook in four repos.
  - They wrote the UI-quality methodology Fablebook implements: fractal stories, persona fixtures, L1–L5 layered checks, ratchets.
  - They have established conventions for embedded LiveView UIs and a canonical Hex release skill.
  - Details: `docs/research/OWNER-DNA.md`.
- **Interop:**
  - abracabrand: brand books with a narrow DTCG subset and `uses` contrast rows.
  - impeccable: PRODUCT.md, DESIGN.md, a critique rubric.
  - Details: `docs/research/LLM-CONTEXT-AND-CANON.md`.
- **Personas:** see `docs/research/PERSONAS-JTBD.md`. The evaluator, the AI agent and the owner-as-library-author decide adoption.
- **Dogfood fleet:** mailglass demo, accrue_admin, scrypath_ops and threadline. All are on LiveView 1.1.x today and need to upgrade first (OPEN-QUESTIONS Q2).
- **Vocabulary:** `GLOSSARY.md` is the only source of terms. Key words: Book, Workbench, Canvas, Story, Subject, Scenario, Situation, Group, Attrs/Slots, Control, Preset, Override, Globals, Tier, State class, Waiver, Coverage, Canon, Term, Voice, Persona, Job, Twin (a fictional organization the UI serves), Citation, Rendition, Probe, Check, Evidence, Finding, Ratchet, Known findings, Baseline, Golden, Verdict, Review queue, Journey, Step, Direction, Theme, Draft, Catalog, Manifest, Bundle, Host app (a CI app).

## Constraints

- **Quality**: The north-star bar is never lowered. If a phase can't meet its gates, it splits. A gate can only be lowered by an owner-signed DECISION that cites an INT id. (ADR 0021, INT-20261028-04)
- **Tech**: Phoenix >= 1.8.17 and < 2.0.0 (owner-approved security floor, INT-20261121-03), LiveView >= 1.2.9 and < 2.0.0, Elixir ≥ 1.18 / OTP ≥ 27 only. Use public LiveView APIs only, except for one adapter around `__components__/0`. (ADR 0007, ADR 0008, INT-20261028-18)
- **Tech**: No runtime eval and no atoms from input, ever. (ADR 0004)
- **Tech**: Start zero processes in the host. No `name: __MODULE__` singletons. No `compile_env` outside config. No `:persistent_term`. (ADR 0005, ADR 0008)
- **Tech**: The canvas is always an iframe through the host's pipeline and root layout. Stories use only the app's real CSS classes; Fablebook provides placement CSS. (ADR 0003)
- **Dependencies**: Runtime deps are `phoenix`, `phoenix_live_view`, `phoenix_html`, `telemetry` and `nimble_options`. Optional: `igniter`, `earmark`, `phoenix_test_playwright`. Banned: jason, mdex, floki, any YAML library, `telemetry_metrics`. Copy-paste beats adding a dependency, and any new dependency needs an ADR. Adopters never need Node; Node is allowed only behind opt-in browser features. (ADR 0018, INT-20261028-02)
- **CSS**: The chrome uses a standalone Tailwind v4 build committed to `priv/static`, with a drift check. Never touch the host's `app.js` or Tailwind config. (ADR 0005)
- **Performance**: Gate on deterministic proxies (scaling ratios, reductions, diff bytes, heap, process count). Track tail latency in `bench/` only, never as a CI gate. (ADR 0015, INT-20261028-01)
- **CI**:
  - Exactly 3 workflows; `ci.yml` ≤250 lines; one required gate.
  - Report CI timing objectives; timing-only overages are tracked separately and do not block release or phase closure. Keep correctness, security and release checks unchanged. (ADR 0017, INT-20261106-01)
  - No `paths:` filters on triggers; actions pinned by SHA; `timeout-minutes` on every job.
  - No phase-numbered workflows or `verify.phaseN` tasks.
  - Build from the bootstrap skill's description, not by copying oarlock's current files (they have a PLT cache-key bug and Node scripts).
  (ADR 0017, INT-20261028-02)
- **Process**:
  - ≤5 plans per phase, about ≤3 days each. Every phase ends in a merged, green PR to main. Push on day 1.
  - No proof-only phases. Review loops are capped at 2.
  - A contract test is never edited in the same PR as the implementation it guards.
  - Use one sequential integer phase counter across bounded milestones. v0.2 Phase 1 is delivered and v0.3 is Phase 2; assign later IDs on milestone activation from the highest delivered integer. Do not wait for the full old product cycle. Preserve historical IDs in the archive and unfinished acceptance in the carry-forward register. (INT-20261101-02, INT-20261111-01, INT-20261112-04)
  - Clearance is a soak checked at the milestone audit, not a phase.
  (ADR 0021, INT-20261028-02, INT-20261028-03)
- **Honesty**: Report only what a tool or a human actually verified. A check that didn't run is `not-run`, never `pass`. (ADR 0010, INT-20261028-01)
- **Privacy**: No PII in git: no email addresses, no absolute home paths. Fixtures are synthetic. (INT-20261028-01)
- **Vocabulary**: Never call a scenario a "variant" or "variation". Never call the canvas a "sandbox". "Twin" means a fictional organization the UI serves; CI apps are "host apps". (ADR 0023)
- **Code style**: Idiomatic, minimal and self-documenting, with no comments that restate the code. ≤25 public modules at 1.0; everything internal gets `@moduledoc false`. (INT-20261028-01)

## Key Decisions

| Decision | Rationale | Outcome |
|---|---|---|
| Ship authored assets byte-copied to `priv/static` with a drift test instead of a Tailwind/esbuild build (v0.18 / Phase 25, ADR 0005 amendment, ADR 0018) | The chrome is already hand-authored plain CSS; a build tool would be a new dependency with no quality gain | Delivered in PR #178; the drift test fails on any divergence |
| Serve the assets from `<mount>/assets/css-:digest` and `js-:digest` through a compile-time-embedded plug (v0.18 / Phase 25, ADR 0005) | Matches the LiveDashboard pattern: no runtime filesystem read, immutable caching, stale-digest 404 | Delivered; plug tests and tarball checks pass |
| Publish the three hooks as one classic IIFE on `window.FablebookHooks`, merged by the host's one-line `hooks:` entry (v0.18 / Phase 25, ADR 0019) | Deterministic ordering before the host's deferred `app.js`; the installer never edits `app.js` | Delivered; Phase 26 wires both hosts and proves it in the browser |
| Validate `csp_nonce_assign_key` as a literal atom and carry it through the session MFA (v0.18 / Phase 25, ADR 0005) | A host-specific nonce key must reach the render, not just the router | Delivered; a custom key is proven end to end |
| Vendor a pure-Elixir HTML tokenizer and keep `lazy_html` test-only as an oracle (v0.12 / Phase 13, ADR 0030, ADR 0018) | Parse rendered markup in adopter dev environments without a new runtime dependency | Delivered; Tokenizer mutation floor 100 |
| Fail closed on any character reference a browser decodes that the bundle decoder cannot (v0.12 / Phase 13, found by security audit) | Close parser differentials that hid `javascript:` URLs and secrets | Delivered in PR #127; keep as a standing rule for any new decoder |
| Default bundle destination stays keyed by scenario id until the Owner signs off a Book and Story layout (v0.12 / Phase 13, Q39) | The path layout was a locked discuss decision | — Pending owner decision |
| Derive Controls from compiled declarations and keep invalid drafts apart from accepted Scenario values (v0.11 / Phase 12, ADR 0004, [discussion log](milestones/v0.11-phases/12-controls-and-url-state/12-DISCUSSION-LOG.md)) | Preserve a reviewable typed boundary and keep the last valid Canvas/URL stable while an author corrects input | CTRL-01 passed; connected tests cover all declared types, invalid draft retention, and recovery. PR #120 exact-head CI [47460596093](https://github.com/szTheory/fablebook/actions/runs/47460596093) passed. |
| Use canonical URL state for reload and browser history; reject malformed override sets atomically (v0.11 / Phase 12, ADR 0013) | Make the selected Scenario reproducible while retaining a bounded, typed parser boundary | CTRL-03 passed; the selected state, 2 KiB limits, invalid recovery, and Back/Forward path are covered. |
| Generate Draft Scenario text only from accepted values through a fixed serializer and user-initiated copy (v0.11 / Phase 12, ADR 0004, ADR 0013) | Keep runtime evaluation, input-derived atoms, file writes, and unrequested side effects out of the author flow | CTRL-06 passed; serializer, clipboard feedback, and scoped side-effect checks are covered. |
| Keep the responsive/long-content viewport gap explicit under the Owner's acceptance (v0.11 / Phase 12, INT-20261204-07) | Distinguish verified behavior from visual evidence that the available browser surface could not capture | The seven viewport backstops remain unobserved; no visual pass is claimed and no further UAT action is pending. |
| Keep test-only Muex/StreamData and run mutation floors only on approved triggers; retain both full CI lanes (v0.11 / Phase 12, ADR 0029) | Protect security guards while avoiding extra ordinary-PR work | Final CI passed. The fast boundary check took one second per lane; full suites remain the critical path, and this sample supports no safe coverage reduction. |
| Reuse one compiled Scenario identity and render seam across Canvas, generated tests, Bundle, and local Manifest (v0.10 / Phase 11, INT-20261203-04) | Keep one authored subject and its evidence aligned while making unsupported rendering and missing source evidence explicit | All six scoped requirements passed verification and 16/16 owner UAT; PR #117 exact-head CI and merged-main CI passed. The v0.10 audit found no blockers; wider stops remain unchanged. |
| Preserve operator-data and direct BookLive compatibility while keeping authored markup separate from request-only metadata (v0.10 / Phase 11, ADR 0022) | Avoid changing existing callers or rewriting authored identity to normalize host-owned request values | Both supported Scenario forms use the shared render path; digest checks ignore only allowlisted request metadata and remain sensitive to authored IDs, references, dates, and values. |
| Resolve rule citations only against explicit local authority records; missing or unrun evidence never passes (v0.10 / Phase 11, ADR 0024) | Keep evaluation deterministic and prevent network lookup or input-derived atoms | Strict, Draft, scoped Waiver, citation, and non-passing evidence behaviors passed the Phase 11 checks. |
| Keep generated tests and Manifest generation within existing development/test paths, with no new dependency or public route (v0.10 / Phase 11, ADR 0009, ADR 0014) | Preserve the adopter and production boundary while making local evidence repeatable | Generated cases, isolated fixture mounting, deterministic Manifest bytes, drift checking, and production exclusions passed. |
| Keep Bundle browser evidence not-run when the browser check covers the actual Canvas instead (v0.10 / Phase 11, INT-20261203-04) | Keep separate evidence types honest | Playwright verified both real Canvas states; Bundle browser-only evidence remains explicitly not-run. |
| Deliver v0.8 as one fixed local Scenario bundle with no broader selection, publication, or production surface (INT-20261126-02, INT-20261126-03) | Exercise the minimum shared render seam while keeping source, output, and runtime boundaries reviewable | BND-01–05 passed; PR #110 and exact-head/main CI passed. The bundle is local development/test output, and the Book and task remain excluded from production. |
| Declare the documented required `:scenario` map attr on `Fablebook.Render.operator_content/1`, with no slots (INT-20261126-03, ADR 0003, ADR 0022) | Make the presentational component Contract explicit and use Phoenix's declared attrs as the bundle Contract source | The Owner-approved declaration and projected Contract are verified in Phase 9; Canvas and bundle share the renderer. |
| Keep floor dependency pins unchanged and review CI changes only when measured evidence supports them (INT-20261126-03, INT-20261125-08) | Dependency changes and CI restructuring were outside this bounded scope | Existing floor advisories are recorded as follow-up debt; exact-head and main timing did not justify changing gates or coverage. |
| Close v0.7 at the first inspectable Book boundary and preserve the future agent-tooling seed (INT-20261120-14, INT-20261125-07) | Deliver the owner-selected local operator UI first; preserve Jobs to Be Done, personas, domain vocabulary, and provenance as discovery inputs before considering a CLI or authenticated API | All eight v0.7 requirements passed; the audit is `tech_debt`; the CLI/API seed remains dormant. Authentication and write authority remain unselected. |
| Review CI timing after every run and optimize only when measurements support a safe change (INT-20261125-08) | Reduce iteration time and waste without weakening correctness, security, or coverage | Exact-head and post-merge Phase 8 lanes overlapped; full test lanes dominate. No safe pipeline change is supported by these measurements. |
| Close v0.6 at the bounded evidence and owner-decision boundary (INT-20261119-05, INT-20261119-06) | Preserve the aggregate gate, evidence limits, and downstream scope while delivering a current reviewable reconciliation | Phase 7 is delivered; candidate remains null, implementation unauthorized, and no next milestone is selected. |
| Apply only the owner-approved LiveView security rebaseline (INT-20261120-07) | Remove the hosted advisory failure without expanding package scope or rescanning the retained floor | Only the existing core LiveView lock tuple changed; Hex audit and required hosted CI passed. |
| Close v0.5 against its scoped evidence and carry older records forward (INT-20261119-04) | Complete the authorized milestone while preserving immutable evidence and all existing safety limits | v0.5 is archived under `override_closeout`; GSR-07 and the evidence flow pass, three inherited v0.1 deferred records remain unresolved, and no next milestone is selected. |
| Keep the v0.4 evidence milestone bounded and carry unresolved records explicitly (INT-20261119-02) | Preserve the historical Phase 3 pass and archived v0.1 evidence while allowing a useful new planning boundary | v0.4 is locally archived under `override_closeout`; the stale Phase 3 and Phase 4 reports remain unchanged, the old deferred source hash is preserved, and the guard aggregate remains open. The authorized EX-177 continuation can be planned only if typed gates pass. |
| Keep Phase 6 additive and value-only (INT-20261119-01, INT-20261119-03) | Reuse reviewed facts without reopening Phoenix source or claiming exhaustive caller closure | The supplement covers exactly four keys and the exact 9,712-row complement; recorded Phoenix paths remain values, one observed `run/1` caller per lane remains non-exhaustive, and all earlier stops remain open. Phase verification passed and PR #93 merged after green exact-head hosted CI; PR #94 separately delivered the archived-path test support. |
| Retain the selected tracing-front matcher (v0.2 / Phase 1, INT-20261111-11) | Independent exact-lane source review distinguishes caller callbacks and the fixed native boundary from evaluator or atom-creation behavior | PR #85 delivers static dispositions and individual both-lane witnesses with green candidate/main CI. Only EX-010 advances; runtime safety and aggregate/product gates remain open. |
| Select Story Model and Catalog with regression continuity (v0.9 / Phase 10, INT-20261201-02) | Build only after the latest reviewed main and delivered Phase 8/9 receipts are reconciled; retain existing navigation, Canvas and bundle contracts | Selected `story-model:1` after its typed Phase 8 prerequisite passed. Upstream research is committed; scoped requirements and roadmap approval are pending. No implementation has started; all inherited safety stops remain unchanged. |
| Close only the verified ASN.1 RTT slice (v0.3 / Phase 2, INT-20261111-13) | Exact lane membership, source/caller evidence and individual controls can be independently checked against final delivery receipts | v0.3 is archived under `override_closeout`; GRC-04–06 passed after reviewed PR #88 and green final-head/main CI. The full EX-107 remainder, runtime limits, collision owner stop and wider gates stay open; no next scope is selected. |
| Validate lane-selection policy before expensive suites (v0.2 / Phase 1) | Broad tests exposed two wrong-lane tests and an unsupported custom exclusion | Symmetric core/floor tags, wrong-lane and unrelated-tag negatives, cheap CI-shape/lint first and a final focused review preserve coverage while avoiding repeated broad failures. |
| Source-bind the bounded ASN.1 generator-dispatch slice (Phase 01.1.1.18) | Distinguish caller-prefix atom creation from existing-atom lookup and fixed literal data using independent exact-lane reviews | Two mirrored static patterns cover three exports; individual exclusions, source/caller controls and candidate CI passed in merged PR #79. Upstream internal-IR Prefix provenance stays an explicit evidence limit; SEC-01 remains with Phase 5. |
| Verify Hex docs recovery locally when the published release already has docs (Phase 01.1, INT-20261108-01) | Do not alter a public package just to manufacture a missing-docs test case | Fake API contract cases cover docs absent and present; the real docs generator passed `--dry-run` without uploading |
| End GSD flows with the next command; distinguish merge readiness from pending phase observations (INT-20261029-09) | Keep useful work moving and make the next action explicit | Merge green scoped PRs under existing checks; retain scheduled evidence; auto-advance stays off |
| Automate verification by default; hand off only irreducible checks (INT-20261029-08) | Reduce owner toil and repeated UAT; add CI coverage when it has recurring value | `.planning/VERIFICATION.md` maps criteria to evidence, reuses approvals, and requires CI speed reviews to preserve gates; Phase 1 evidence is in `01-UAT.md`; GSD auto-advance stays off |
| Allow validation-only publication for the named delivery-evidence items (ADR 0026, INT-20261101-01) | PR CI and merge identity cannot be verified before a PR exists or is merged | For Phase 01.1.1.3.1.3 only, publish a draft to collect exact-head CI; merge only after all required checks and markers pass; complete the phase only after independent merge identity verification. Other high findings still block. |
| Reset and split the oversized roadmap (INT-20261101-02, INT-20261111-01) | Deeply nested IDs and a whole-product milestone obscured bounded progress | PR #83 activates v0.2 / Phase 1; the old cycle is superseded/incomplete and future product owners are mapped separately. INT-20261112-04 corrects the numbering policy: v0.3 is Phase 2 and later milestones continue globally. |
| Stories are compiled `.ex` modules in `storybook/` (ADR 0001) | No eval surface; manifest available in test; colocated hooks work | — Pending |
| Scenarios are functions; slots are never strings (ADR 0002) | The string round-trip caused the incumbent's root bugs and its CVE | — Pending |
| Iframe canvas through the host's pipeline and root layout (ADR 0003) | Fidelity is the product; it removes CSS and hook isolation problems | — Pending |
| No eval, no atoms from input (ADR 0004) | The design lesson of CVE-2026-8467 | — Pending |
| LiveDashboard-style packaging, zero processes (ADR 0005) | A proven pattern in the owner's own libraries | — Pending |
| Dependency in all envs, with a compile-time prod guard (ADR 0006) | Router macros expand even inside a false `if` | — Pending |
| Floors: Elixir 1.18, Phoenix 1.8.17, LiveView 1.2.9, open below 2.0 (INT-20261121-03, ADR 0007) | No legacy; stdlib JSON; the LiveView security floor | — Pending |
| Pure catalog; ids from module and function (ADR 0008) | Same in dev and test; every scenario is addressable | — Pending |
| Manifest yes; MCP and plugin API not in 1.0 (ADR 0009) | Avoids Storybook's addon breakage | — Pending |
| The LLM context bundle is core (ADR 0010) | The owner's main motivation | — Pending |
| phoenix_test_playwright with a reversal trigger (ADR 0011) | One ExUnit runner; both options spiked in phase 1 | — Pending |
| Canon in `design/` as Markdown plus DTCG (ADR 0012) | Interop with external brand-book sources and LLMs; no YAML dependency | — Pending |
| Workbench UX (ADR 0013) | Clearer than Storybook | — Pending |
| Deterministic performance proxies (ADR 0015) | Tail latency on shared runners is noise | — Pending |
| Three workflows, one gate (ADR 0017) | CI bloat was the owner's biggest velocity tax | — Pending |
| Strict by default; Waivers only (ADR 0024) | Shifting best practice left is the point of the product | — Pending |
| Motion is a first-class lane (ADR 0025) | The owner's top UX priority; prior tools leave motion as a blind spot | — Pending |
| Static export in v1.x; render seam now (ADR 0022) | Keeps the 1.0 design uncompromised | — Pending |
| Four tiers Primitive…Screen; "Scenario" (ADR 0023) | One clear question per tier; "variant" collides with `attr :variant` | — Pending |
| Preserve research ordering and the five-plan cap (INT-20261028-16, INT-20261111-01, OPEN-QUESTIONS Q6) | The original 35-phase cycle was too broad; acceptance must survive smaller milestones | The single-cycle packaging is superseded; 34 future phases retain explicit owners across 12 future milestones. |
| Mirrored source and BEAM guard tiers with derived reachability and boundary contracts (ADR 0004, INT-20261029-04) | Quoted and module-body calls need source inspection; generated probes and both-lane sweeps keep tier entries live | Verified in Phase 01.1.1, PRs #15–#20; SEC-01 remains Pending for Phase 5 |
| Parser disposition, unswept OTP apps, and carried-exclusion audit remain separate owned work (INT-20261029-02) | Keep the scoped phase complete without claiming the transferred guarantees | Open in Phase 01.1.1.1; accepted computed-dispatch and write-then-load residuals retain the Phase 5 backstop |
| Absolute Elixir module names bypass local alias expansion (01.1.1-REVIEW CR-01) | A local alias must not hide a root-qualified quoted call | Fixed in PR #20; source-only fixture and direct/apply/benign controls pass on both lanes |
| Keep CN-001 and CN-004 identities while closing their bounded source-authority gaps (Phase 01.1.1.13) | Existing ledger rows remain the authority; closures need complete exact-lane source and caller evidence | Both rows have integrated core/floor evidence and applicable coverage controls; the broader exclusion audit and Phase 01.1.1.1 aggregate remain open |
| Keep CN-004's exact `Plug.Builder.compile/3` coverage separate from broader expansion ownership (Phase 01.1.1.13) | The source-backed boundary is in scope, while the broad expansion and Macro caller-AST decisions belong to existing owners | The exact live match maps to independent boundary coverage; broader expansion policy was left unchanged |
| Review ASN.1 external-transform helpers from lane-specific source and their caller paths (Phase 01.1.1.17) | An Xref edge alone cannot determine whether caller-controlled input reaches atom creation | Both selected EX-107 helpers are fixed-shape data transforms; no atom-creation tier was added, and all remaining EX-107 matches stay pending |
| Bind delivery evidence to a clean tested candidate (Phase 01.1.1.13) | Local lane results and required CI must identify the same reviewed commit | PR #47 merged after exact-head checks; the test-only TAP formatter is opt-in, and no aggregate, SEC-01, or Phase 2 gate was closed |

## Roadmap constraints (for the roadmapper)

The numbered list below is the historical product-family outline, not active phase numbering or a request to repeat delivered bootstrap work. Current bounded milestones and prerequisites are in references/PRODUCT-ROADMAP.md and PHASE-MAP.json. Every active phase retains the five-plan cap and ends in a merged green PR. **Split any phase that would need more than 5 plans; never compress one.** (INT-20261111-01)

1. **Walking skeleton**
   - Bootstrap via the skill and publish 0.1.0.
   - CI with the gate and the caps test.
   - Intent files plus `intent_test`.
   - Router macro with the prod guard.
   - One compiled story rendering in `hosts/vanilla`, plus a skeleton `hosts/operator` (nested mount, strict CSP, self-hosted fonts).
   - One LiveViewTest, and one visual check with the baseline guards.
   - **Runner spike** against the ADR 0011 criteria.
2. **Story model and catalog**
   - `use Fablebook.Story`, scenario metadata (citation *shape* only), one story per component, subject-kind rules.
   - Catalog and ids; the `ComponentInfo` adapter with its contract test; Unstoried; manifest plus drift check.
   - Render seam with `render: :live | :static`.
   - The rules engine: strict by default, Waivers, Draft.
   - PERF-01.
3. **Controls and URL state**
   - Casting, presets, overrides, URL codec.
   - Never-eval and never-atom properties, Credo bans, mutation-proven security tests.
4. **Canvas fidelity**
   - Iframe through the host layout, signed topic, event log, crash containment, CSP nonces, connection diagnostic, hot reload.
   - Static (controller-rendered) canvas.
   - Globals, including device frames and motion modes.
   - Complete `hosts/operator` and its E2E fidelity spec.
5. **Workbench UX**
   - Chrome tokens and CSS; grid with the story page as docs; inspector; ⌘K; keyboard map; toolbar tools.
   - **Compare** mode; **To review** page; Mobile layout; microcopy; chrome a11y; Diagnostics.
6. **Design canon**
   - Frontmatter parser; `design/` kinds; brand → product **canon layers**, including a brand canon from a dependency.
   - DTCG and the resolver; abracabrand read; **Themes** and guardrails; **Directions**.
   - Foundations pages; citation *existence* checks and persona/job enforcement.
   - Lints, contrast matrix, coverage and waivers; **journeys** declared in job files; DESIGN.md generation; `mix fablebook.tokens`; page embeds.
   - Brand books built through the two-session abracabrand process: Fablebook's own, plus the first three twins (Logistify family, Chatly, Clinicly).
7. **Probe, checks and visual regression**
   - Probe plus Evidence schema, Checks tab, simulations.
   - Forced interaction states and the UX checks (forms, layout shift, RTL/locale formatting, destructive dialogs, copy benchmarks).
   - **Journey step checks** (dead end, copy drift).
   - Sweep; visual-core on PRs, the full set nightly and on release; determinism self-test.
   - Verdicts log; `Fablebook.Testing`.
8. **Motion lane**
   - Starts with a spike: the time shim and filmstrip seeking against real LiveView JS transitions.
   - Motion panel (timeline, slow motion, filmstrip), motion tokens and checks, LiveView motion lints, `motion_tier`.
   - Reduced-motion variant; baselined filmstrips in CI.
9. **LLM context bundles and skills**
   - Both tiers; allocator and contact sheets; every **focus** (explore, critique, copy, a11y, layout, consistency, brand, compare, journey, motion).
   - Copy for LLM; JSON Schema and goldens; redaction; `llms.txt`.
   - `mix fablebook.gen.screens`; Fablebook's own skills and upstream-skill hints.
10. **Installer and DX**
    - Igniter install (including the reduced-motion variant), gen.story, doctor, skills install, the phoenix_storybook migrator.
    - Export image and `mix fablebook.shot`; the hardcoded-string Credo check.
    - Docker demo; the 12 guides; the generator-emitted story convention.
11. **Hardening and the full twin set**
    - Telemetry catalogue, `bench/`, Muex floors, leak test, sobelow on the host app, SBOM, API-surface snapshot, a regression test per footgun.
    - Finanza and Shopadelic (branded admin plus the white-label storefront).
12. **Dogfood setup:** upgrade the mailglass demo and accrue_admin to LiveView 1.2 and migrate them (sigra's generator-emitted stories next).

**Then the clearance soak.** CLEARANCE C1–C10, including the 14-day criteria, is checked by the milestone audit before 1.0 is tagged.

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd-transition`):
1. Requirements invalidated? → Move to Out of Scope with reason
2. Requirements validated? → Move to Validated with phase reference
3. New requirements emerged? → Add to Active
4. Decisions to log? → Add to Key Decisions
5. "What This Is" still accurate? → Update if drifted

**After each milestone** (via `/gsd-complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---
*Last updated: 2026-12-21 after Phase 28*

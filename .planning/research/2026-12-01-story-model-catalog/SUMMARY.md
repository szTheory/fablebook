# Story Model and Catalog Research Summary

**Project:** Fablebook
**Domain:** Elixir/Phoenix LiveView component authoring model and inspectable UI catalog
**Researched:** 2026-12-01
**Confidence:** MEDIUM overall

## Executive Summary

Fablebook is a Phoenix LiveView library with a local operator Book for inspecting compiled component Scenarios. The latest delivered code already has a fixed Book with two addressable Scenarios, exact-string Catalog routing, Book/Journey/Scenario navigation, a same-origin Canvas, and a local bundle for one fixed Scenario. Phase 8 and Phase 9 are both merged and have delivery receipts. That is a useful integration fixture, but it does not mean legacy Phase 3’s generalized Story model and catalog have shipped.

The owner selected the bounded Story Model and Catalog increment, proposed as v0.9 and global Phase 10 ([selection record](../../intent/sources/2026-12-01-02-select-story-model-catalog-and-continuity.md)). Build on compiled Elixir metadata and a deterministic Catalog; add no package dependency, runtime evaluator, registry process, or new renderer. The increment should add typed subject/tier declarations, stable Story/Scenario identity, component inventory and honest Unstoried entries, actionable validation, and the accepted reload/reflection contracts while retaining the working Book, stable navigation, Canvas/bundle path, and production exclusion.

The main risks are scope drift into the later render-seam/Controls work, regressions to the owner-approved navigation and fixed bundle security properties, and treating old evidence as a current check. Phase 8 browser observations were accepted for that phase, but Phase 9 browser checks were not run and the old browser evidence is stale for current source. Preserve the open guard and other safety stops. The Phoenix 1.8.17 minimum is explicitly authorized by the [security pin record](../../intent/sources/2026-11-21-03-authorize-phoenix-security-pin-update.md) and supersedes the older 1.8.9 requirement wording; do not roll it back or change package versions in this milestone.

## Key Findings

### Recommended Stack

Keep the current Elixir/Phoenix codebase and use existing compile-time module metadata, ordinary Elixir data, LiveView, and ExUnit. The research found no justified package gap: keep component reflection behind a small internal ComponentInfo adapter, and do not add a runtime watcher, ETS/persistent cache, JSON/YAML schema library, or benchmark dependency. [STACK.md](STACK.md#L7-L9) [STACK.md](STACK.md#L39-L53)

**Core technologies:**

- Elixir/OTP — compile Story and Book declarations and normalize Catalog metadata.
- Phoenix and Phoenix LiveView — retain the current guarded host routes, Book/Journey navigation, and Canvas.
- Phoenix HTML and ExUnit — use the existing HEEx path and contract-test support; no new test framework is indicated.
- Existing Telemetry and Nimble Options — reuse only where the selected error/event contracts need them; keep Fablebook emit-only with no attached handlers. [STACK.md](STACK.md#L15-L29)

**Compatibility fact:** Current project constraints and locks use Phoenix 1.8.17 and LiveView floor 1.2.9; Elixir is declared as ~> 1.18. The later owner authorization in the [security pin record](../../intent/sources/2026-11-21-03-authorize-phoenix-security-pin-update.md) raises Phoenix to >=1.8.17 in both core and floor lanes for security, superseding the historical Phoenix 1.8.9 wording in COMPAT-01. Preserve the current code/lock/CI envelope; do not restore 1.8.9. Current CI does not establish a ComponentInfo canary contract. [STACK.md](STACK.md#L31-L37)

### Expected Features

#### What legacy Phase 3 has already delivered

**Facts:** The latest code has a fixed compiled operator Book with two addressable Scenarios, Catalog-backed exact-string resolution, Book/Journey/Scenario navigation, an existing host Canvas, and a fixed local bundle for one failed-shipment Scenario. Phase 9 uses the same renderer as Canvas and protects deterministic output, digest changes, redaction, containment, selector bounds, and production exclusion. These are delivered foundations and regression constraints, not proof that legacy Phase 3 is complete. [FEATURES.md](FEATURES.md#L8-L14) [ARCHITECTURE.md](ARCHITECTURE.md#L44-L59) [09-VERIFICATION.md](../../milestones/v0.8-phases/09-generate-the-fixed-scenario-bundle/09-VERIFICATION.md#L60-L66)

| Legacy Phase 3 criterion | Current status | Gap to address in the selected model/catalog scope |
|---|---|---|
| Story subject/tier, grouped Scenarios, stable IDs/routes, same dev/test catalog | Partial: compiled annotated functions and a fixed Book route today; subject/tier, group identity/presentation, generalized IDs, and broad dev/test parity are not established. | Define and validate typed Story metadata and stable Scenario identity while retaining current route behavior. |
| Add/delete Story module reflected during host use without restart | Unknown / not evidenced. | Implement and prove both directions using compiled-output discovery and ordinary host live_reload patterns; do not invent a watcher process. |
| Book component inventory and truthful Unstoried entries; uniqueness, subject-kind and waiver errors | Not implemented in the current Catalog. | Build entries from declared component inventory and authored metadata only; otherwise show an explicit missing-Story state. Add actionable declaration validation. |
| ComponentInfo compatibility contract and injected-fault fallback | Not implemented / not evidenced. | Isolate framework reflection and test its contract and safe fallback on supported lanes. |
| Catalog performance, zero Code calls, privacy-safe event contract, closed typed errors | Not met or unmeasured; Catalog currently calls Code.ensure_loaded?/1. | Define the in-scope performance measurement, eliminate prohibited Code calls if retained as acceptance, and add the exact event/error privacy contract. |

Status and gaps are based on the current implementation and saved evidence, not a claim that all earlier product commitments are closed. [FEATURES.md](FEATURES.md#L16-L42) [ARCHITECTURE.md](ARCHITECTURE.md#L71-L83)

#### Recommended v0.9 requirements

**Recommendation / inference:** Plan one bounded Story Model and Catalog phase around these contracts:

1. Extend compiled Story declarations with accepted subject and tier metadata, Scenario/group metadata, stable identities, and small compile-time validation with actionable file/line/value/fix errors. Enforce subject ownership, uniqueness, and allowed subject kinds; preserve accepted LiveView waiver behavior and Page entries without a component subject.
2. Let an explicit Book component inventory feed a deterministic normalized Catalog. Include authored Stories and truthful Unstoried entries based only on declared values; never fabricate props or generate permutations.
3. Keep stable Story/Scenario IDs and direct URLs, Journey-qualified selection, and group display while each Scenario remains addressable. Exact route strings resolve against compiled references; never create atoms/modules from request data.
4. Prove Story-module addition and deletion through the accepted compiled-output discovery and host-reload path, including dev/test behavior. Rebuild at the existing LiveView boundary; add no watcher, registry process, or cache without measured evidence.
5. If component reflection is used, add a small ComponentInfo adapter with contract tests and a safe manual-controls fallback; specify how the floor/latest/canary contract is evidenced, since current CI has no canary contract.
6. Specify the Catalog error and telemetry contracts, including privacy-safe whitelisted metadata and no attached handlers. Measure Catalog work against the applicable PERF-01 gate; document the measurement and do not claim a 5,000-Scenario threshold or zero-Code-call result without evidence.
7. Preserve the host and bundle integration regressions below as acceptance checks.

These recommendations combine the minimum feature list with the architecture dependency order. Q13’s compiled-output/reload direction and Q24’s Page catalog kind are recorded as resolved; planning should make the implementation concrete rather than reopen them as unanswered product choices. [FEATURES.md](FEATURES.md#L44-L54) [FEATURES.md](FEATURES.md#L77-L111) [ARCHITECTURE.md](ARCHITECTURE.md#L60-L69)

**Defer / non-goals:** generalized rendering and slot serialization, render rules and generated tests, Controls or URL overrides, multi-tier renderer behavior, browser capture, bundle generalization, more operator Books, real adopter dogfood, release/deployment, and new guard work. The existing shared Canvas/bundle presenter serves the fixed operator subject; it is a regression surface, not authorization to finish the general render seam in this increment. [FEATURES.md](FEATURES.md#L65-L75) [ARCHITECTURE.md](ARCHITECTURE.md#L115-L121)

### Architecture Approach

Treat a Book as the trusted root of a finite compiled graph: host-authored Book and Story modules declare literal references; Story metadata is captured at compile time; Catalog validates and normalizes the graph into deterministic maps/lists; BookLive resolves exact route strings against it. Keep ComponentInfo as the only framework-reflection boundary. Keep the Canvas and fixed bundle on the existing host renderer, outside Catalog metadata. Rebuild on demand at the LiveView boundary; do not introduce persistent state absent a measured need. [ARCHITECTURE.md](ARCHITECTURE.md#L13-L42)

**Major components:**

1. Story/Book declaration helpers — compile typed metadata and reject invalid author declarations.
2. Catalog — normalize Books, Stories, Scenarios, groups, component ownership and Unstoried entries; expose stable route identity and typed failures.
3. ComponentInfo adapter — isolate Phoenix reflection and provide the documented fallback.
4. BookLive and router — consume the richer Catalog while preserving current route, Journey overview, breadcrumbs, siblings, selection and Canvas behavior.
5. Existing Render and operator bundle path — preserve shared presentation and fixed selector, without expanding the renderer or bundle contract.

### Critical Pitfalls

1. **Breaking accepted navigation or taxonomy** — retain Book → Journey → Scenarios → Scenario, direct stable Scenario links, meaningful breadcrumbs, sibling navigation, selected bookmark cue, and Journey’s ordered cross-screen meaning.
2. **Turning IDs into executable input** — keep compiled module/function references and exact string matching; no Code.eval, source loading, request-derived atoms/modules, or runtime code identity.
3. **Breaking fixed-bundle security or reproducibility** — preserve Canvas/Bundle renderer parity, deterministic bytes and digest behavior, citation projection, redaction, destination containment and symlink handling, fixed selector, and local dev/test-only availability.
4. **Using stale manual evidence as current proof** — Phase 8 browser observations were owner-accepted only for Phase 8. Phase 9 explicitly marks browser checks not-run; the current v0.8-derived UI has no fresh browser confirmation. Automated HTML/CSS contracts do not prove current browser transitions, layout, focus, or announcements.
5. **Expanding the phase or undoing safety stops** — the v0.7 exception expired at closeout. The selected story-model:1 scope does not authorize other increments, guard work, release, or deployment.

[PITFALLS.md](PITFALLS.md#L12-L53) [PITFALLS.md](PITFALLS.md#L55-L65)

## Implications for Roadmap

The owner selected Story Model and Catalog as the next bounded scope. The typed map currently lists it as milestone-local slot 1 with prerequisite first-inspectable-book:8; story-model:2 is slot 2 and depends on slot 1. Receipts show delivered v0.7 Phase 8 and v0.8 Phase 9 are merged. Under the project-wide integer policy and current handoff, activate this selected slot as global Phase 10; do not treat the local slot number in the map as the global phase number. [Owner selection record](../../intent/sources/2026-12-01-02-select-story-model-catalog-and-continuity.md#L17-L24) [PHASE-MAP.json](../../migrations/2026-11-11-milestone-reset/PHASE-MAP.json#L17-L48) [PHASE-DELIVERIES.json](../../references/PHASE-DELIVERIES.json#L74-L93) [STATE.md](../../STATE.md#L53-L59) [PRODUCT-ROADMAP.md](../../references/PRODUCT-ROADMAP.md#L1-L3)

### Proposed Phase 10: Story Model and Catalog

**Rationale:** This is the selected next typed slot and depends on the already delivered Phase 8 inspectable Book. The model schema and validation must precede Catalog identity, component inventory, Unstoried projection, and reload wiring.

**Delivers:** Compiled typed Story metadata, validated stable IDs/routes, deterministic Book component Catalog, truthful Unstoried entries, the accepted reload and ComponentInfo contracts, bounded privacy-safe errors/events/performance evidence, and regression-tested continuity for the operator Book and fixed bundle.

**Addresses:** Partial CORE-01/02/04; missing CORE-05/06/07; TEL-01/02/03, PERF-01 and COMPAT-01 only to the extent explicitly retained in the activated requirements. Resolve criterion wording and evidence before claiming it complete.

**Avoids:** Runtime evaluation, dynamic IDs, invented values, global caches, broad rendering/Controls, changed fixed-bundle selection, weakening production exclusion, and confusing historical browser checks with current UI evidence.

### Phase Ordering Rationale and Dependency Boundary

1. Define declaration shape and compile-time validation first.
2. Normalize deterministic Story/Scenario identity, groups and route data second.
3. Add the component inventory, ComponentInfo and Unstoried projection after subject metadata is fixed.
4. Integrate BookLive and prove current operator navigation and fixed bundle parity.
5. Prove add/delete reload, then close the Catalog’s error, telemetry and performance contracts against the selected acceptance criteria.

**story-model:2 boundary:** The next typed slot owns the general render seam, rules engine and generated tests, and depends on story-model:1. Controls/URL state depends on story-model:2. The delivered Phase 9 presenter and fixed bundle do not satisfy those later prerequisites. Do not fold that work into Phase 10. [PHASE-MAP.json](../../migrations/2026-11-11-milestone-reset/PHASE-MAP.json#L29-L48) [PRODUCT-ROADMAP.md](../../references/PRODUCT-ROADMAP.md#L33-L37)

### Continuity and Verification Order

**Regression constraints:** Keep the operator Book’s two existing Scenarios, stable Journey-qualified routes, Book/Journey/Scenario tree, plain Book breadcrumb, linked Journey breadcrumb, sibling links, selection cue, Canvas contents/accessibility, citation separation, and visible failure guidance. Keep the Canvas and fixed bundle on the shared renderer. Bundle checks must continue to prove exact deterministic bytes/golden, changed-input digest, fixed selector, redaction, unsafe-text rejection, containment/symlink behavior, and absence from production. Phase 8 and Phase 9 provide these prior acceptance baselines; rerun relevant checks against the actual Phase 10 candidate. [PITFALLS.md](PITFALLS.md#L18-L25) [09-VERIFICATION.md](../../milestones/v0.8-phases/09-generate-the-fixed-scenario-bundle/09-VERIFICATION.md#L90-L120)

When implementation is approved, follow this order and stop on the first failure:

1. **Reconcile the candidate:** record checkout, reviewed head and diff; confirm selected intent and preserved unrelated work. Inspect declaration shape, route IDs and duplicate handling. Review for eval/source execution/request-derived module identity and bundle-selector widening.
2. **Run focused automated checks:** operator-host tests for catalog routes, direct URLs, Journey-qualified selection, breadcrumbs/siblings, selected cues, Canvas initial status/accessibility and citation visibility; bundle tests for renderer parity, golden bytes, digest, redaction, containment and selector bounds. Rerun pinned-source validation only if source or citation inputs changed.
3. **Run the production-boundary verifier:** require production task/module/route absence and the reachable-mount negative control.
4. **If UI or navigation changed, perform a current local browser review:** inspect the default Book, Journey overview, every stable direct Scenario URL, breadcrumb/sibling navigation, selected cue, unknown URL, quiet but announced Canvas-ready state, and forced failure guidance. Bind observations to the candidate checkout and route; keep captures private and do not silently accept a new visual baseline.
5. **Run delivery lanes:** feasible local checks first, then require green hosted core and floor on the exact reviewed head. A prior v0.8 receipt does not cover Phase 10 edits.

**Evidence distinction:** Phase 8’s live Chrome observations and owner acceptance are historical, phase-bounded evidence. Phase 9 browser checks are recorded as not-run. Existing host/bundle tests and green receipts establish their earlier reviewed heads only; they do not establish the current browser appearance or a changed Phase 10 candidate. This research/synthesis did not run tests. [PITFALLS.md](PITFALLS.md#L27-L38) [PITFALLS.md](PITFALLS.md#L55-L65) [08-BROWSER.md](../../milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-BROWSER.md#L12-L47) [09-VERIFICATION.md](../../milestones/v0.8-phases/09-generate-the-fixed-scenario-bundle/09-VERIFICATION.md#L112-L122)

### Inherited Safety Stops

Preserve the open guard aggregate and blocked Walking Skeleton; guard implementation remains unauthorized, R9 remains denied/unconsumed, SEC-01 and SEC-04 remain Pending, and the known local act architecture/toolchain stop remains in force. Do not inspect or copy mailglass source bodies. The old v0.7 gate exception was limited to one fixed dev/test Book and expired at closeout. Owner selection of story-model:1 explicitly does not change these stops or authorize release/deployment. [STATE.md](../../STATE.md#L55-L59) [STATE.md](../../STATE.md#L100-L102) [PLANNING-GATES.json](../../references/PLANNING-GATES.json#L15-L37) [Owner selection record](../../intent/sources/2026-12-01-02-select-story-model-catalog-and-continuity.md#L17-L24)

### Research Flags

Needs focused implementation research during Phase 10 planning:

- ComponentInfo behavior across the actual supported floor/latest lanes and how the canary contract will be run.
- Add/delete discovery and whether an already-open LiveView refreshes on host reload.
- Exact deterministic Catalog performance measurement and which 5,000-Scenario gates are required for this bounded catalog.
- Exact telemetry event/error catalogue and privacy-safe fields.
- Preserve the owner-approved Phoenix >=1.8.17 security floor from the [security pin record](../../intent/sources/2026-11-21-03-authorize-phoenix-security-pin-update.md); the historical COMPAT-01 text still says 1.8.9. The remaining compatibility gap is the absent `ComponentInfo` contract and LiveView canary CI lane.

Standard patterns with existing coverage: compile-time modules and exact-string route resolution; focused ExUnit host/bundle suites; shared Canvas/bundle renderer assertions; production exclusion verifier; core/floor delivery lanes.

## Confidence Assessment

| Area | Confidence | Notes |
|---|---|---|
| Stack | HIGH for current dependency floor and lanes; MEDIUM for future ComponentInfo support | The later owner-approved Phoenix 1.8.17 security minimum supersedes the historical 1.8.9 text. Current locks and CI are confirmed; canary contract support is absent. |
| Features | MEDIUM-HIGH | Current gaps and previous delivery receipts are concrete; the target model is not implemented and some legacy criterion scope must be made measurable. |
| Architecture | HIGH for current source and shipped behavior; MEDIUM for the target | Existing pipeline is directly traced, while the generalized catalog/reflection design is still recommendation. |
| Pitfalls | HIGH for named automated coverage and recorded safety stops; MEDIUM for current visual state | Phase 8 accepted browser evidence is stale for current source; Phase 9 browser check is not-run. |

**Overall confidence:** MEDIUM. Current implementation and delivery state are well evidenced; the target catalog contract, canary reflection, live reload behavior, and current browser state need planning-time resolution. Phoenix 1.8.17 is the authorized floor.

### Gaps to Address

- Preserve the owner-approved Phoenix 1.8.17 minimum from the [security pin record](../../intent/sources/2026-11-21-03-authorize-phoenix-security-pin-update.md); do not restore the obsolete 1.8.9 floor text as dependency policy.
- Determine how to prove the ComponentInfo canary criterion; current CI has no such contract.
- Verify the open-LiveView reload behavior rather than assuming that rebuilding on a later route is sufficient.
- Select the exact performance and telemetry acceptance tests before calling legacy Phase 3 criterion 5 complete.
- If UI/navigation is touched, capture a fresh browser check against the candidate; prior Phase 8 observations and Phase 9 source-only review are not current browser evidence.

## Sources

### Primary project evidence

- [Owner selection and continuity requirement](../../intent/sources/2026-12-01-02-select-story-model-catalog-and-continuity.md#L17-L24)
- [Current Story, Catalog, BookLive and routing implementation](../../../lib/fablebook/story.ex#L10-L55) [Catalog](../../../lib/fablebook/catalog.ex#L24-L179) [BookLive](../../../lib/fablebook/book_live.ex#L53-L94)
- [Phase 8 and Phase 9 delivery receipts](../../references/PHASE-DELIVERIES.json#L74-L93)
- [Phase map, dependency order and later slot boundary](../../migrations/2026-11-11-milestone-reset/PHASE-MAP.json#L17-L48)
- [Current state and safety stops](../../STATE.md#L53-L59) [Planning gates](../../references/PLANNING-GATES.json#L1-L45)
- [Phase 8 verification and browser record](../../milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-VERIFICATION.md#L81-L102) [08-BROWSER.md](../../milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-BROWSER.md#L12-L47)
- [Phase 9 verification, bundle tests, and CI evidence](../../milestones/v0.8-phases/09-generate-the-fixed-scenario-bundle/09-VERIFICATION.md#L60-L66) [bundle coverage](../../../hosts/operator/test/bundle_test.exs#L79-L138) [host coverage](../../../hosts/operator/test/operator_host_test.exs#L91-L159)
- [Product sequencing and current delivered state](../../references/PRODUCT-ROADMAP.md#L15-L37)

### Research synthesis

- [STACK.md](STACK.md)
- [FEATURES.md](FEATURES.md)
- [ARCHITECTURE.md](ARCHITECTURE.md)
- [PITFALLS.md](PITFALLS.md)

---
*Research completed: 2026-12-01*
*Ready for roadmap: yes, after applying the research flags and typed phase preflight.*


# Feature Landscape — Story Model and Catalog (story-model:1)

**Domain:** Phoenix LiveView UI library authoring model and browser UI catalog  
**Researched:** 2026-12-01  
**Scope:** Selected typed slot story-model:1 (legacy Phase 3 / proposed global Phase 10), with delivered prerequisite first-inspectable-book:8. This maps the legacy five success criteria and CORE-01/02/04/05/06/07, TEL-01/02/03, PERF-01, COMPAT-01 to the current checkout and saved evidence. Later slots are outside scope.

## Evidence and minimum user value

**Verified facts.** The repository delivers one fixed operator Book and two cited, addressable Scenarios through a compiled catalog and host Canvas; the v0.8 fixed Scenario bundle shares its render path. The v0.7 verification records Journey/Scenario navigation, stable URLs, unavailable paths, and operator host/catalog wiring as verified. See [PRODUCT-ROADMAP.md:17-25](../../references/PRODUCT-ROADMAP.md#L17-L25), [08-VERIFICATION.md:87-98,121-137](../../milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-VERIFICATION.md#L87-L98), and [PROJECT.md:103-115](../../PROJECT.md#L103-L115).

**Verified gaps.** Current Story macro has no subject/tier option and records only functions preceded by scenario metadata ([story.ex:10-55](../../../lib/fablebook/story.ex#L10-L55)). Catalog accepts a fixed list of trusted compiled Story modules from a Book; it does not enumerate Book components or construct Unstoried entries ([catalog.ex:24-41,66-107](../../../lib/fablebook/catalog.ex#L24-L41)). Current UI presents Books → Journey → Scenarios as accepted Phase 8 language requires, but not the broader tier-first hierarchy ([book_live.ex:53-94](../../../lib/fablebook/book_live.ex#L53-L94); [ADR 0023](../../../docs/adr/0023-vocabulary-scenario-and-tiers.md#L5-L21)).

**Recommendation (inference).** Minimum user-facing value is a reusable Story/Scenario catalog model that retains the fixed-Book path while letting authors declare component subject and tier, assign stable IDs/routes to each Scenario, and see authored plus unstoried components described honestly. Authors need actionable declaration failures and predictable catalogs in dev and test. This establishes model/catalog foundations; it does not establish generalized rendering, Controls, real-component dogfood, or release readiness.

## Five legacy Phase 3 success criteria against current evidence

Status reflects evidence in the current checkout and saved receipts, not closure of all v1 commitments.

| Legacy criterion | Status | Current implementation / evidence | Minimum scope implication |
|---|---|---|---|
| 1. Story declaration with subject/tier appears in catalog; module/function IDs and stable URL for each Scenario including grouped Scenarios; same catalog in dev/test. | **Partial** | Macro captures annotated functions; catalog IDs use module/function-derived names and Book routes Scenarios. Macro options, subject/tier, grouped Scenarios, and dev/test parity are not shown. Library compile paths omit storybook/. Existing v0.7 evidence verifies the fixed Book and stable URLs. [story.ex:10-55](../../../lib/fablebook/story.ex#L10-L55); [catalog.ex:66-159](../../../lib/fablebook/catalog.ex#L66-L159); [mix.ex:17-20,39-40](../../../mix.exs#L17-L20); [v0.7 verification](../../milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-VERIFICATION.md#L98-L121). | Generalize declarations/catalog while preserving the fixed Book path. Clarify group metadata/identity; this does not require the later render grid. |
| 2. Add/delete Story module during host use; reload reflects both directions without restart. | **Unknown / not evidenced** | Current catalog consumes a fixed story_modules list and BookLive rebuilds on route handling. No discovery seam or reload integration was found. Q13 resolves discovery via compiled output plus host live_reload patterns and add/delete contract coverage. [operator_book.ex:4-13](../../../hosts/operator/storybook/operator_book.ex#L4-L13); [book_live.ex:241-257](../../../lib/fablebook/book_live.ex#L241-L257); [OPEN-QUESTIONS.md:25](../../intent/OPEN-QUESTIONS.md#L25). | Include the agreed discovery seam and both add/delete proofs, or preserve an explicit limitation if feasibility disproves it. Do not invent a watcher process. |
| 3. Unstoried components use declared values only; string slots, duplicate subject Stories, and unwaived LiveView subject fail with actionable compile errors. | **Not implemented in current model** | Catalog has only explicitly listed Stories. No subject ownership, tier, Book component list, Unstoried entries, value fallback, waiver, or declaration compile-error contract exists in Story/Catalog. Error is only a generic typed exception shape. [catalog.ex:66-107](../../../lib/fablebook/catalog.ex#L66-L107); [story.ex:10-55](../../../lib/fablebook/story.ex#L10-L55); [error.ex:1-8](../../../lib/fablebook/error.ex#L1-L8); [CORE-05/07](../../references/PRODUCT-REQUIREMENTS.md#L24-L26). | Surface uncatalogued components as Unstoried without invented data; enforce unique subject ownership and allowed subject kinds. Preserve accepted LiveView Waiver behavior; a full strict-rule engine is a later slot. |
| 4. ComponentInfo contract passes floor/latest/canary; injected fault degrades to manual controls rather than crash. | **Unknown / not evidenced** | No ComponentInfo module or corresponding contract test was found in current source/test inventory. Generic CI does not prove the contract or injected-fault fallback. [PRODUCT-REQUIREMENTS.md:227](../../references/PRODUCT-REQUIREMENTS.md#L227); [mix.exs:33-65](../../../mix.exs#L33-L65); [legacy criterion](../../milestones/v0.1-ROADMAP.md#L380-L385). | Treat component metadata extraction as an external contract with safe fallback and test on supported lanes. |
| 5. 5,000 Scenario catalog ≤1.5s, t(5000)/t(500)<15, zero Code calls; exact event catalog/emission, privacy-safe metadata, closed typed errors. | **Not implemented / unmeasured** | Catalog calls Code.ensure_loaded?/1, contrary to zero-Code-call criterion. No catalog benchmark, Fablebook.Telemetry.events/0, event emission/metadata policy, or closed error-type set found. [catalog.ex:27-38,89-94](../../../lib/fablebook/catalog.ex#L27-L38); [error.ex:1-8](../../../lib/fablebook/error.ex#L1-L8); [requirements](../../references/PRODUCT-REQUIREMENTS.md#L171-L184). | Benchmark at stated sizes, avoid Code APIs in build, and define catalog events plus privacy-safe metadata and actionable typed failures. |

## Requirement status map

| Requirement | Status | Evidence and user-facing gap |
|---|---|---|
| **CORE-01** compiled Story modules, storybook/ dev/test-only, subject/tier and macro-size cap | **Partial** | Compiled modules and metadata hook exist; macro ignores options and library compile paths omit storybook/. [story.ex:10-15](../../../lib/fablebook/story.ex#L10-L15); [mix.ex:17-20,39-40](../../../mix.ex#L17-L20). |
| **CORE-02** plain Scenario functions, arity 0 data / arity 1 HEEx, safe slots | **Partial** | Captures function name/arity 0 or 1; operator path invokes arity 0. General attrs/slots rendering, escaped text, captured rich slots, and canonical slot builder are absent. Full rendering behavior is later render-seam scope. [story.ex:18-34](../../../lib/fablebook/story.ex#L18-L34); [catalog.ex:137-159](../../../lib/fablebook/catalog.ex#L137-L159); [ADR 0002](../../../docs/adr/0002-scenarios-are-plain-functions.md#L8-L28). |
| **CORE-04** pure dev/test catalog, mount/reload, stable IDs/URLs | **Partial** | Fixed Book resolves IDs safely and has route behavior; discovery, guaranteed dev/test equivalence, grouped Scenario URLs and add/delete reload are unproven. Catalog uses Code.ensure_loaded?, missing strict purity/performance contract. [catalog.ex:24-64](../../../lib/fablebook/catalog.ex#L24-L64); [book_live.ex:241-280](../../../lib/fablebook/book_live.ex#L241-L280). |
| **CORE-05** Book-listed components without Story become Unstoried from declared values | **Absent** | No Book component inventory or Unstoried discovery in Catalog. [CORE-05](../../references/PRODUCT-REQUIREMENTS.md#L24). |
| **CORE-06** four tiers and tier-first Sections, Foundations separate | **Absent** | Existing Journey/Scenario tree has no tier or section model. [book_live.ex:53-94](../../../lib/fablebook/book_live.ex#L53-L94); [ADR 0023](../../../docs/adr/0023-vocabulary-scenario-and-tiers.md#L5-L21); [GLOSSARY](../../../GLOSSARY.md#L123-L155). |
| **CORE-07** one subject per Story, max one Story per component, subject kinds and Page entries | **Absent** | Story has no subject field or duplicate-subject validation; no Page catalog entry. Q24 resolves Page as a catalog kind. [CORE-07](../../references/PRODUCT-REQUIREMENTS.md#L26); [OPEN-QUESTIONS.md:29](../../intent/OPEN-QUESTIONS.md#L29). |
| **TEL-01** event list exactly matches emitted spans | **Absent** | No Fablebook.Telemetry implementation/event tests found. [requirement](../../references/PRODUCT-REQUIREMENTS.md#L182). |
| **TEL-02** IDs/counts/enums only; no attached handlers; metrics recipe | **Absent** | No telemetry surface/policy found. Do not attach global handlers. [requirement](../../references/PRODUCT-REQUIREMENTS.md#L183). |
| **TEL-03** closed Error type set and actionable author compile errors | **Partial** | Generic exception has type/message/details; allowed type set, compile-time file/line/value/fix diagnostics, snapshots absent. [error.ex:1-8](../../../lib/fablebook/error.ex#L1-L8); [requirement](../../references/PRODUCT-REQUIREMENTS.md#L184). |
| **PERF-01** catalog scale thresholds and no Code calls | **Not met / unmeasured** | Build uses Code.ensure_loaded?; no threshold benchmark evidence found. [catalog.ex:27-38,89-94](../../../lib/fablebook/catalog.ex#L27-L38); [requirement](../../references/PRODUCT-REQUIREMENTS.md#L173). |
| **COMPAT-01** floor/latest/canary and ComponentInfo contract on all three | **Partial** | Current dependencies declare Elixir ~>1.18, Phoenix >=1.8.17<2, LiveView >=1.2.9<2. Inspected evidence does not prove a canary ComponentInfo contract. The historical Phoenix 1.8.9 minimum is superseded by owner-approved security update INT-20261121-03; keep 1.8.17 as the floor. [mix.exs:11,42-51](../../../mix.exs#L11-L51); [INT-20261121-03](../../intent/sources/2026-11-21-03-authorize-phoenix-security-pin-update.md); [requirement](../../references/PRODUCT-REQUIREMENTS.md#L227). |

## Table stakes

| Feature | Why expected | Complexity | Notes |
|---|---|---|---|
| Compiled Story declaration tied to one subject and tier | Core authoring job is organizing component states at every UI size; fixed Book proves only one path. | High | Enforce accepted four tiers and compile-time metadata, with small macro surface and no runtime source evaluation. |
| Stable Story/Scenario IDs and routes | Authors and reviewers need direct links to states as catalog content grows. | Medium | Derive IDs from module/function; handle collisions and renames deterministically. Preserve existing route behavior. |
| Book component inventory and honest Unstoried entries | Authors need a useful catalog before every component has Stories. | High | Use authored default, then examples, then values; otherwise say “Needs a story.” Never fabricate props/data. |
| Actionable model validation | Authors need file, line, offending value and a fix before they try to inspect invalid declarations. | Medium | Closed Error set; declaration errors at compile time. Render-time policy remains downstream. |
| Stable ComponentInfo boundary with safe degradation | A metadata contract break should reduce convenience without crashing catalog use. | High | Contract tests on floor/latest/canary and injected-fault fallback are explicit legacy criteria. |
| Bounded measurable catalog build | Slow builds harm the browse/reload flow as catalogs grow. | Medium | Meet PERF-01 with evidence; do not add persistent caches/processes absent measured need. |
| Preserve Book/Journey/Scenario path | Existing users must not lose selected states, navigation, Scenario taxonomy, Canvas content, or citation separation as internals generalize. | Medium | Phase 8/9 evidence is the regression baseline; INT-20261201-02 explicitly requires continuity. |

## Differentiators

| Feature | Value proposition | Complexity | Notes |
|---|---|---|---|
| Unstoried as first-class discovery state | Shows catalog coverage gaps and gives authors a grounded next action. | Medium | Use glossary term; not an invented “auto-story.” |
| Tier-first Primitive to Screen hierarchy | Lets authors inspect a control in the context of its product area and find missing lower-level coverage. | Medium | Do not claim broad coverage until Books actually cover the tiers. |
| Add/delete reflected after ordinary host reload | Authors avoid restarting; bidirectional checks expose stale discovery bugs. | High | Q13 selected compiled-output discovery and host live_reload patterns. |
| Safe ComponentInfo fallback | Keeps catalog browseable if Phoenix metadata changes. | Medium | Contract/fallback only; do not pull full Controls UI into this slot. |

## Anti-features and scope fences

| Anti-feature | Why avoid | What to do instead |
|---|---|---|
| Runtime eval, HEEx string compilation, atoms/modules created from request strings | Violates the accepted security model and makes user input executable/unbounded. | Compile fixed Story modules and resolve request strings against catalog. ADR 0001/0004/0008. |
| Fabricated Unstoried values or generated prop permutations | Misrepresents component behavior and conflicts with real-situation Scenarios. | Use only declared values; otherwise display “Needs a story.” |
| Controls or URL overrides | Separate typed milestone; changes the fixed Scenario model. | Keep this slot to declarations, identity, catalog membership and validation. |
| Render seam/rules/generated tests | Assigned to story-model:2; combining would obscure contracts and inflate this scope. | Establish model and identity for the next slot. |
| More Logistify Books or real adopter dogfood | Generalizing infrastructure is not proof of applied canon/adopter fit. | Keep existing operator Book as regression fixture; later scope selects showcase/dogfood. |
| Browser capture, expanded bundle, release/deployment, guard work | Explicitly separate outcomes with their own gates. | Preserve existing fixed local bundle; no expansion here. |
| New telemetry backend dependency | Backend adds maintenance without being required for event semantics. | Use existing telemetry dependency; catalog event list and documented metrics recipe, no attached handlers. |

## Feature dependencies

```
Story subject/tier declaration
  → compile-time validation
  → stable Story/Scenario identity and catalog entries
  → Book component inventory and Unstoried discovery
  → tier-first hierarchy and Page entry kind

ComponentInfo boundary + fallback
  → component metadata for catalog / Unstoried presentation

Catalog event/error contracts + performance measure
  → trustworthy failures and safe repeated catalog construction

story-model:1 model/catalog
  → story-model:2 render seam, rules registry, generated tests
  → Controls/URL state and later Canvas/bundle work
```

The last arrows are dependency order, not authorization or detailed requirements for later slots. The typed map makes story-model:2 depend on story-model:1 and Controls depend on slot 2 ([PHASE-MAP.json:18-47](../../migrations/2026-11-11-milestone-reset/PHASE-MAP.json#L18-L47)).

## Minimum recommendation

1. Generalize compiled Story declarations to accepted subject/tier model; enforce one Story per component, allowed subject kinds, Page entries without subjects, and actionable errors.
2. Build catalog from Book component inventory plus compiled Stories; return authored entries and truthful Unstoried entries using declared values only. Preserve stable routes and existing Journey/Scenario navigation.
3. Resolve add/delete reload discovery; prove both directions, dev/test behavior, and operator Book continuity.
4. Establish ComponentInfo boundary and three-lane contract/fault fallback. Implement TEL-01/02/03 event and privacy-safe metadata contract.
5. Measure and meet PERF-01, avoid Code API calls in catalog build, preserve compatibility floors.

Defer remaining CORE-03 metadata enforcement, render implementation/rules/generated tests, Controls, browser capture, bundle generalization, other Books, adopter dogfood, release/deployment and guard work. Legacy Phase 3 marked CORE-03 partial at this stage; Q13/Q24 and Q12 are resolved, not pending owner choices ([legacy roadmap:373-385](../../milestones/v0.1-ROADMAP.md#L373-L385); [OPEN-QUESTIONS:25-29](../../intent/OPEN-QUESTIONS.md#L25-L29)).

## Unresolved owner choices

No unresolved owner choice was found that blocks the selected minimum. Owner selected story-model:1 and requested upstream scope plus continuity protection ([INT-20261201-02:9-24](../../intent/sources/2026-12-01-02-select-story-model-catalog-and-continuity.md#L9-L24)). Q13 chooses compiled-output discovery and host live reload behavior; Q24 includes Page as catalog kind; Q12 records compatibility policy ([OPEN-QUESTIONS:25-29](../../intent/OPEN-QUESTIONS.md#L25-L29)). Planning must make implementation choices concrete without presenting them as new owner-approved product requirements.

## Regression constraints

Preserve the v0.7/v0.8 accepted Book → Journey → Scenario path while generalizing the model: direct routes, meaningful breadcrumbs, sibling Scenario links, visible “Scenarios” label, selection cue, Canvas facts, and separation of source citations from Canvas copy. Owner feedback explicitly records previous navigation/taxonomy regressions and requires preserving reviewed behavior. [INT-20261122-01:21-38](../../intent/sources/2026-11-22-01-navigation-language-and-multiscale-coverage.md#L21-L38); [INT-20261122-04:11-25](../../intent/sources/2026-11-22-04-sidebar-scenarios-and-quiet-canvas.md#L11-L25); [INT-20261125-01:15-17](../../intent/sources/2026-11-25-01-restore-book-journey-navigation.md#L15-L17); [INT-20261125-02:15-17](../../intent/sources/2026-11-25-02-prevent-reviewed-ui-regressions.md#L15-L17); [INT-20261201-02:17-24](../../intent/sources/2026-12-01-02-select-story-model-catalog-and-continuity.md#L17-L24).

## Sources

- [Legacy Phase 3 scope and criteria](../../milestones/v0.1-ROADMAP.md#L373-L385)
- [Typed phase sequence](../../migrations/2026-11-11-milestone-reset/PHASE-MAP.json#L18-L47)
- [Current product roadmap and delivered state](../../references/PRODUCT-ROADMAP.md#L17-L25)
- [CORE requirements](../../references/PRODUCT-REQUIREMENTS.md#L18-L27); [PERF/TEL](../../references/PRODUCT-REQUIREMENTS.md#L171-L184); [COMPAT](../../references/PRODUCT-REQUIREMENTS.md#L222-L227)
- [Story macro](../../../lib/fablebook/story.ex#L10-L55); [catalog](../../../lib/fablebook/catalog.ex#L24-L179); [error](../../../lib/fablebook/error.ex#L1-L8); [BookLive navigation](../../../lib/fablebook/book_live.ex#L53-L94); [project paths/dependencies](../../../mix.exs#L17-L51)
- [ADR 0001](../../../docs/adr/0001-stories-are-compiled-modules.md#L12-L25); [ADR 0002](../../../docs/adr/0002-scenarios-are-plain-functions.md#L8-L28); [ADR 0008](../../../docs/adr/0008-catalog-discovery-and-ids.md#L13-L22); [ADR 0023](../../../docs/adr/0023-vocabulary-scenario-and-tiers.md#L5-L21)
- [Phase 8 verification](../../milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-VERIFICATION.md#L87-L137); [current CORE/BND delivery summary](../../PROJECT.md#L103-L115)
- [Owner selection](../../intent/sources/2026-12-01-02-select-story-model-catalog-and-continuity.md#L9-L24); [navigation and multiscale coverage](../../intent/sources/2026-11-22-01-navigation-language-and-multiscale-coverage.md#L21-L38); [Scenario taxonomy](../../intent/sources/2026-11-22-04-sidebar-scenarios-and-quiet-canvas.md#L11-L25); [Journey navigation correction](../../intent/sources/2026-11-25-01-restore-book-journey-navigation.md#L15-L17); [regression prevention](../../intent/sources/2026-11-25-02-prevent-reviewed-ui-regressions.md#L15-L17)
- [Glossary: Story, Scenario, Unstoried](../../../GLOSSARY.md#L33-L61); [tiers/sections](../../../GLOSSARY.md#L123-L155); [Journey](../../../GLOSSARY.md#L157-L164)
- [Recorded resolutions](../../intent/OPEN-QUESTIONS.md#L25-L29)


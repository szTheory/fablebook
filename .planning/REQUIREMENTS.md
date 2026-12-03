# Requirements: Fablebook

**Milestone:** v0.9 Story Model and Catalog — global Phase 10 (`story-model:1`)
**Defined:** 2026-12-01
**Core Value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.

Scope and precedence follow the [owner selection](intent/sources/2026-12-01-02-select-story-model-catalog-and-continuity.md), [full product requirement register](references/PRODUCT-REQUIREMENTS.md), and [upstream research](research/2026-12-01-story-model-catalog/SUMMARY.md). Phoenix >=1.8.17 is the current authorized security minimum per [INT-20261121-03](intent/sources/2026-11-21-03-authorize-phoenix-security-pin-update.md); this supersedes the historical Phoenix 1.8.9 floor wording in the full register.

## v0.9 Requirements

Requirements for the bounded Story Model and Catalog milestone. Each retains its original product ID for traceability.

### Story declarations and validation

- [x] **CORE-01**: Authors can declare compiled `.ex` Stories under `storybook/` in development and test with `use Fablebook.Story, subject:, tier:`; the macro injects at most 20 lines. (ADR 0001, INT-20261028-01)
- [x] **CORE-02**: Scenarios are plain functions: arity 0 returns attrs/slots data and arity 1 returns a `~H` template. Slots are never strings; plain text is escaped and rich slots are captured functions. (ADR 0002, INT-20261028-01)
- [x] **CORE-03**: This milestone covers citation shape only. Citation shape is checked at compile time. This milestone does not add citation existence or canon enforcement; those remain with the later canon scope. (ADR 0002, INT-20261028-04)
- [x] **CORE-07**: Each Story has exactly one subject and each component has at most one Story. Area and Screen subjects are presentational function components; LiveComponents with declared controls are allowed up to Area; a LiveView subject requires a Waiver. Pages are catalog entries without a subject. (ADR 0002, INT-20261028-06; resolved Q24)

### Catalog and component inventory

- [x] **CORE-04**: Catalog construction is pure and consistent in development and test, with no cache process, ETS, or `:persistent_term`. Scenario IDs come from module namespace plus function name, and every Scenario—including grouped Scenarios—has a stable URL. A host reload discovers added and deleted Story modules without a restart. (ADR 0008; resolved Q13)
- [x] **CORE-05**: Components listed by a Book without a Story appear as Unstoried entries. Required attrs use `default`, then `examples`, then `values`; otherwise the entry says “Needs a story.” Fablebook never invents a value. (ADR 0008, INT-20261028-01)
- [x] **CORE-06**: The catalog and sidebar use the four tiers Primitive, Pattern, Area, and Screen; product-noun Sections nest within tiers, and Foundations remains separate. (ADR 0023, INT-20261028-04, INT-20261028-07)

### Errors, telemetry, performance, and compatibility

- [x] **TEL-01**: Events listed by `Fablebook.Telemetry.events/0` exactly match emitted events: every listed event is emitted and no unlisted event is emitted. (ADR 0016, INT-20261028-01)
- [x] **TEL-02**: Telemetry metadata is limited to IDs, counts, and enums. Fablebook attaches no handlers, and the LiveDashboard metrics recipe is documented. (ADR 0016)
- [x] **TEL-03**: Catalog and declaration failures use the closed `%Fablebook.Error{type:}` set. Declaration errors include file, line, invalid value, and a corrective action; error messages have snapshot tests. (ADR 0016)
- [x] **PERF-01**: A 5,000-Scenario Catalog builds in at most 1.5 seconds, `t(5000)/t(500) < 15`, and the build makes no `Code` calls. (ADR 0015, INT-20261028-01)
- [x] **COMPAT-01**: The `ComponentInfo` contract passes on the supported floor, latest, and LiveView canary lanes; an injected reflection failure degrades to manual controls without crashing. Keep the authorized Phoenix >=1.8.17 floor and current dependency pins. (ADR 0007, ADR 0008, INT-20261028-18, INT-20261121-03)

### Regression protection

- [x] **REG-01**: After catalog changes, a developer can still use the delivered operator Book and fixed bundle with their existing routes, navigation cues, Canvas/bundle renderer parity, deterministic output, redaction, containment, selector bounds, and production exclusion. Preserve Book/Journey/Scenario breadcrumbs and sibling links, stable direct Scenario URLs, selected/bookmark cues, and visible Canvas failure guidance. Keep the existing core/floor coverage; capture a fresh local browser review if navigation or presentation changes. (INT-20261201-02, ADR 0003, ADR 0010, ADR 0027)

## Future Requirements

- Full CORE-03 citation existence and canon enforcement, owned by the later canon phase.
- General render seam, rules engine, and generated tests (`story-model:2` / legacy Phase 4).
- Controls and URL state, generalized bundle selection, additional Books, real adopter dogfood, and the broader workbench roadmap.

## Out of Scope

- Runtime source loading or evaluation, request-derived modules or atoms, and a global catalog/cache process.
- Controls, generalized rendering, rules-engine work, generated tests, broad bundle selection, and multi-Book or adopter dogfood work.
- The LLM-agent CLI/API seed, guard aggregate work, release, deployment, and publication.
- Dependency additions, dependency downgrades, or changes to the owner-authorized Phoenix security floor.

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| CORE-01 | Phase 10 | Complete |
| CORE-02 | Phase 10 | Complete |
| CORE-03 | Phase 10 | Complete (citation shape only) |
| CORE-04 | Phase 10 | Complete |
| CORE-05 | Phase 10 | Complete |
| CORE-06 | Phase 10 | Complete |
| CORE-07 | Phase 10 | Complete |
| TEL-01 | Phase 10 | Complete |
| TEL-02 | Phase 10 | Complete |
| TEL-03 | Phase 10 | Complete |
| PERF-01 | Phase 10 | Complete |
| COMPAT-01 | Phase 10 | Complete |
| REG-01 | Phase 10 | Complete |

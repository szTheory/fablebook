# Architecture Patterns: Story Model and Catalog

**Project:** Fablebook — `story-model:1` (legacy Phase 3; proposed global Phase 10)
**Researched:** 2026-12-01
**Confidence:** HIGH for current implementation and delivered behavior; MEDIUM for target design where ADRs specify a broader unimplemented model.

## Scope and evidence rule

This note describes the latest local checkout inspected at `6cce1161db101e312ec979b02d164e8d55347792` (`main`, two planning-only commits ahead of `origin/main` at `4c4222648c8eb3e74ce35111cefcd205d00445d5`). No implementation for `story-model:1` exists yet. `first-inspectable-book:8` and `fixed-book-bundle:9` are delivered prerequisites. The rolling roadmap proposes the selected Story Model/Catalog scope as global Phase 10, and says it establishes a typed foundation without proving real-component dogfood (`.planning/references/PRODUCT-ROADMAP.md:15-25`; `.planning/migrations/2026-11-11-milestone-reset/PHASE-MAP.json:20-40`).

**Fact** means behavior observed in current source or delivered evidence. **Inference/recommendation** means a design conclusion from that evidence and the accepted ADRs. ADR aspirations are not treated as shipped behavior.

## Recommended architecture

Keep the current compile-time boundary and evolve it into a pipeline with pure metadata normalization between host-authored modules and the UI:

```text
host `storybook/` .ex modules (dev/test compile paths)
  ├─ Book declaration: fixed identity, mount path, component inventory
  └─ Story declarations: subject + tier + compiled Scenario metadata
              │ compile-time validation and generated metadata functions
              ▼
      `Fablebook.Story` / Book declaration helpers
              │ fixed compiled references only; no eval or request-derived atoms
              ▼
       `Fablebook.Catalog.build(book)` — pure normalized result
         ├─ Story identity and subject index
         ├─ Scenario identity, Group membership, canonical route data
         ├─ Unstoried entries from the declared component inventory
         └─ bounded errors + catalog build telemetry
              │
       ┌──────┴─────────┐
       ▼                ▼
  `BookLive`         fixed bundle task
  sidebar/routes     (already shipped for one Scenario)
       │                │
       ▼                ▼
 host Canvas iframe   shared `Fablebook.Render` seam
 (existing)            (delivered by Phase 9 for the supported operator subject)
```

**Recommendation:** Treat the Book as the trusted root of a finite compiled graph. Declaration-time helpers should capture metadata and stable references; Catalog building should validate and normalize that graph into ordinary maps/lists; request routing should resolve only exact strings against that normalized catalog. Keep reflection isolated behind one adapter (`ComponentInfo`) and keep the Canvas renderer outside the metadata layer. Do not add a registry process or persistent cache for this phase; preserve the accepted ADR design of an on-demand pure catalog and re-evaluate performance with deterministic proxy gates.

### Current component boundaries and behavior

| Component | Current responsibility and observed behavior | Evidence |
|---|---|---|
| `Fablebook.Story` | `use Fablebook.Story` registers an accumulating attribute and callbacks. `@on_definition` records only functions immediately preceded by `@scenario`, storing function name, arity and metadata map; `@before_compile` exports `__fablebook_story__/0` with a story ID derived from the module’s last segment unless explicitly set with internal `@fablebook_story_id`. It does not currently declare/validate subject, tier, the full scenario vocabulary or citation shape. | `lib/fablebook/story.ex:10-55` |
| Book module | A host-authored module exports `__fablebook_book__/0` with `id`, `title`, `description`, `path`, and a literal `story_modules` list. No public Book declaration macro or `components:` inventory exists in current code. | `hosts/operator/storybook/operator_book.ex:1-15` |
| `Fablebook.Catalog` | Accepts a compiled Book module; checks loading and the exported Book function; validates Book fields; permits only loaded Story modules under the Book module namespace with `__fablebook_story__/0`; validates scenario function exports and required title/description; derives Story IDs from the final module segment and Scenario IDs from function names; rejects duplicate Story IDs and duplicate Scenario IDs within a Story. Request IDs are exact-compared strings. | `lib/fablebook/catalog.ex:24-50,66-97,99-179` |
| `Fablebook.BookLive` | Builds the Catalog while handling catalog, Book, Journey, Canvas, and unavailable routes. It renders the persistent Book/Journey/Scenario tree, Journey overview, breadcrumbs, sibling Scenario links, and selected Canvas iframe. Scenario functions are invoked by their compiled module/function reference; arity 1 receives `%{}`. | `lib/fablebook/book_live.ex:14-32,53-90,100-185,241-322,358-420,423-449` |
| Router macro and host routes | `Fablebook.Router.fablebook/2` accepts literal aliases/module references and rejects a production mount at compile time. The actual operator host registers Book/Journey/Canvas routes under the dev routes guard. | `lib/fablebook/router.ex:23-56,79-110`; `hosts/operator/lib/operator_host.ex:141-155` |
| Operator Book / bundle | One compiled `OperatorHost.Book.DispatcherRecovery` Story includes the two fixed Scenarios `failed_shipment` and `bulk_reassignment`. The bundle deliberately selects only `operator/dispatcher_recovery/failed_shipment` and resolves it through the existing Catalog. | `hosts/operator/storybook/operator_book.ex:1-15,17-78`; `hosts/operator/storybook/operator_bundle.ex:6-7,191-199` |
| Renderer | Canvas uses `Fablebook.Render.render/3`; Phase 9 routes the fixed bundle through that same renderer and tests markup parity. This is a delivered thin render seam for the selected subject, not general support for arbitrary Story subjects. | `lib/fablebook/book_live.ex:463-467`; `.planning/milestones/v0.8-phases/09-generate-the-fixed-scenario-bundle/09-VERIFICATION.md:90-108` |

### Data flow and build ordering

**Current fact.** A developer-authored Book is passed as a literal module reference through the router’s LiveView session; `BookLive` calls `Catalog.build/1`; Catalog validates the Book’s explicit Story module list and returns Story/Scenario references and presentation fields; route params are compared as strings; only then does Canvas invoke the chosen function. Phase 8 verification records stable Journey-scoped navigation and exact fixed-ID resolution, including duplicate Scenario names across Journeys (`08-VERIFICATION.md:83-89`). The v0.8 fixed bundle uses the same Catalog and shared renderer (`09-VERIFICATION.md:90-108`).

**Recommendation / dependency order within the selected scope:**

1. Define the compile-time Story and Book metadata schema, including subject reference, tier, stable IDs, groups, and accepted Scenario metadata. Validate declaration shape early with file/line-aware errors while keeping generated metadata functions small.
2. Normalize one explicit Book into a deterministic Catalog. Validate subject ownership, unique IDs, function exports, metadata references, and group membership before rendering. Compute stable route identities once from declared IDs and module/function identity, retaining legacy routes as compatibility aliases if canonical paths change.
3. Add the component inventory adapter and Unstoried projection after the Story metadata shape is fixed; this consumes Book `components:` and requires isolated reflection contracts.
4. Adapt `BookLive` to consume the richer normalized catalog without replacing the working sidebar → Journey overview → Scenario → Canvas flow. Preserve current operator Book output, route semantics, and bundle selector as integration regressions.
5. Connect code reload to catalog reconstruction only after the pure builder and route IDs are stable. Keep rebuild state local to the LiveView lifecycle; do not introduce an application process/ETS cache just to pass reloads.
6. Add closed error/telemetry coverage and performance measurements at the catalog boundary. These are cross-cutting contracts, not substitutes for Catalog correctness.

This ordering is an inference from the current dependencies. It keeps model validation upstream of route behavior, makes Unstoried dependent on declared subject inventory, and avoids coupling hot reload to a still-changing metadata model.

## Actual state versus target gaps

| Concern | Current observed state | Target/gap for this scope |
|---|---|---|
| Compiled metadata | Stories are compiled `.ex` modules and expose one metadata function; the macro stores `title`, `desc`, and arbitrary listed metadata but only requires title/desc later in Catalog. The operator host includes `storybook` in dev/test `elixirc_paths`; production uses only `lib`. | Complete typed `subject:` and `tier:` plus scenario metadata schema/validation is not implemented. Product requirements CORE-01–03 remain unchecked (`.planning/references/PRODUCT-REQUIREMENTS.md:18-22`); current Story macro supports part of the mechanism, not the promised contract. |
| Catalog discovery | Current Book supplies a fixed `story_modules` list. It is not discovered by scanning `Application.spec/2` and does not inspect host components. The Catalog is deterministic from that list and rejects malformed modules. | ADR 0008 describes module namespace discovery, a pure Catalog, and component discovery; only the explicit fixed-list/pure-normalization subset exists (`docs/adr/0008-catalog-discovery-and-ids.md:13-22`). For security and determinism, keep an explicit compiled allow-list/inventory as the root of discovery; do not let request input choose module names. |
| IDs and routes | Story IDs derive from the final module segment; Scenario IDs are function names. Duplicate Story IDs and duplicate Scenario IDs within each Story are rejected; equal Scenario IDs across different Stories are supported by the route shape. `Catalog.resolve/4` requires the Book/Story/Scenario triple. BookLive uses `/book/:book_id/journey/:story_id?scenario=...` and `/canvas/:book_id/:story_id/:scenario_id`. | ADR 0008's namespace-derived Story IDs, optional explicit rename IDs, collision diagnostics, and group-child URL support are not all implemented. Current ID validation does not enforce injective full namespace IDs; only final-segment uniqueness is checked. Group metadata is stored but never interpreted into a grouped view or address model. |
| Groups and stable links | Owner-reviewed product language defines a Group as Scenarios shown together while each Scenario retains identity and address (`GLOSSARY.md` “Group”). UI has a Journey overview listing all Scenarios for that Story; it labels the parent as “Journey,” not Group. There is no group-aware display or grouping behavior. | Add first-class group metadata as presentation grouping while keeping Scenario ID and canonical link at the Scenario level. Do not repurpose Journey semantics or flatten grouped Scenarios into identity-less children. The phase should preserve stable Scenario links and exact string routing. |
| Code reload | No Fablebook-specific Catalog reload callback, `handle_info` path or invalidation hook was found in `Story`, `Catalog`, `BookLive`, or the operator routes. `BookLive` builds on route handling, so subsequent routed requests can observe newly compiled metadata, but this does not establish an already open LiveView refreshes correctly. | Product requirement CANVAS-06 says recompiling a Story/component updates the open UI without restart (`PRODUCT-REQUIREMENTS.md:50`). ADR 0008 says rebuild on code-reload notification and disallows a cache process/ETS/`persistent_term` (`docs/adr/0008-catalog-discovery-and-ids.md:13-15`). Treat hot-reload behavior as unverified/unshipped until an integration test proves update of an open LiveView. |
| Components without Stories | There is no `Fablebook.ComponentInfo` module in `lib/`, no component inventory in the Book, and no Unstoried UI. Current navigation includes only Story modules supplied by the Book. | CORE-05/06 and ADR 0008 define component inventory, declaration-order metadata, one Story per component, and Unstoried entries. Add reflection only inside a single adapter with a contract test across supported compatibility lanes; fallback to manual controls/banner on reflection incompatibility, as ADR 0008 requires. No reflection API is used by current Catalog. |
| Typed errors and telemetry | `Catalog.build/1` returns three small atoms (`:invalid_book`, `:invalid_story`, `:duplicate_id`); `BookLive` collapses Catalog failures to an unavailable page. A general `%Fablebook.Error{}` exists for rendering/bundle concerns, but Catalog does not use it. No Catalog build span or event is wired in the inspected path. | ADR 0016 describes a closed `%Fablebook.Error{type:}` set and telemetry spans with whitelisted metadata and no attached handlers (`docs/adr/0016-telemetry-and-errors.md:8-14`). Reuse the established error module/catalogue when modeling Catalog failures; add only domain-specific types/events that belong to `story-model:1`. Verify the catalogue’s event ownership rather than instrumenting unrelated host LiveViews. |
| Performance | `Catalog.build/1` calls `Code.ensure_loaded?/1` for the Book and each Story and reads module exports/metadata while building. BookLive may call it more than once in one route path (for example an invalid route falls back through `unavailable_socket/1`). No Catalog perf tests were found in the current operator test suites. | ADR 0015 sets deterministic proxy goals: 5000 Scenarios ≤1.5s; `t(5000)/t(500) < 15`; zero `Code` module calls during build; workbench mount reductions ≤1.25× pinned reference (N=500); host compile +500 stories ≤15% and one component recompiles at most one Story; zero added processes (`docs/adr/0015-performance-gates.md:8-23`). These are acceptance targets, not current evidence. Phase 10 should decide which model/catalog gates are necessary for its footprint and avoid claiming the full 5000-scale gate unless tested. |
| Supported lanes | Project currently declares Elixir `~> 1.18`, Phoenix `>= 1.8.17 and < 2.0.0`, LiveView `>= 1.2.9 and < 2.0.0`; core lock has Phoenix 1.8.17 / LiveView 1.2.14 and floor lock has Phoenix 1.8.17 / LiveView 1.2.9. Operator host includes the Book in dev/test only. CI runs operator host tests and production-boundary check in core and floor jobs. | Preserve core and floor lane compatibility in changed Story/Catalog behavior. Do not claim the broader ComponentInfo contract is covered on a LiveView canary based on current CI; the current `.github/workflows/ci.yml` lanes are core, floor, dialyzer/security plus other jobs, with no ComponentInfo contract present. ADR 0007's prose names Phoenix 1.8.9 as the floor, but current `mix.exs` and checked floor lock require/use 1.8.17; treat code/lock and live CI as the supported fact, and resolve ADR drift if the minimum is intentionally changed. |

## Patterns to follow

### Compile metadata once; resolve runtime IDs as strings

**Fact:** the existing macro emits `__fablebook_story__/0`, and the Catalog checks fixed module references and uses exact string comparison rather than converting route input into atoms or modules (`story.ex:38-55`; `catalog.ex:3-8,43-64,89-97`).

**Recommendation:** extend compiled declarations without runtime source parsing, `Code.eval_*`, request-derived atoms, or module-name construction from URL params. Preserve exact-match resolution and validate all references at build time. This matches ADR 0001/0004 and supports deterministic bundle output.

### Keep host rendering inside the host pipeline

**Fact:** the selected Scenario is rendered in a same-origin iframe through the host routes; Phase 8 verification records the real Canvas, host assets/hooks/CSP and accepted Chrome evidence for readiness/failure. Phase 9 confirms the bundle and Canvas share the renderer. (`08-VERIFICATION.md:83-89`; `09-VERIFICATION.md:90-108`.)

**Recommendation:** model/metadata changes should leave Router and Canvas render boundaries intact. Continue using the existing BookLive route and Canvas without adding a separate renderer or preview server (ADR 0003, `docs/adr/0003-iframe-canvas-through-host-pipeline.md:13-27`).

### Isolate framework reflection behind ComponentInfo

**Fact:** current Catalog never calls Phoenix `__components__/0` or reads attr/slot declarations. ADR 0008 defines a dedicated `ComponentInfo` boundary, re-sorts by line, contract-tests it, and degrades to manual controls with a banner if the framework contract changes (`docs/adr/0008-catalog-discovery-and-ids.md:20-22`).

**Recommendation:** if this selected scope needs component inventory or subject metadata, put framework-private/reflection details in that single adapter and keep Catalog dependent on a small normalized contract. Do not place `__components__/0` assumptions throughout Story, Catalog and BookLive.

## Anti-patterns to avoid

### Runtime story-file loading or arbitrary module discovery from input

**Why:** it reintroduces evaluation and atom-exhaustion risk, bypasses compile-time validation, and breaks dev/test parity. Continue the compiled-module approach from ADR 0001 and no-eval/no-new-atoms boundary in ADR 0004 (`docs/adr/0001-stories-are-compiled-modules.md:12-22`; `docs/adr/0004-no-eval-no-new-atoms.md:11-18`).

### Treating grouped Scenario display as a different route identity

**Why:** groups are display cohorts, not identity containers; losing child URLs conflicts with GLOSSARY.md and owner feedback. Keep IDs tied to the Story/Scenario declaration and allow group navigation to resolve to each Scenario.

### Introducing a global cache or supervision process before measuring

**Why:** accepted Catalog design avoids process/ETS/`persistent_term` cache and targets rebuild on reload. A cache adds lifecycle and stale-code invalidation problems; first measure pure build and LiveView reductions against ADR 0015.

### Expanding this increment into render controls or dogfood

The scope is `story-model:1`. The roadmap explicitly places the Story Model render seam in the later `story-model:2` slot; controls/URL state, UI redesign, applied brand canon, multi-Book rollout, real adopter dogfood, and guard continuation have separate typed ownership/prerequisites (`PRODUCT-ROADMAP.md:19-37`). Phase 10 should stop at a usable compiled model/catalog and preserve the fixed-bundle integration, not implement arbitrary controls or claim a real component catalog.

## Scalability considerations

| Concern | At current fixed Book | At 10–500 Scenarios | At 5,000 Scenarios |
|---|---|---|---|
| Catalog construction | Small fixed list; built on demand on route handling. | Keep reduction and normalization linear in module/Scenario count; build once per route lifecycle where practical without a global cache. Measure mount/rebuild reductions. | ADR 0015 target is ≤1.5s at 5,000, ratio <15 vs 500, and zero `Code` module calls. This is a target only; current implementation explicitly calls `Code.ensure_loaded?`, and there is no recorded benchmark evidence. |
| Route identity | Explicit Book + Story + Scenario strings; Journey query selects Scenario. | Enforce uniqueness and canonical encoding at Catalog build, including same-name Scenarios in different Stories. | Do not use filesystem paths or module string parsing on each request; derive stable identity from compiled declarations and pre-normalize lookup data if measurements justify it. |
| LiveView/sidebar | Two Scenarios in one Story; selected Journey overview and sidebar are rendered from Catalog assigns. | Preserve the owner-reviewed sidebar-to-Canvas flow and avoid retransmitting unchanged navigation on later control changes. | Grid/lazy rendering and diff budgets belong to later Canvas/render phases; do not pull these features into the model milestone. |
| Reflection | None currently. | Contract-test `ComponentInfo` against real supported Phoenix/LiveView metadata and add graceful fallback. | Keep reflection cost out of repeated route handling; precompute normalized metadata at compile/Catalog-build boundary. |

## Relevant project evidence

- Phase 8 verification: `.planning/milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-VERIFICATION.md:81-89` (first view, Journey/Scenario navigation, fixed Book Canvas, production exclusion).
- Phase 9 verification: `.planning/milestones/v0.8-phases/09-generate-the-fixed-scenario-bundle/09-VERIFICATION.md:90-108,112-120` (shared renderer, Catalog resolution, parity, fixed selector; browser evidence explicitly not-run).
- Current operator route/navigation coverage is in `hosts/operator/test/operator_host_test.exs`; the fixed bundle tests are in `hosts/operator/test/bundle_test.exs`. The prior verification reports record passing focused evidence; no tests were run for this research task.
- Product definitions: `GLOSSARY.md` (Book/Story/Scenario/Group/Journey/Unstoried); owner feedback: `.planning/references/OWNER-UX-FEEDBACK.md` (“keep a selected Journey overview, direct stable Scenario links, and hierarchy Book → Journey → Scenarios → Scenario”).

## Sources

- Current source: `lib/fablebook/story.ex`, `lib/fablebook/catalog.ex`, `lib/fablebook/book_live.ex`, `lib/fablebook/router.ex`, `hosts/operator/storybook/operator_book.ex`, `hosts/operator/storybook/operator_bundle.ex`, `hosts/operator/lib/operator_host.ex`.
- Product context and acceptance: `.planning/references/PRODUCT-REQUIREMENTS.md`, `.planning/references/PRODUCT-ROADMAP.md`, `.planning/migrations/2026-11-11-milestone-reset/PHASE-MAP.json`, `GLOSSARY.md`, `.planning/references/OWNER-UX-FEEDBACK.md`.
- ADRs: `docs/adr/0001-stories-are-compiled-modules.md`, `0002-scenarios-are-plain-functions.md`, `0003-iframe-canvas-through-host-pipeline.md`, `0004-no-eval-no-new-atoms.md`, `0007-version-floors.md`, `0008-catalog-discovery-and-ids.md`, `0014-testing-strategy.md`, `0015-performance-gates.md`, `0016-telemetry-and-errors.md`, `0018-dependency-budget.md`, `0023-vocabulary-scenario-and-tiers.md`.

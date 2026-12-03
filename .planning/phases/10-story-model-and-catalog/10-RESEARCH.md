<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

The owner selected all identified discussion areas and directed Codex to follow its recommendations. These recommendations are bounded by earlier owner decisions and the approved Phase 10 requirements.

### Catalog hierarchy and continuity
- **D-01:** Add the component inventory as a `Components` branch inside the Book sidebar, organized Tier → Section, with Foundations kept separate. Keep the delivered Book → Journey → Scenario tree intact alongside it; preserve its labels, direct URLs, breadcrumbs, sibling links, selection/bookmark cues, and Canvas behavior.

### Grouped Scenario navigation
- **D-02:** Show Scenario groups as non-routing headings within the existing Journey/Story view. Each Scenario remains an individual link with stable module-and-function identity and URL; moving a Scenario between groups does not change its identity or route. Ungrouped Scenarios remain in the same list.

### Unstoried component behavior
- **D-03:** Keep components without a Story as inline Unstoried entries in their Tier/Section group. Show only declaration-backed attr candidates using `default`, then `examples`, then `values`; when none are available, show “Needs a story.” Do not add a separate Inspector or detail screen, invent values, render a fabricated Scenario, or add an editable control surface. The earlier Phase 8 decision against a broad Inspector remains in force.

### Host reload behavior
- **D-04:** After the existing host reload, refresh an already-open Catalog so added and deleted Story modules are reflected without restarting the host. If the selected Scenario was deleted, retain its stable URL and show the existing safe unavailable-state guidance; do not crash or silently redirect. Research must confirm the smallest supported implementation within the existing host reload path, without adding a watcher, cache process, or dependency.

### Source freshness and regression control
- **D-05:** Build from the latest source on `main`. The remote `main` tip was checked at `4c42226`; the approved planning commit `c2d2852` and intervening commits change planning documents only. Recheck and reconcile the latest remote before phase planning and implementation; preserve existing local work and delivery receipts. Do not reopen or recreate delivered Phase 8/9 work unless new evidence identifies a scoped regression.
- **D-06:** Keep the Phoenix >=1.8.17 minimum and dependency pins. Do not treat Phase 8 browser observations as current or Phase 9 browser evidence as passed. Any navigation or presentation changes need fresh local browser evidence.
- **D-07:** Keep all inherited safety stops listed in the phase boundary. Phase 10 does not close or weaken them.

### the agent's Discretion
- Choose internal modules, data structures, compile-time validation structure, and the smallest adapter boundaries that satisfy the approved contracts.
- Research the `ComponentInfo` behavior on the supported floor/latest and LiveView canary lanes, actual host-reload behavior, exact catalog performance measurement, and telemetry/error contracts. Recommend the smallest implementation that meets the already approved criteria; surface any conflict with an ADR or a prior owner decision instead of weakening it.
- Keep verification ordered from inexpensive, source-grounded checks to slower suites, and add no dependency. Use the current Phoenix and LiveView support envelope.

### Deferred Ideas (OUT OF SCOPE)

None — discussion stayed within the approved Phase 10 scope. Full citation existence/canon enforcement, the general render seam and rules engine, Controls, generalized bundle selection, additional Books, adopter dogfood, and the remaining product roadmap stay in their recorded later scopes.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| CORE-01 | Authors can declare compiled `.ex` Stories under `storybook/` in development and test with `use Fablebook.Story, subject:, tier:`; the macro injects at most 20 lines. | Extend compiled metadata collector and compile-time validation; current macro ignores opts. |
| CORE-02 | Scenarios are plain functions: arity 0 returns attrs/slots data and arity 1 returns a `~H` template. Slots are never strings; plain text is escaped and rich slots are captured functions. | Preserve this function boundary; validate shape without evaluating authored strings. |
| CORE-03 (partial) | Citation shape is checked at compile time. This milestone does not add citation existence or canon enforcement; those remain with the later canon scope. | Keep citation validation bounded to declaration shape. |
| CORE-07 | Each Story has exactly one subject and each component has at most one Story. Area and Screen subjects are presentational function components; LiveComponents with declared controls are allowed up to Area; a LiveView subject requires a Waiver. Pages are catalog entries without a subject. | Put declaration checks at compile time; do not add the deferred renderer/controls. |
| CORE-04 | Catalog construction is pure and consistent in development and test, with no cache process, ETS, or `:persistent_term`. Scenario IDs come from module namespace plus function name, and every Scenario—including grouped Scenarios—has a stable URL. A host reload discovers added and deleted Story modules without a restart. | Current Catalog is fixed-list/on-demand but calls `Code.ensure_loaded?/1`; URL mapping and reload need focused handling. |
| CORE-05 | Components listed by a Book without a Story appear as Unstoried entries. Required attrs use `default`, then `examples`, then `values`; otherwise the entry says “Needs a story.” Fablebook never invents a value. | Isolate Phoenix metadata access; display declarations only. |
| CORE-06 | The catalog and sidebar use the four tiers Primitive, Pattern, Area, and Screen; product-noun Sections nest within tiers, and Foundations remains separate. | Implement hierarchy in the Components sidebar branch. |
| TEL-01 | Events listed by `Fablebook.Telemetry.events/0` exactly match emitted events: every listed event is emitted and no unlisted event is emitted. | Add one catalogue-vs-emission contract test. |
| TEL-02 | Telemetry metadata is limited to IDs, counts, and enums. Fablebook attaches no handlers, and the LiveDashboard metrics recipe is documented. | Keep telemetry emit-only and sanitize metadata. |
| TEL-03 | Catalog and declaration failures use the closed `%Fablebook.Error{type:}` set. Declaration errors include file, line, invalid value, and a corrective action; error messages have snapshot tests. | Reuse the error boundary and snapshot messages. |
| PERF-01 | A 5,000-Scenario Catalog builds in at most 1.5 seconds, `t(5000)/t(500) < 15`, and the build makes no `Code` calls. | Existing Catalog violates the last criterion; ADR gives median-of-five measurement. |
| COMPAT-01 | The `ComponentInfo` contract passes on the supported floor, latest, and LiveView canary lanes; an injected reflection failure degrades to manual controls without crashing. Keep the authorized Phoenix >=1.8.17 floor and current dependency pins. | Existing locks cover floor/latest; current CI evidence does not cover a ComponentInfo canary contract. |
| REG-01 | After catalog changes, a developer can still use the delivered operator Book and fixed bundle with their existing routes, navigation cues, Canvas/bundle renderer parity, deterministic output, redaction, containment, selector bounds, and production exclusion. Preserve Book/Journey/Scenario breadcrumbs and sibling links, stable direct Scenario URLs, selected/bookmark cues, and visible Canvas failure guidance. Keep the existing core/floor coverage; capture a fresh local browser review if navigation or presentation changes. | Keep existing focused host/bundle checks and run a fresh browser review only if presentation/navigation changes. |

Source: `.planning/REQUIREMENTS.md:15-36` (quoted requirement phrases above are verbatim).
</phase_requirements>

# Phase 10: Story Model and Catalog - Research

**Researched:** 2026-12-01  
**Domain:** Elixir/Phoenix LiveView compiled metadata, Catalog discovery, operator UI continuity  
**Confidence:** MEDIUM

## Summary

Use the current compiled Story and Book modules as the source of truth, extend their compile-time metadata, and build a deterministic per-request/in-memory Catalog for the Book sidebar and Unstoried inventory. Keep Phoenix component reflection behind a small `ComponentInfo` adapter; use declared attr metadata only, preserve exact route strings, and do not add a global cache, watcher, or dependency. Existing Story/Book functions remain the runtime boundary. [VERIFIED: `lib/fablebook/story.ex:10-55`, `lib/fablebook/catalog.ex:24-64`; `docs/adr/0008-catalog-discovery-and-ids.md:13-22`]

Current code is an operator integration fixture, not the general model: Story use options are ignored; Catalog accepts only the Book's fixed Story module list; there is no component inventory or ComponentInfo adapter. Catalog build calls `Code.ensure_loaded?/1` in two places, directly conflicting with PERF-01’s zero-`Code`-call criterion. More importantly, the checked-in operator host has no active code-reload path: the endpoint has no CodeReloader plug, dev config does not enable one, and the host Mix project declares neither reloadable compilers nor a Mix listener. Phoenix 1.8.17's reloader returns the same public `:ok` for changed and no-op compiles; it does not signal connected LiveViews. D-04 therefore remains unproven and needs a required runtime trace or an explicit owner-approved reload path. [VERIFIED: `lib/fablebook/story.ex:10-15`, `lib/fablebook/catalog.ex:27-33,89-95`, `hosts/operator/lib/operator_host.ex:160-189`, `hosts/operator/config/config.exs:3-24`, `hosts/operator/mix.exs:1-52`, `deps/phoenix/lib/phoenix/code_reloader.ex:11-63`, `deps/phoenix/lib/phoenix/code_reloader/server.ex:154-165,379-423`]

**Primary recommendation:** Compile and validate Story declarations, normalize a stable Catalog from compiled references, add a Components branch whose normal Unstoried entries stay read-only, and preserve existing operator URLs and renderer. Keep the factual reload stop visible: the current host has no configured reload signal. The approved context and UI spec already define the narrow fallback: only a reflection-failed component with an explicit Book-owned declaration gets transient, component-scoped controls; if that state cannot be isolated, stop before expanding UI scope. [VERIFIED: `.planning/phases/10-story-model-and-catalog/10-CONTEXT.md:31`, `.planning/phases/10-story-model-and-catalog/10-UI-SPEC.md:117-118`, `docs/adr/0008-catalog-discovery-and-ids.md:21`]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Story declarations and errors | API / Backend | — | Elixir compile-time macros own declaration metadata and validation. |
| Catalog and ComponentInfo | API / Backend | — | Compiled module references and component declarations are normalized server-side. |
| Components/Story sidebar and URL selection | Frontend Server (SSR) | Browser / Client | `BookLive` renders the LiveView navigation; the browser follows existing links and cues. |
| Host reload refresh | Frontend Server (SSR) | API / Backend | Reload lifecycle must refresh the open LiveView’s Catalog without a new process/cache. |
| Canvas and fixed bundle | Frontend Server (SSR) | — | Existing Canvas uses host pipeline; bundle is a dev/test host task and shares the renderer. |

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Elixir / Mix | `~> 1.18` | Compiled declarations, Catalog, ExUnit | Existing project language/toolchain. |
| Phoenix | `>= 1.8.17 and < 2.0.0` | Router, endpoint, host pipeline | Owner-authorized security floor; keep existing pins. |
| Phoenix LiveView | `>= 1.2.9 and < 2.0.0` | Book/Catalog UI and connected navigation | Existing server-rendered workbench. |
| Phoenix HTML | `~> 4.1` | HTML rendering | Existing rendering dependency. Component metadata is read from Phoenix.Component declarations via an adapter. |

The source declares `elixir: "~> 1.18"`, `{:phoenix, ">= 1.8.17 and < 2.0.0"}`, `{:phoenix_live_view, ">= 1.2.9 and < 2.0.0"}`, and `{:phoenix_html, "~> 4.1"}`. The root lock pins Phoenix 1.8.17 and LiveView 1.2.14; the floor lock pins Phoenix 1.8.17 and LiveView 1.2.9. [VERIFIED: `mix.exs:7-16,42-48`, `mix.lock:16,18`, `mix.floor.lock:16,18`]

**Installation:** None. Use existing dependencies and lockfiles; dependency additions/downgrades are out of scope. [VERIFIED: `.planning/REQUIREMENTS.md:44-49`]

## Architecture Patterns

### System Architecture

```mermaid
flowchart LR
  A[Compiled Book and Story modules] --> B[Compile-time declarations and validation]
  B --> C[Pure Catalog build from compiled references]
  D[Book component list] --> E[ComponentInfo adapter]
  E --> C
  C --> F[BookLive: Components and Story navigation]
  F --> G[Exact stable URL selection]
  G --> H[Scenario function]
  H --> I[Existing shared Render]
  I --> J[Same-origin Canvas]
  I --> K[Fixed bundle]
  L[Required reload signal: absent in current host] --> C
```

The Catalog should hold only compiled module/function references and normalized metadata; route strings are compared exactly. Do not derive atoms/modules from request input. [VERIFIED: `lib/fablebook/catalog.ex:43-64`; `docs/adr/0004-no-eval-no-new-atoms.md:11-18`]

### Recommended Project Structure

```
lib/fablebook/
├── story.ex       # compile-time declaration metadata and validation
├── catalog.ex     # pure normalized Book/Story/component inventory
├── component_info.ex # sole Phoenix component metadata adapter
└── book_live.ex   # existing routes, sidebar, overview, unavailable state
hosts/operator/
├── storybook/     # existing dev/test compiled Book and Stories
└── test/          # delivered route, Canvas, bundle, and boundary checks
test/              # core declaration/catalog/telemetry/performance contracts
```

Current host compiles `storybook` in dev/test and `lib` in production. Preserve that boundary and the existing router mount. [VERIFIED: `hosts/operator/mix.exs:30-39`, `hosts/operator/lib/operator_host.ex:137-155`]

### Compile-Time Story Pattern

Extend the existing macro with the required subject/tier metadata and validate before emitting its callback. Keep Scenarios plain functions: the requirement states “arity 0 returns attrs/slots data and arity 1 returns a `~H` template”; ADR 0002 adds “A string is always escaped text” and rich slots are captured functions. Keep full citation existence/canon checks deferred. [VERIFIED: `.planning/REQUIREMENTS.md:15-18`; `docs/adr/0002-scenarios-are-plain-functions.md:8-21`; current collector: `lib/fablebook/story.ex:18-55`]

### Component Metadata and Unstoried Pattern

Make `ComponentInfo` the only reader of Phoenix’s `__components__/0`; ADR 0008 calls that API undocumented and says it may return attrs/slots in name order, so normalize declaration order and contract-test the adapter on floor/latest/canary. Phoenix’s official docs describe `default`, `examples`, and `values` declaration options; follow owner-locked candidate precedence and show no fabricated values. [VERIFIED: `docs/adr/0008-catalog-discovery-and-ids.md:11,21-22`; CITED: [Phoenix.Component docs](https://phoenix-live-view.hexdocs.pm/Phoenix.Component.html)]

Display unstoried components inline under Tier → Section and Foundations separately. Normal successful metadata rows remain read-only. On reflection failure, use the already-approved narrow degraded state: show fallback controls inline only if the Book explicitly declares them for that component; the preview is transient and scoped to that component/session, with no input, persistence, or crash when a candidate or fallback is absent. [VERIFIED: `.planning/phases/10-story-model-and-catalog/10-CONTEXT.md:31`, `.planning/phases/10-story-model-and-catalog/10-UI-SPEC.md:117-118`, `.planning/REQUIREMENTS.md:32`]

**Page and citation boundary:** A Page is a Catalog entry without a subject or its own Scenario list; the glossary says a Page “may embed live scenarios,” but this phase has no Page renderer. Keep Pages as a distinct entry kind. The project contract permits several Job citations, and the glossary says “one or more Jobs”; the precise source syntax for that collection is not specified. Recommendation: normalize the authored value to a collection and validate each member's shape independently, so one malformed member rejects the declaration. This phase validates citation shape only; it does not resolve IDs against a canon. Treat the collection syntax as an implementation choice to document, not an established contract. [VERIFIED: `.planning/PROJECT.md:143-150`; `GLOSSARY.md:43-45,335-336,361-363`; `.planning/REQUIREMENTS.md:17-18`; ASSUMED: list-shaped source syntax]

### Routing and Reload Pattern

ADR 0008 sets the intended count: build once per workbench LiveView mount, hold the Catalog in assigns, and rebuild only on code-reload notification. Current `BookLive` instead invokes `Catalog.build/1` from `handle_params` paths, so route patches can rebuild repeatedly. Plan for one mount build, reuse for in-session route patches, and one rebuild per successful reload notification; deleted selection should use the existing unavailable state. [VERIFIED: `docs/adr/0008-catalog-discovery-and-ids.md:13-20`; `lib/fablebook/book_live.ex:14-32,241-323,324-355`]

Group names are headings only; Scenario identity and route do not depend on group membership. ADR 0008 defines Story identity as namespace path and Scenario identity as function name; Phase 10 requires the combined module/function identity. Keep those internal identities separate from the public route token: preserve the current operator URL `/admin/dev/fablebook/book/operator/journey/dispatcher_recovery?scenario=failed_shipment` as an alias to its compiled module/function pair. [VERIFIED: `docs/adr/0008-catalog-discovery-and-ids.md:15-20`; `.planning/REQUIREMENTS.md:22`; `hosts/operator/README.md:63-76`; `lib/fablebook/catalog.ex:112-118,137-153`]

**Reload evidence and compiler ordering:** Installed Phoenix 1.8.17's `Phoenix.CodeReloader.reload/2` publicly returns `:ok | {:error, binary()}`; the server aggregates Mix compiler `:ok`, `:noop`, and `:error`, then maps both successful states to `:ok` and failure to diagnostics. Its MixListener receives `{:modules_compiled, info}` with `changed`/`removed` only for a different OS process; it explicitly ignores same-process compiles and stores the external diff for later purge, not for LiveView notification. The host has no `Phoenix.CodeReloader` plug, `reloadable_compilers`, `listeners: [Phoenix.CodeReloader]`, or `phoenix_live_reload` dependency. [VERIFIED: `deps/phoenix/lib/phoenix/code_reloader.ex:11-63`; `deps/phoenix/lib/phoenix/code_reloader/server.ex:114-165,379-423,460-497`; `deps/phoenix/lib/phoenix/code_reloader/mix_listener.ex:18-59`; `hosts/operator/lib/operator_host.ex:160-189`; `hosts/operator/config/config.exs:3-24`; `hosts/operator/mix.exs:41-52`]

There is no current `:fablebook` Mix compiler or compile-time Story ownership validator. The ownership check presently lives in runtime Catalog code. Phoenix's reloader runs only compiler names configured in endpoint `:reloadable_compilers` that are also in project `:compilers`, in the configured reloadable-compilers order. If planning adds `:fablebook`, list it in both locations after `:elixir` and make the compiler perform the ownership validation before Catalog construction; it cannot run “after” the current runtime Catalog check because that check occurs when the Catalog is built. A **required runtime tracer (not run here)** must record actual compiler task order/results, changed/removed Story modules, and the signal received by an already-connected LiveView across changed, unchanged, and failed recompiles. Static source and public `:ok` are not proof that D-04 works. [VERIFIED: `deps/phoenix/lib/phoenix/code_reloader.ex:11-45`; `deps/phoenix/lib/phoenix/code_reloader/server.ex:379-403,460-477`; `lib/fablebook/catalog.ex:66-95`; `mix.exs:7-18`; `hosts/operator/mix.exs:4-16`]

## Don't Hand-Roll

| Problem | Don’t Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Phoenix attr/slot reflection | Multiple direct readers of `__components__/0` | One `ComponentInfo` adapter with contract/fault tests | The metadata API is undocumented and needs a safe compatibility seam. |
| Catalog freshness | ETS, `:persistent_term`, watcher, or global process | Pure Catalog rebuild on the existing reload path | Explicit phase constraint; avoids global state and extra dependency. |
| Scenario resolution | Request-derived atoms, module names, or source evaluation | Exact string matching to precompiled references | Keeps route handling bounded and prevents atom/eval risks. |
| Telemetry consumption | Attach handlers inside Fablebook | Emit-only events and documented LiveDashboard recipe | ADR 0016 forbids library-installed handlers. |
| Unstoried examples | Invented sample values or rendered fake Scenarios | Only declared attr candidates, otherwise “Needs a story” | Maintains provenance and avoids misleading UI. |

## Common Pitfalls

- **Existing operator Book mistaken for general coverage:** it has one fixed Story and two Scenarios; expand the compiled model without rewriting the delivered fixture. [VERIFIED: `hosts/operator/storybook/operator_book.ex:1-18,24-56`]
- **Performance check misses the explicit ban:** current Catalog calls `Code.ensure_loaded?/1`; PERF-01 requires zero `Code` calls during Catalog build, in addition to the 5,000-entry time/ratio bounds. [VERIFIED: `lib/fablebook/catalog.ex:27-33,89-95`; `docs/adr/0015-performance-gates.md:8-14`]
- **Group added to route identity:** render headings around existing Scenario links; moving a Scenario between groups must not alter identity or URL. [VERIFIED: phase context D-02; `.planning/REQUIREMENTS.md:22`]
- **Reload assumed from route rebuild:** the checked-in host has no active reloader plug/listener, and route-param rebuilds do not refresh an already-connected LiveView. Preserve D-04 as unproven until the required runtime trace records the trigger and refresh. [VERIFIED: `hosts/operator/lib/operator_host.ex:160-189`, `hosts/operator/config/config.exs:3-24`, `lib/fablebook/book_live.ex:241-323`; `deps/phoenix/lib/phoenix/code_reloader/server.ex:154-165,379-423`]
- **Old visual evidence treated as current:** Phase 8 browser evidence is historical; Phase 9 explicitly records browser `not-run`. Obtain fresh browser evidence only if this phase changes nav/presentation. [VERIFIED: `08-VERIFICATION.md:1-5`; `09-VERIFICATION.md:35-40,49-51`; phase context D-06.]

## Delivered Behavior Baseline

- **Phase 8, v0.7:** merged PR 106, reviewed head `4f664823...`, CI receipt recorded. Verification passed 46/46. The host opens the first Scenario beside a persistent Book/Journey/Scenario sidebar; Journey overview, stable direct links, breadcrumbs, sibling links, selected bookmark, same-origin Canvas, visible failure guidance, and production exclusion are existing behavior. [VERIFIED: `.planning/references/PHASE-DELIVERIES.json:75-83`; archived Phase 8 `08-VERIFICATION.md:1-5,97-100`; `hosts/operator/test/operator_host_test.exs:91-114,418-485`]
- **Phase 9, v0.8:** merged PR 110, reviewed head `d7968d5...`, CI receipt recorded. Verification passed 8/8. The fixed bundle keeps its exact selector, deterministic Markdown/JSON and golden, shared Canvas renderer, redaction, containment, and dev/test-only boundary; browser evidence remains `not-run`. [VERIFIED: `.planning/references/PHASE-DELIVERIES.json:85-93`; archived Phase 9 `09-VERIFICATION.md:35-40,48-66`; `hosts/operator/test/bundle_test.exs:79-116,390-467`]

## Validation Architecture

ExUnit and the existing Mix/host CI are already configured. No dedicated phase-10 Story/Catalog/ComponentInfo tests are present in the inspected test inventory; add contract tests for compile errors, stable IDs/routes/groups, Unstoried attr precedence, reload add/delete, telemetry parity/privacy, reflection fallback, and performance. Keep regression assertions in the existing operator host/bundle suites. [VERIFIED: `.github/workflows/ci.yml:22-87`; `hosts/operator/test/operator_host_test.exs`, `hosts/operator/test/bundle_test.exs`; test file inventory]

The floor host tests do not need Bandit or a listener. With `FABLEBOOK_FLOOR=1`, the host selects its floor lock/build path, excludes Bandit from test dependencies, and disables endpoint serving. However, the installed `Phoenix.LiveViewTest.live/2` path is unavailable under current locks: its DOM helper calls `Code.ensure_loaded?(LazyHTML)` and raises unless LazyHTML is present; the installed source explicitly suggests `{:lazy_html, ">= 0.1.0", only: :test}`, while both lockfiles list LazyHTML only as an optional LiveView dependency and neither has a LazyHTML package row. Do not plan to use `LiveViewTest` or add this dependency for the floor lane. [VERIFIED: `_build/operator_host/floor/deps/phoenix_live_view/lib/phoenix_live_view/test/dom.ex:11-21`; `mix.floor.lock:18`; `mix.lock:18`; `hosts/operator/mix.exs:4-16,24-27,41-51`]

An installed no-listener connected-channel seam is available in source: `Phoenix.ChannelTest.connect/3` calls the socket handler's connect callback with supplied connect info, and `subscribe_and_join/4` starts the selected channel in a test process; `Phoenix.LiveView.Socket` maps `"lv:*"` to `Phoenix.LiveView.Channel`, whose join expects signed `"session"` and `"static"` tokens. This supports a proposed ConnTest static request plus ChannelTest LiveView-channel contract without Bandit/listener or DOM parsing. The end-to-end helper was not executed in research; plan it only for channel mount/message/rebuild assertions, and retain a source/runtime verification step before relying on token extraction or patch semantics. It does not replace browser evidence. [VERIFIED: `deps/phoenix/lib/phoenix/test/channel_test.ex:305-352,391-410`; `deps/phoenix_live_view/lib/phoenix_live_view/socket.ex:106-112`; `deps/phoenix_live_view/lib/phoenix_live_view/channel.ex:1173-1178`]

Use the core/dev Bandit host for real-browser review; that review does not belong in the floor lane. Existing host tests import ConnTest only and do not exercise a connected LiveView. [VERIFIED: `hosts/operator/config/config.exs:6-23`; `hosts/operator/test/operator_host_test.exs:1-6`; `.github/workflows/ci.yml:53-87`]

### Owner decision update — 2026-12-01

The owner later authorized a test-only LazyHTML dependency for the operator host so Plan 10-01 can use the documented `Phoenix.LiveViewTest` client. This supersedes only the prohibition in the preceding floor-client paragraph; it does not change the root dependency constraints or locks. The operator core and floor locks are host-scoped, with a new `hosts/operator/mix.floor.lock` selected only under `FABLEBOOK_FLOOR=1`. Keep the root floor evidence lock unchanged. See [ADR 0028](../../../docs/adr/0028-operator-liveview-test-client.md) and the [Plan 10-01 dependency decision](10-01-DEPENDENCY-DECISION.md). Both host lanes must compile the package and pass the connected reload tracer before downstream work proceeds. The exact commands in the preceding table describe the baseline before this decision: operator host commands now use the host-specific core/floor locks, while root project commands continue to use the root locks.

### Existing Validation Commands (not run during research)

| Boundary | Exact existing command | Coverage/use |
|-----------|------------------------|--------------|
| Operator host + bundle | `env MIX_ENV=test mix test test/bundle_test.exs test/operator_host_test.exs --warnings-as-errors` | Run from `hosts/operator`; existing core and floor CI jobs use it. |
| Production boundary | `bin/verify_operator_host_prod` | Confirms Storybook/mount exclusion and negative control. |
| Core project CI | `mix ci` | Existing alias runs format, dependency, compile, Credo, xref, docs, and tests. |

These commands are quoted from `.github/workflows/ci.yml:43-52,74-87` and `mix.exs:55-65`. The host selects `mix.floor.lock` and a separate floor dependency directory when `FABLEBOOK_FLOOR=1`; the checked-out floor sources are Phoenix 1.8.17 and LiveView 1.2.9, while core sources are Phoenix 1.8.17 and LiveView 1.2.14. The workflow's `mix deps.get --check-locked` step is the lock integrity check; source versions can also be inspected at the selected lane's deps path. Core/floor CI does not show a ComponentInfo LiveView-canary contract; COMPAT-01 needs a bounded canary lane without changing product lock pins. Fresh local browser review is a phase gate if nav/presentation changes. [VERIFIED: `hosts/operator/mix.exs:5-16,24-27`; `mix.floor.lock:16,18`; `mix.lock:16,18`; `_build/operator_host/floor/deps/phoenix/mix.exs:11`, `_build/operator_host/floor/deps/phoenix_live_view/mix.exs:4`; `_build/operator_host/core/deps/phoenix_live_view/mix.exs:4`; `.github/workflows/ci.yml:22-87`]

## Security Domain

Security enforcement is enabled at ASVS level 1. Applicable current OWASP ASVS 5 categories: V2 Validation and Business Logic for declaration/route validation; V3 Web Frontend Security for escaped content and existing host headers/CSRF; V8 Authorization for the dev-only mount boundary. No new authentication, session, cryptography, or API surface is in scope. [VERIFIED: `.planning/config.json` (`security_enforcement: true`, `security_asvs_level: 1`); CITED: [OWASP ASVS](https://github.com/OWASP/ASVS), [V2](https://github.com/OWASP/ASVS/blob/master/5.0/en/0x11-V2-Validation-and-Business-Logic.md), [V3](https://github.com/OWASP/ASVS/blob/master/5.0/en/0x12-V3-Web-Frontend-Security.md), [V8](https://github.com/OWASP/ASVS/blob/master/5.0/en/0x17-V8-Authorization.md)]

| Pattern | STRIDE | Standard mitigation |
|---------|--------|---------------------|
| Route string becoming module/function/atom | Elevation of privilege / DoS | Exact lookup against compiled refs; no input-derived atoms or evaluation. |
| Authored text or slot data rendered as markup | Tampering | Preserve HEEx escaping; only captured HEEx functions are rich slots. |
| PII-like Story data copied into telemetry | Information disclosure | Whitelist IDs/counts/enums; attach no handlers; never forward values. |
| Dev Book mount reachable in production | Elevation of privilege | Keep compile-time route guard and production exclusion checks. |

## Environment Availability

| Dependency | Required by | Available | Version | Fallback |
|------------|-------------|-----------|---------|----------|
| Elixir / Mix | Core and host implementation | ✓ | Elixir/Mix 1.20.4, OTP 29 | — |
| Phoenix / LiveView | Existing app deps | ✓ via lockfiles | Phoenix 1.8.17; LiveView 1.2.14 latest lock / 1.2.9 floor lock | — |
| Bandit | Core/dev local browser host | Declared only for core/dev; excluded from floor/test | 1.15.0 | Use ConnTest + Phoenix.ChannelTest for floor channel tests; browser review remains core/dev. |

Versions were read from local runtime, selected lockfiles, and the installed core/floor dependency trees. No external service, new package, or app startup is required for the plan. [VERIFIED: runtime version probe; `mix.lock:16,18`; `mix.floor.lock:16,18`; `hosts/operator/mix.exs:41-51`]

## Findings and Remaining Decisions

| Finding | Established evidence | Planning consequence |
|---|---|---|
| Reload signal | Phoenix 1.8.17 returns the same public `:ok` for changed and no-op compiles; failures return diagnostics. The MixListener ignores same-process compile diffs, and the checked-in operator host has no CodeReloader plug, reloadable compiler, or Mix listener. No `:fablebook` compiler exists in the host project, so no custom compiler is currently called before/after Story ownership validation. [VERIFIED: `deps/phoenix/lib/phoenix/code_reloader.ex:54-57`; `deps/phoenix/lib/phoenix/code_reloader/server.ex:154-165,379-403,460-497`; `deps/phoenix/lib/phoenix/code_reloader/mix_listener.ex:18-59`; `hosts/operator/lib/operator_host.ex:160-189`; `hosts/operator/config/config.exs:3-24`; `hosts/operator/mix.exs:4-16,41-52`] | D-04 is not supported by the current host as checked in. Keep the Plan 01 changed/unchanged/failed reload tracer as a required gate. Do not claim successful in-session refresh unless it observes compiler invocation/order, module diff, and notification to an already-connected LiveView. If a custom compiler is proposed, it must be listed both in project compilers and endpoint reloadable compilers; Phoenix filters the latter through the former and runs in configured order. [VERIFIED: `deps/phoenix/lib/phoenix/code_reloader/server.ex:379-403`] |
| Manual-controls fallback | The approved context distinguishes normal Unstoried rows from the failure-only fallback and specifies explicit Book-owned controls, transient preview, and a stop if isolation fails. The approved UI contract adds exact behavior and copy. [VERIFIED: `.planning/phases/10-story-model-and-catalog/10-CONTEXT.md:31`; `.planning/phases/10-story-model-and-catalog/10-UI-SPEC.md:117-118`; `docs/adr/0008-catalog-discovery-and-ids.md:21`] | Implement the bounded distinction already approved: no controls on successful Unstoried entries; inline controls only for the affected failed reflection with a Book-declared fallback; do not persist, route, or emit preview input. Preserve the stop if the failure-only boundary cannot be isolated. |
| Canary lane | Current workflow documents core/latest and floor jobs; it has no ComponentInfo LiveView-canary contract. Existing locks establish Phoenix 1.8.17 with LiveView 1.2.14 (core) and 1.2.9 (floor). [VERIFIED: `.github/workflows/ci.yml:22-87`; `mix.lock:16,18`; `mix.floor.lock:16,18`] | COMPAT-01 still requires canary evidence. Recommendation: isolate any canary dependency selection in a bounded validation lane and keep product lock pins unchanged. The lane mechanism is not established in current source. [ASSUMED: isolated canary lane is feasible without changing product pins] |
| IDs and stable URLs | Current Catalog IDs use the Story module's last segment and Scenario function name; Phase 10 requires namespace plus function. Existing operator routes have a stable asserted route shape. [VERIFIED: `lib/fablebook/catalog.ex:112-118,137-153`; `.planning/REQUIREMENTS.md:22`; `hosts/operator/README.md:63-76`] | Store canonical compiled `{module, function}` identity separately from the stable route token. Resolve legacy route tokens to that pair and test the mapping. Do not put group names in either value. This is the minimal preservation recommendation. |

## Four Open Questions: Resolution and Remaining Gates

1. **Existing reload event:** No configured host reload path or same-process changed-module signal was found. Public `:ok` is ambiguous between changed and no-op; the MixListener's changed/removed diff is limited to external OS-process compilation and is not a LiveView broadcast. The exact behavior of any future runtime notification remains a Plan 01 tracer gate.
2. **Manual controls:** Resolved in approved context and UI spec. The normal Unstoried state is read-only; the separate failure-only fallback is explicit, Book-owned and transient. Stop if implementation cannot isolate that state without expanding it into a general editor.
3. **Canary contract:** Current CI/locks only prove core/latest and floor, not canary. Preserve pins and require a bounded canary evidence lane before claiming COMPAT-01; lane implementation remains a recommendation.
4. **Qualified identity vs route:** Use full module/function identity as the canonical key, with the existing operator route retained as a mapped public alias. Validate route/identity mapping and group movement independently.

Page/citation boundary is recorded above: Page entry has no subject; multiple Jobs are allowed, but source syntax is not specified. Validate each supplied citation member's shape and do not perform canon existence checks in this phase.

## Sources

### Primary

- `.planning/REQUIREMENTS.md:15-49` — Phase requirements, limits and exclusions.
- `.planning/phases/10-story-model-and-catalog/10-CONTEXT.md` — locked decisions and implementation discretion.
- `lib/fablebook/story.ex:10-55`, `lib/fablebook/catalog.ex:24-173`, `lib/fablebook/book_live.ex:241-257` — current declaration, Catalog, and refresh code.
- `docs/adr/0002-scenarios-are-plain-functions.md`, `0004-no-eval-no-new-atoms.md`, `0008-catalog-discovery-and-ids.md`, `0015-performance-gates.md`, `0016-telemetry-and-errors.md`, `0023-vocabulary-scenario-and-tiers.md` — accepted contracts.
- Archived Phase 8 `08-VERIFICATION.md` and Phase 9 `09-VERIFICATION.md`; `.planning/references/PHASE-DELIVERIES.json` — delivered behavior and receipts.
- `.github/workflows/ci.yml`, `mix.exs`, `mix.lock`, `mix.floor.lock` — validation commands and support pins.

### Official Documentation

- [Phoenix.Component](https://phoenix-live-view.hexdocs.pm/Phoenix.Component.html) — attr and slot declaration options.
- [OWASP ASVS 5.0](https://github.com/OWASP/ASVS) — security verification categories.

## Metadata

**Confidence breakdown:** Standard stack HIGH (source and locks); architecture MEDIUM (current integration points are clear, reload path is not); pitfalls MEDIUM (requirements/ADRs establish risks, canary/fallback semantics remain unresolved).  
**Research date:** 2026-12-01  
**Valid until:** 2027-01-01

# Phase 11: Render Seam, Rules and Generated Tests - Research

**Researched:** 2026-12-03
**Domain:** Elixir, Phoenix LiveView rendering, generated ExUnit coverage, rule evaluation, deterministic JSON projections
**Confidence:** HIGH for repository contracts and architecture; MEDIUM for official Phoenix test API guidance

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

### Shared detached rendering
- **D-01 (locked):** Preserve the renderer's public result contract and Scenario identity while supporting detached rendering for both arity-0 attrs/slots data and arity-1 HEEx Scenarios. Keep the host Canvas layout and render-mode metadata. Socket-dependent or unsupported subjects return the existing typed error and remain an explicit evidence gap. Nuisance request metadata may not change comparable content digests; meaningful authored values must.

### Generated tests and mounted fixture
- **D-02 (locked):** Generate one discoverable ExUnit test for every authored Scenario in the resolved compiled Book without per-Scenario test code. A test-only citation source must exercise real resolution, and absent situation, invalid declared input/slot, and broken fixture citation must fail at their earliest checked boundary.
- **D-03 (locked):** Expose `mount_scenario/2` as a separate isolated LiveView mount helper. Exercise both Scenario forms against a small independent Phoenix function component and endpoint fixture.

### Strict rules and Waivers
- **D-04 (locked):** Use stable rule IDs for required situation, declared component inputs, authoritative-fixture citation resolution, and visible placeholder copy. Rule errors are strict by default; Draft produces warnings for eligible rule errors; a Waiver is visible, counted, reasoned, and scoped to one named rule and Story or Scenario. There is no global bypass. Crashes, missing evidence, and unsupported rendering never pass. The valid fixture has zero Waivers.

### Deterministic local Manifest and continuity
- **D-05 (locked):** Project the compiled Catalog to the ADR 0009 `index.json` and `components.json` shapes with stable identities, render mode or evidence type, and relative source provenance. Output is byte-stable under repeated and permuted inputs, and drift checking rejects stale committed output. Keep the Manifest local to development/test with no general route or API.
- **D-06 (locked):** Preserve the Dispatcher Screen's own URL and its two selectable Scenarios. Keep the five-step recovery Journey's two rendered states and three unauthored gaps explicit. Match the fixed failed-shipment Bundle to the Manifest/generated test by Scenario ID and source provenance, comparing content after existing sanitization; browser-only Bundle evidence remains `not-run`. A focused browser pass checks the inner Canvas; production exclusion and required CI remain gates.

### the agent's Discretion
- Select code modules, internal structs, serializer boundaries, test generation mechanics, and exact local fixture file layout that satisfy D-01–D-06 and the referenced ADRs.
- Choose a Waiver representation only if it explicitly stores the stable rule ID, Story/Scenario target, and written reason; demonstrate that an unrelated rule or target cannot suppress the result.
- Use the smallest useful normalization allowlist for request-only nonce, CSRF, generated-ID, and timestamp differences. Preserve authored IDs, references, dates, and meaningful values.
- Keep plan tasks within existing file-count and time limits; no new dependency or dependency-pin change.

### Deferred Ideas (OUT OF SCOPE)
- General ADR 0024 rule inventory, canon-wide citation enforcement, Waiver budgets/expiry, and broad coverage reporting.
- General Journey authoring, interaction checks, visual baselines, adopter dogfood/migration, additional Books, and full Manifest routes or agent entry points.
- Full static-controller behavior, detached LiveComponent/LiveView rendering, broad Canvas fidelity, production Canon, production endpoints, release, tag publication and deployment.
- Guard aggregate closure, candidate selection, Walking Skeleton work, R9 consumption, SEC-01/SEC-04 changes, or retrying local `act`.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| RENDER-01 | Reuse one Scenario identity and presentation path inside/outside LiveView; preserve Canvas layout and render metadata; stable comparable digests that omit only request noise; typed unsupported result and evidence gap. [VERIFIED: `.planning/REQUIREMENTS.md:13`] Exact requirement says: “Detached rendering supports both arity-0 attrs/slots data and arity-1 HEEx Scenarios outside LiveView” and “Request-only nonce, CSRF, generated-ID and timestamp changes leave comparable content digests stable”. | `Fablebook.Render`, `Fablebook.Render.Slots`, `Fablebook.BookLive`; ADRs 0003 and 0022. |
| TEST-01 | Generate a discoverable ExUnit case per Scenario from the resolved compiled Book and fail for missing situation, invalid input/slot, or broken fixture citation. [VERIFIED: `.planning/REQUIREMENTS.md:17`] Exact acceptance includes: “one discoverable ExUnit test per authored Scenario” and “A test-only citation source exercises actual citation resolution.” | ADR 0014; compiled catalog declarations and `hosts/operator/test/bundle_test.exs` fixture style. |
| TEST-02 | Provide separate `mount_scenario/2` through isolated LiveView mounting and independently exercise both Scenario forms with a Phoenix component and endpoint fixture. [VERIFIED: `.planning/REQUIREMENTS.md:18`] Exact acceptance names “Phoenix LiveView's isolated mounting path.” | ADR 0014, ADR 0028, current host `live_isolated` tests, official LiveViewTest docs. |
| RULE-01 | Implement bounded stable-ID rules, strict errors, Draft warnings and visible/countable targeted Waivers; never turn crashes, unsupported render or absent evidence into pass. [VERIFIED: `.planning/REQUIREMENTS.md:22`] Exact acceptance: “No global bypass exists, and crashes, unsupported rendering or missing evidence cannot produce a pass.” | ADR 0024 and locked D-04; rule results need explicit evidence state separate from severity. |
| MANIFEST-01 | Project compiled Catalog into ADR 0009's two local Manifest files with deterministic order, identity and source paths; detect stale output without adding a route/API. [VERIFIED: `.planning/REQUIREMENTS.md:26`] Exact acceptance names “`index.json` and `components.json`” and “byte-identical files”. | ADRs 0009 and 0004; built-in JSON and deterministic sort/encoding tests. |
| REG-01 | Keep Dispatcher Screen/URL and two scenarios; retain Journey's authored states/gaps and fixed Bundle identity/provenance; verify inner Canvas and production exclusion plus required lanes. [VERIFIED: `.planning/REQUIREMENTS.md:27`] Exact counts: “five-step recovery Journey”, “two rendered states and three unauthored steps”, Bundle browser evidence “`not-run`”. | Existing Operator UI and Bundle integration tests; ADRs 0003, 0010, 0027. |
</phase_requirements>

## Summary

The implementation should turn the current partial, operator-specific render path into a shared internal seam while retaining `Fablebook.Render.render/3`'s public return shape and the existing Canvas host pipeline. The central implementation risk is that `BookLive` currently invokes Scenario functions and dispatches render behavior itself: the current detached `Render` module only renders the operator content map, while the generic function-component branch resides in the LiveView caller. The plan should consolidate reusable rendering and evidence/digest behavior at a pure boundary, leave routing/layout in the host Canvas, and represent unsupported subjects as typed non-passing evidence. [VERIFIED: `lib/fablebook/render.ex:20-36`; `lib/fablebook/book_live.ex:832-854,937-979`]

Build the proof around one resolved compiled Book and an independently authored Phoenix endpoint/component fixture. Generate ExUnit cases by enumerating that resolved catalog rather than creating test modules or code per Scenario. Keep rule evaluation and Manifest serialization as separate consumers of the same Scenario/Catalog identities. Regression checks should bind the failed-shipment Bundle, Manifest entry and generated case by Scenario ID and relative source provenance; compare content only after the established Bundle sanitization. [VERIFIED: `.planning/phases/11-render-seam-rules-and-generated-tests/11-CONTEXT.md:20-35`; `hosts/operator/test/bundle_test.exs:79-117,153-175`]

**Primary recommendation:** Implement pure internal projection/evaluation helpers around the compiled `Catalog`, reuse one render seam from Canvas, generated tests and Bundle, then add independent fixture coverage and integrate the fixed Dispatcher regressions last. Keep the scoped product work within the existing dependency set and five-plan/about-three-day delivery limit. [VERIFIED: `docs/adr/0021-delivery-rules.md:17-31`; `.planning/REQUIREMENTS.md:38-41`]

**Research refresh after context update:** The current `11-CONTEXT.md` explicitly includes ADR 0028. That ADR governs the host test harness: `lazy_html` stays test-only under `hosts/operator`, the host selects its own core or floor lock, and both locked host toolchains must exercise the LiveView test client before it is relied on. The Phase 11 no-dependency decision means plans should use this already-established host boundary and leave root library locks and runtime dependencies untouched. [VERIFIED: `11-CONTEXT.md:58-60`; `docs/adr/0028-operator-liveview-test-client.md:7-17`; `hosts/operator/mix.exs:5,26-30,49-60`]

The official LiveView 1.2.9 reference defines `live_isolated/3` as “Spawns a connected LiveView process mounted in isolation as the sole rendered element.” That fits the separate helper contract for a non-routable Scenario; it does not replace the real host Canvas regression. The same dependency boundary is exercised with the floor-pinned client, while the host's core lock can use its newer pinned LiveView. [CITED: https://phoenix-live-view.hexdocs.pm/1.2.9/Phoenix.LiveViewTest.html; VERIFIED: `hosts/operator/mix.floor.lock:22`; `hosts/operator/mix.lock:13`; `docs/adr/0028-operator-liveview-test-client.md:13-17`]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Detached Scenario rendering and comparable digest | API / Backend | Browser / Client | Pure Elixir modules transform compiled Scenario data into safe rendered output; browser is only a focused end-to-end check. |
| Host Canvas layout and render-mode display | Frontend Server (SSR) | Browser / Client | `BookLive` and the host router own the LiveView route/layout; the iframe keeps host CSS/JS and root-layout fidelity. |
| Generated ExUnit cases and isolated mounting | API / Backend | — | The resolved Catalog and test-only helper own test enumeration/mounting; Phoenix.ConnTest provides the fixture endpoint boundary. |
| Strict rules, Draft severity and Waivers | API / Backend | — | Evaluation is deterministic policy over compiled declarations and authoritative fixture sources; no browser or persistent service is needed. |
| Local Manifest projection and drift check | API / Backend | Filesystem | Pure serialization produces local committed artifacts; file comparison is a test/dev task. |
| Dispatcher / Journey / Bundle continuity | Frontend Server (SSR) | API / Backend | Existing host UI and Bundle consumer remain the product regression surface; shared identity/provenance originate from the compiled Catalog. |

## Project Constraints (from AGENTS.md)

- Read and follow `CLAUDE.md`; its vocabulary and precedence apply. Never call a Scenario a “variant” or “variation”; do not call the Canvas a “sandbox”. [VERIFIED: `AGENTS.md:1-3`; `docs/adr/0023-vocabulary-scenario-and-tiers.md:7-16`]
- No runtime eval or atoms created from input. Do not round-trip Scenario slots through HEEx strings; preserve the safe data/compiled-function boundary. [VERIFIED: `docs/adr/0004-no-eval-no-new-atoms.md:14-25`; `docs/adr/0002-scenarios-are-plain-functions.md:10-26`]
- No new dependency or pin change in this phase. Keep Fablebook's root dependency closure and the dedicated host locks unchanged. [VERIFIED: `.planning/REQUIREMENTS.md:38-41`; `mix.exs:42-53`; `hosts/operator/mix.exs:49-60`]
- Keep fixture/test code out of production: host stories are compiled in dev/test; production checks must still show no route or Story leakage. [VERIFIED: `hosts/operator/mix.exs:32-44`; `docs/adr/0027-operator-host-development-adapter.md:13-28`]
- A contract test cannot be changed in the same PR as implementation it guards. Use a test-first/new-guard shape or separate plan/PR boundaries consistent with ADR 0021. [VERIFIED: `docs/adr/0021-delivery-rules.md:20-31`]
- Maximum five plans per phase and about three working days; split if the scoped tests and delivery gates exceed this bound. Every phase ends in merged green PR; existing visual baseline, security and CI gates remain. [VERIFIED: `docs/adr/0021-delivery-rules.md:17-31`]
- Before lifecycle mutations, run `bin/planning_health --stage plan --phase 11` and later the corresponding execute/verify/ship stages. Treat `STATE.md` and `ROADMAP.md` as canonical; do not hand-edit generated `state.json`. [VERIFIED: `AGENTS.md:25-35`; `.planning/references/PLANNING-LIFECYCLE.md:20-43`]
- Preserve all existing safety stops: the guard aggregate remains open, Walking Skeleton blocked, candidate null, guard implementation unauthorized, R9 denied/unconsumed, SEC-01/SEC-04 Pending and local `act` no-retry stop. [VERIFIED: `.planning/STATE.md:57-62`; `.planning/phases/11-render-seam-rules-and-generated-tests/11-CONTEXT.md:81-84`]
- Preserve the current host Canvas layout and fixed Bundle behavior. Do not add production routes/APIs, deploy, publish, change scope to broad Journey authoring or visual-baseline acceptance. [VERIFIED: `.planning/REQUIREMENTS.md:26-41`; `docs/adr/0003-iframe-canvas-through-host-pipeline.md:14-25`]

Project skill discovery found no repo-local `.agents/skills/` or `.codex/skills/` directories. The GSD skill manifest found installed global skills; none is required to establish implementation patterns beyond the mandatory GSD research workflow. [VERIFIED: `gsd-tools skill-manifest` output and filesystem discovery in this session]

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Elixir | root lane 1.20.4 / OTP 29.1.2; floor 1.18.5 / OTP 27.3.4.9 | Core implementation, tests, stdlib JSON | Both locked lanes must keep running; no upgrade belongs in this scope. Exact source quotes: `.tool-versions` says `elixir 1.20.4-otp-29` and `erlang 29.1.2`; `.tool-versions.floor` says `elixir 1.18.5-otp-27` and `erlang 27.3.4.9`. [VERIFIED: `.tool-versions:1-2`; `.tool-versions.floor:1-2`] |
| Phoenix | core and floor 1.8.17 | Independent endpoint and host route fixture | Existing dependency and host pipeline. Exact lock quote: `"phoenix": {:hex, :phoenix, "1.8.17"`. [VERIFIED: `hosts/operator/mix.lock:11`; `hosts/operator/mix.floor.lock:20`] |
| Phoenix LiveView | core 1.2.14; floor 1.2.9 | HEEx function components, LiveViewTest and isolated mount | Existing pinned lane; D-03 requires the public isolated mounting API. Exact lock quotes: `"phoenix_live_view": {:hex, :phoenix_live_view, "1.2.14"` and `"phoenix_live_view": {:hex, :phoenix_live_view, "1.2.9"`. [VERIFIED: `hosts/operator/mix.lock:13`; `hosts/operator/mix.floor.lock:22`; CITED: https://phoenix-live-view.hexdocs.pm/1.2.9/Phoenix.LiveViewTest.html] |
| ExUnit / Mix | shipped with Elixir | Generated scenario checks and standard test commands | Already used throughout both host and library tests; no extra test runner is needed. [VERIFIED: `docs/adr/0014-testing-strategy.md:10-26`; `mix.exs:55-66`] |
| stdlib `JSON` | shipped with floor Elixir | Deterministic Manifest JSON | ADR 0009 explicitly requires stdlib JSON and recursively sorted keys; do not add Jason or a JSON dependency. [VERIFIED: `docs/adr/0009-manifest-no-mcp-no-plugin-api.md:9-17`; `docs/adr/0007-version-floors.md:8-17`] |
| Phoenix.ConnTest / Phoenix.LiveViewTest | locked Phoenix versions | Small independent endpoint fixture and `live_isolated` test | Existing Operator tests already exercise isolated mounts; official 1.2.9 docs describe the isolated mount as a connected view rendered alone. [VERIFIED: `hosts/operator/test/catalog_ui_test.exs:528-532`; CITED: https://phoenix-live-view.hexdocs.pm/1.2.9/Phoenix.LiveViewTest.html] |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `lazy_html` | Core and floor host lock 0.1.16 | Host DOM parsing for LiveView test client | Keep the existing operator-only test dependency; the host declaration is `{:lazy_html, "~> 0.1.0", only: :test}`. Do not add it to Fablebook runtime or root locks. Exact lock quote: `"lazy_html": {:hex, :lazy_html, "0.1.16"`. [VERIFIED: `hosts/operator/mix.exs:49-60`; `hosts/operator/mix.lock:8`; `hosts/operator/mix.floor.lock:13`; `docs/adr/0028-operator-liveview-test-client.md:13-17`] |
| Existing browser test lane | existing pinned CI setup | Verify the real inner Canvas and Dispatcher selection | Keep this as a narrow smoke check; it does not turn browser-only Bundle evidence into a pass. [VERIFIED: `.planning/research/2026-12-03-render-seam-successor.md:30-34`; `.planning/REQUIREMENTS.md:27`] |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| One internal Elixir render seam | Separate render implementations in `BookLive`, test generator and Bundle | Rejected by D-01: separate paths can diverge on Scenario identity, slots, digest normalization and unsupported outcomes. |
| stdlib JSON with canonical key ordering | Add Jason or another serializer | Out of scope and conflicts with ADR 0009 / ADR 0018. |
| `live_isolated` for the selected non-routable helper | Mount the Dispatcher application for helper validation | Would prove app-specific routing/layout, not the selected helper contract. Keep the actual Canvas browser regression as a separate check. |
| Local committed Manifest output | Public Manifest route or API | Explicitly excluded; only local developer/test generation and drift checking are in scope. |

**Installation:** none. The phase has no package installation or dependency/pin changes. This research therefore has no package legitimacy audit to run. [VERIFIED: `.planning/REQUIREMENTS.md:38-41`; `11-CONTEXT.md:31-35`]

## Architecture Patterns

### System Architecture Diagram

```mermaid
flowchart LR
  B[Compiled Book and Stories] --> C[Resolved Catalog]
  C -->|Scenario ID + subject + data| R[Shared render seam]
  R -->|Rendered fragment + render metadata + typed gaps| H[Host Canvas LiveView]
  H --> I[Host pipeline and root layout in iframe]
  C --> G[Generated ExUnit cases]
  G --> R
  G --> M[mount_scenario/2 via live_isolated]
  C --> Q[Strict rules and scoped Waivers]
  R --> Q
  C --> J[Local Manifest projection]
  J --> K[index.json + components.json]
  R --> U[Fixed Bundle consumer]
  K --> U
  I --> V[Focused inner-Canvas browser check]
```

### Recommended Project Structure

Keep implementation within current `lib/fablebook/`, `test/`, and `hosts/operator/{storybook,test}/` unless inspection demonstrates a clean existing module boundary. Suggested ownership, subject to the planner's file cap:

```text
lib/fablebook/
├── render.ex                 # public render boundary; keep result contract
├── render/slots.ex           # arity-0 assigns and slot normalization
├── testing.ex                # scenario test generation and isolated mounting
├── rules.ex                  # bounded registry and evaluation results
└── manifest.ex               # pure projections/serialization/drift check
test/fablebook/               # seam, generator, rules and manifest tests
hosts/operator/storybook/     # independent fixture component/Book/Story
hosts/operator/test/          # fixture integration and continuity checks
```

This is a planning sketch, not an assertion that these files already exist. Keep new implementation modules internal (`@moduledoc false`) unless an already approved API explicitly exposes them.

### Pattern 1: Share the render path but preserve the caller contract

**What:** Have the Canvas and non-LiveView consumers call the same pure subject dispatch/fragment renderer, then attach caller-specific layout and evidence metadata outside the fragment. Keep public `render/3` result as success iodata or typed `Fablebook.Error`; compute comparable digest separately from the response structure.

**When to use:** Both Scenario forms, Bundle markup, generated tests and Canvas need comparable content; socket-dependent subjects cannot be rendered outside LiveView.

**Verified current contract:** source quotes are exact: “`@type purpose :: :canvas | :bundle`” and “`@spec render(map(), map(), purpose()) :: {:ok, iodata()} | {:error, Error.t()}`”. [VERIFIED: `lib/fablebook/render.ex:10-21`]

**Implementation notes:**
- Unify the current `BookLive` paths around a shared subject renderer without making `BookLive` own content rendering. Retain Canvas route, iframe and host root layout. [VERIFIED: `lib/fablebook/book_live.ex:937-979`; `docs/adr/0003-iframe-canvas-through-host-pipeline.md:14-25`]
- Keep slot normalization at its existing boundary. Current source says `@reserved_assigns [:__changed__, :__given__, :__slot__, :inner_block]` and builds a map only from `:attrs`/`:slots`; these are exact source values and show why generic input must be validated before calling a function component. [VERIFIED: `lib/fablebook/render/slots.ex:7-22`]
- Normalize only request-created values authorized in D-01. Test both sides: each nuisance field leaves comparable digest unchanged; authored ID, references, date and meaningful attr/content changes remain digest-visible. Do not blanket-strip `id`, `datetime`, or arbitrary attributes. [VERIFIED: `.planning/phases/11-render-seam-rules-and-generated-tests/11-CONTEXT.md:31-35`]
- Unsupported detached subject is an explicit typed outcome plus evidence gap, never a successful empty fragment. The present Canvas fallback currently returns `Error.new(:unsupported_subject, ...)`. [VERIFIED: `lib/fablebook/book_live.ex:976-979`; exact code value `:unsupported_subject`]

### Pattern 2: Generate tests from the resolved Catalog

**What:** Resolve a Book once, enumerate its compiled Scenario entries, and expose one discoverable ExUnit case per entry. Each case identifies its Scenario (for example in test name/context), validates its earliest declarative boundary, and calls the common render function. Use one fixed independent test fixture with a test-only citation source that resolves against records through the actual citation resolution function.

**When to use:** Product contracts must be checked across all compiled declarations without requiring users to author duplicate test code.

**Sources:** The existing Catalog explicitly models Scenario `id`, `function`, closed arity union `0 | 1`, `module`, `subject`, `tier`, `story_id`, `title`, `description`, and optional `group`. [VERIFIED: `lib/fablebook/catalog.ex:12-23`] Quoted source values: “`arity: 0 | 1`”; “`id: String.t()`”; “`module: module()`”. The official Phoenix docs define function components as functions receiving assigns and returning a Rendered struct from `~H`. [CITED: https://phoenix-live-view.hexdocs.pm/Phoenix.Component.html]

**Implementation notes:**
- Avoid one generated `.exs`/module per authored Scenario. Generated tests are test discovery/runtime data from a compiled Book; deterministic order by Scenario identity keeps failure reports stable.
- Keep the missing-situation, declared attr/slot and citation-negative fixtures separate enough to show each rejection happens at the earliest boundary.
- The new test-only citation source must use the production resolution path with a small authoritative record fixture. Missing records mean evidence missing; they cannot be treated as successful citation coverage.
- Keep the independent fixture separate from `OperatorHost.Book.DispatcherRecovery` to prevent an operator-only rendering implementation from passing.

### Pattern 3: Separate isolated mount from Canvas integration

**What:** `mount_scenario/2` should select and mount an individual Scenario through `Phoenix.LiveViewTest.live_isolated`, keeping it independently testable from Dispatcher routes. Add an endpoint and standalone component fixture that exercises both supported Scenario forms.

**Official behavior:** `live_isolated/3` spawns a connected LiveView mounted as the sole rendered element; it is for non-routable reusable views. Official docs still recommend routable LiveViews for live-navigation behavior. [CITED: https://phoenix-live-view.hexdocs.pm/1.2.12/Phoenix.LiveViewTest.html]

**Example:**

```elixir
{:ok, view, html} =
  conn
  |> Phoenix.ConnTest.build_conn()
  |> Phoenix.LiveViewTest.live_isolated(FixtureLive, session: session)
```

This call shape is an official API example; confirm imported helpers and local endpoint setup against existing host tests. It is not a proposal to mount the whole Dispatcher. [CITED: https://phoenix-live-view.hexdocs.pm/1.2.12/Phoenix.LiveViewTest.html]

### Pattern 4: Make rule policy a pure result, not a bypass switch

**What:** Store rule evaluation outcomes as explicit findings with stable rule identity, severity, target scope and evidence status. Apply Draft severity conversion only to eligible rule findings. Apply Waivers only after exact rule + Story/Scenario target match and require a written reason. Make counts and visible status derive from those same findings.

**When to use:** The same declared rule is checked under strict and Draft modes; narrowly scoped exemptions are reviewable and cannot suppress unrelated errors.

**Pitfall defense:** Missing citation source/evidence and renderer crash must be represented as missing/error and remain non-passing. Do not let generic warning conversion or Waiver matching accept those states. The only four initial rules are those locked in D-04: required situation, declared input, authoritative-fixture citation, visible placeholder copy. [VERIFIED: `.planning/phases/11-render-seam-rules-and-generated-tests/11-CONTEXT.md:24-25`]

### Pattern 5: Deterministic local Manifest projection

**What:** Project the already-resolved compiled Catalog to ADR 0009's two file shapes in a pure serializer. Sort all unordered collections and recursively sort object keys before encoding; include only stable IDs, relative source paths and the selected render/evidence metadata. Write in a local dev/test task and compare output bytes against committed expected output for drift.

**Current ADR contract:** `index.json` carries stories, scenarios, tier, state class, citations, tags, source `file:line`, and URL template; `components.json` carries component contracts, declaration-order attrs, slots, and `@doc`. ADR 0009 says use “stdlib `JSON` with recursively sorted keys and no timestamps or absolute paths.” [VERIFIED: `docs/adr/0009-manifest-no-mcp-no-plugin-api.md:9-17`]

**Pitfall defense:** Map iteration order is not a determinism contract. Test exact bytes after repeated runs and permuted inputs. Include a negative stale-artifact case. Do not add general route/API or broaden to MCP/plugin endpoints.

### Anti-Patterns to Avoid

- **Renderer logic duplicated in each consumer:** causes Canvas, test, and Bundle output to diverge. Route all presentational paths through one renderer.
- **Normalize by deleting broad attribute families:** authored IDs/references/dates can disappear or become semantically invisible. Normalize only explicitly request-generated names from D-01.
- **Treat “no fixture record” as “citation passed”:** empty evidence cannot prove correct citation resolution.
- **Let Draft/Waiver catch any thrown error:** only eligible rule errors are downgradeable; failures and absent evidence remain non-passing.
- **Rebuild test code per Scenario:** increases codegen and cleanup burden. Enumerate compiled declarations into ExUnit cases.
- **Use Map order as serializer stability:** explicitly sort each output collection and recursively sort encoded object keys.
- **Run LiveView mount in the Dispatcher for `mount_scenario/2`:** couples helper proof to operator-specific route/session. Isolate the helper, then test real Canvas separately.
- **Turn local Manifest into a route/API or change host layout:** exceeds approved scope and conflicts with ADRs 0003 and 0009.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Phoenix function-component and slot representation | HEEx text parser, custom slot wire format, or `eval` path | `Phoenix.Component` HEEx Rendered values and existing `Fablebook.Render.Slots` | LiveView owns safe template encoding; custom text conversion would reopen injection/escaping and slot semantics. |
| Isolated LiveView testing | Bespoke socket simulator or dispatcher-only workaround | `Phoenix.LiveViewTest.live_isolated/3` | Official supported API covers a connected, standalone LiveView mount. |
| Catalog identity or Scenario discovery | New parallel inventory assembled from filenames | `Fablebook.Catalog.build/1` and its resolved Story/Scenario records | Catalog is already the runtime source of compiled identities. |
| JSON parser/encoder | Add Jason or custom JSON grammar | Elixir stdlib `JSON`, with tested canonical sort before encoding | ADR 0009 and ADR 0018 lock this policy; no new deps. |

**Key insight:** The existing compiled Catalog already provides the shared identity boundary. Reuse it across render, tests, rules and Manifest projection so the independent consumer checks compare one record rather than recreating identity from names or paths.

## Common Pitfalls

### Pitfall 1: Detached and Canvas rendering diverge
**What goes wrong:** Canvas accepts generic arity-0 inputs while test/Bundle only handles a fixed operator map, or the arity-1 HEEx function is rejected.
**Why it happens:** Current generic arity-0 path lives in `BookLive`; `Render.render/3` has a bespoke operator map branch. [VERIFIED: `lib/fablebook/book_live.ex:949-974`; `lib/fablebook/render.ex:12-36`]
**How to avoid:** centralize render dispatch and keep Canvas wrapper/layout metadata separate. Run both forms through independent fixture and existing fixed Bundle.
**Warning signs:** consumer-specific `case` logic, special-case module checks in `BookLive`, digest generated from a different fragment than displayed.

### Pitfall 2: Normalization hides authored changes
**What goes wrong:** Stable digest test passes because meaningful authored fields were stripped together with nonce/CSRF/generated metadata.
**Why it happens:** Broad attribute or timestamp filtering confuses authored IDs/date fields with request-generated metadata.
**How to avoid:** positive and negative paired tests for each allowlisted request field and meaningful authored ID/reference/date/attr/content. Keep allowlist minimal and exact per D-01.
**Warning signs:** delete-all `id`, `datetime`, or `data-*` logic; digest over original unsanitized request response for only one consumer.

### Pitfall 3: Rule warnings or Waivers manufacture a pass
**What goes wrong:** unsupported rendering, missing fixture records or crashes end up categorized as Draft warnings or waived success.
**Why it happens:** rule severity and evidence acquisition are collapsed into one boolean.
**How to avoid:** represent check status/evidence independently from error-vs-warning; only known eligible rule violations can change severity; exact scoped Waiver matching requires reason. Include wrong-rule and wrong-target negative tests.
**Warning signs:** global `strict: false`, rescue-to-empty-success, Waiver fallback without a rule/target match.

### Pitfall 4: Generated tests don't prove declaration boundaries
**What goes wrong:** every generated case exists but does not identify its Scenario, tests no actual citation resolver, or only the happy Dispatcher case executes.
**Why it happens:** generator snapshots test count or calls fixture renderer directly.
**How to avoid:** run cases from a resolved compiled Book, include identity in each discovered case, and make the test-only source feed the actual citation resolution path. Test explicit earliest errors for missing situation, invalid input/slot and unresolved fixture pointer.
**Warning signs:** `test "all scenarios"`, no assertion or report tying failures to Scenario IDs, fixture source mock bypassing production resolution.

### Pitfall 5: Manifest determinism is only tested for same input order
**What goes wrong:** repeated output is stable for one runtime but permuted catalogs change bytes.
**Why it happens:** one unsorted list or nested map survives projection.
**How to avoid:** permute Stories, Scenarios, components, attrs/slots where ordering is not declaration-semantic; compare full output bytes and verify stale expected files fail. Preserve declared attr line order as ADR 0009 specifies.
**Warning signs:** relying solely on `JSON.encode!` over map/struct values or snapshot tests that compare decoded objects only.

### Pitfall 6: Independent fixture doesn't exercise adopter boundary
**What goes wrong:** implementation passes only because it uses OperatorHost Book conventions or controller-specific session values.
**Why it happens:** tests extend existing Dispatcher fixtures instead of authoring a small separate Phoenix component and endpoint.
**How to avoid:** independent Book/Story/component/endpoint, both authored Scenario forms, test-only citation records, and isolated mount helper. Keep Dispatcher as regression only.
**Warning signs:** new tests reference only `OperatorHost.Book.DispatcherRecovery` or Fablebook's operator rendering module.

## Code Examples

### Existing renderer caller contract

The current source contract, quoted verbatim, is `@type purpose :: :canvas | :bundle` and `@spec render(map(), map(), purpose()) :: {:ok, iodata()} | {:error, Error.t()}`. [VERIFIED: `lib/fablebook/render.ex:10-21`]

Use that result shape at consumer seams; keep digest/evidence as derived internal data instead of changing the public tuple. The `:canvas` and `:bundle` purpose values shown here come from the exact source quote above.

### Existing slot input envelope

`Fablebook.Render.Slots.build/1` accepts a plain map envelope with only `:attrs` and `:slots`, validates safe values, and returns `{:ok, Map.merge(attrs, normalized_slots)}`. [VERIFIED: `lib/fablebook/render/slots.ex:7-25`]

Input validation should remain data-driven. ADR 0004 forbids runtime evaluation and input-derived atoms; use the declared component attr/slot contract to decide validity.

### Isolated LiveView mount

The official Phoenix LiveViewTest example is:

```elixir
{:ok, view, html} = live_isolated(conn, MyAppWeb.ClockLive, session: %{"tz" => "EST"})
```

It yields the standalone rendered element and a connected view, and is appropriate for non-routable reusable views; navigation still belongs to the routed Canvas/browser test. [CITED: https://phoenix-live-view.hexdocs.pm/1.2.12/Phoenix.LiveViewTest.html]

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Render each consumer independently | ADR 0022 established `Fablebook.Render.render/3` as shared seam outside LiveView | ADR accepted 2026-10-28 | Phase 11 completes the gap between its contract and current consumer-specific implementation. [VERIFIED: `docs/adr/0022-static-export-v1x.md:1-12`] |
| Runtime story files / runtime template evaluation | Compiled `.ex` Story modules and plain function Scenarios | ADRs 0001/0002 | Keeps test and dev discovery aligned; avoids eval and string-to-template risks. [VERIFIED: `docs/adr/0001-stories-are-compiled-modules.md:1-22`; `docs/adr/0002-scenarios-are-plain-functions.md:1-26`] |
| JSON library for Manifest | Stdlib `JSON` with recursively sorted keys | ADR 0009 / Elixir floor | Keeps dependency tree shallow and output canonical. [VERIFIED: `docs/adr/0009-manifest-no-mcp-no-plugin-api.md:9-17`; `docs/adr/0018-dependency-budget.md:5-33`] |

**Deprecated/outdated:** Detached rendering for LiveComponent/LiveView and full static controller behavior remain deferred; do not treat this phase as changing those supported subject kinds. [VERIFIED: `.planning/REQUIREMENTS.md:31-41`; `11-CONTEXT.md:81-84`]

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | An internal test generator can enumerate the compiled Catalog at test runtime while producing discoverable ExUnit tests in one or more macro-generated test modules. | Architecture Patterns | Could need different ExUnit discovery mechanics; verify prototype in planning before locking module API. |
| A2 | The existing component metadata adapter exposes enough declared attrs and slots for generated validation without adding another reflection API. | Standard Stack / Common Pitfalls | Validation could require a narrow adapter extension; bypassing the existing adapter would duplicate metadata logic. |
| A3 | Existing core/floor host CI already exposes the focused browser test command needed for the inner Canvas check. | Environment Availability | If unavailable in local env, plan must bind the existing CI E2E job and preserve the check there. |

## Open Questions (RESOLVED)

1. **What local API should `mount_scenario/2` accept and return? — RESOLVED.** Plan 11-03 selects the exact call `Fablebook.Testing.mount_scenario(conn, {book_module, story_id, scenario_id})` and specifies that it is a test-call-site macro using the caller endpoint with `Phoenix.LiveViewTest.live_isolated/3`, resolving the exact compiled Book/Story/Scenario identity and mounting `Fablebook.Testing.ScenarioLive` with trusted session data. [VERIFIED: `.planning/phases/11-render-seam-rules-and-generated-tests/11-03-PLAN.md:83`] The accepted plan does **not** state the wrapper's return value, so this research resolves the remaining discretionary detail as a transparent pass-through: return the raw `live_isolated/3` result, whose documented success example is `{:ok, view, html}`, and preserve its error result unchanged. Phoenix LiveView 1.2.9 documents `{:ok, view, html} = live_isolated(conn, MyAppWeb.ClockLive, session: %{"tz" => "EST"})`. [CITED: https://phoenix-live-view.hexdocs.pm/1.2.9/Phoenix.LiveViewTest.html] Amend Plan 11-03 to name this return contract explicitly; do not wrap successful results or replace underlying errors with a new shape.

2. **How should ExUnit expose one case per Scenario, and what confidence do the two host lanes provide? — RESOLVED as a compile-time macro-generated real case, with runtime evidence required in both lanes.** Plan 11-03 chooses `Fablebook.Testing.generate_tests(book, opts \\ [])` as a macro for an ExUnit case module; it resolves the compiled Book once during registration, sorts Catalog rows, and registers one actual test per full Book/Story/Scenario identity. [VERIFIED: `.planning/phases/11-render-seam-rules-and-generated-tests/11-03-PLAN.md:67`] Official ExUnit 1.18.4 documentation states that `use ExUnit.Case` imports the test macro and that `ExUnit.Case.register_test/6` registers a function as part of the case; it dates `register_test/6` to v1.11.0, below both locked Elixir lanes. [CITED: https://ex-unit.hexdocs.pm/1.18.4/ExUnit.Case.html] Thus the plan's macro-time registration approach uses a supported ExUnit extension boundary on the floor and core versions; it does not rely on runtime discovery after the module has compiled. The repo pins core `elixir 1.20.4-otp-29` and floor `elixir 1.18.5-otp-27`. [VERIFIED: `.tool-versions:1`; `.tool-versions.floor:1`] Plan 11-03 requires its generated-case and negative-control checks to run separately with the core and floor lane commands. [VERIFIED: `.planning/phases/11-render-seam-rules-and-generated-tests/11-03-PLAN.md:68-75`] These are the acceptance evidence for compatibility; documentation and version bounds alone do not prove the implementation passes either lane, and no lane execution was performed during this research update.

3. **Which request-generated attributes may be normalized for comparable Canvas output? — RESOLVED as an evidence-gated runtime inventory; exact fields remain intentionally unknown until execution.** D-01 permits nuisance request metadata normalization while preserving authored values, and Plan 11-01 requires an explicit allowlist at actual host-owned fields, exact-position replacement with trusted provenance, and preservation of authored values even when they share a prefix or spelling. [VERIFIED: `.planning/phases/11-render-seam-rules-and-generated-tests/11-CONTEXT.md:18`; `.planning/phases/11-render-seam-rules-and-generated-tests/11-01-PLAN.md:82`] Static source inspection cannot establish which request-only attributes occur in the actual Canvas response: they depend on rendering a real request. During the execution task, capture comparable renders from the same compiled Scenario and authored inputs while changing one candidate request-only source at a time; record the exact differing attribute/value location and trace it to its host-owned producer. Add only fields demonstrated to vary solely with that request input, with paired controls proving authored IDs, references, dates, and other meaningful values remain digest-sensitive. If the runtime comparison finds none, keep the allowlist empty. Do not infer fields from attribute names or copy the Bundle sanitizer. Its source pattern is `~r/\\s+(?:id|data-phx-[a-z0-9_-]+|(?:data-)?(?:csrf(?:[_-]?token)?|session(?:[_-]?(?:id|token))?))\\s*=\\s*(?:"[^"]*"|'[^']*'|[^\\s>]+)/i`; this broad Bundle-only removal is not evidence those fields are safe to erase from content digests. [VERIFIED: `hosts/operator/storybook/operator_bundle.ex:484-491`] The eventual exact allowlist is therefore an execution measurement, not a research-time fact; inventing field names or widening the normalization boundary is out of scope.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|-------------|-----------|---------|----------|
| Elixir/Mix | Core tests and app | ✓ | Elixir/Mix 1.20.4 on OTP 29 | CI also runs floor lane. |
| Node/npm | No phase runtime feature; optional browser toolchain only | ✓ | Node 26.10.0 / npm 11.19.1 | Existing pinned browser CI; adopters do not need Node. |
| `playwright` standalone command | Focused browser check | ✗ (not found on PATH) | — | Use existing project E2E host command / CI workflow; do not install a new dependency. |
| `act` | Optional local GitHub Actions mirror | ✓ | Command present at `/opt/homebrew/bin/act`; version not checked | Local `act` no-retry stop remains; hosted required CI is authoritative. |

This phase depends on existing Elixir/Phoenix test dependencies, not an external service. Do not rerun local `act`; the recorded stop is preserved. Browser evidence must remain scoped to the focused inner Canvas check, and Bundle browser evidence stays `not-run`. [VERIFIED: `.planning/STATE.md:57-62`; `.planning/REQUIREMENTS.md:27,41`]

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit with Phoenix.LiveViewTest / Phoenix.ConnTest |
| Config file | `mix.exs` aliases and host's `test/test_helper.exs` |
| Quick run command | `mix test test/fablebook/render_test.exs` (after file is added) |
| Full suite command | `mix ci`; host fixture command should be `cd hosts/operator && mix test <focused-file>` |

No tests were run as part of this read-only research task. Existing ADR 0014 separates static, unit/property, LiveView, browser and package layers; favor pure render/rule/Manifest tests before host integration and the focused browser test. [VERIFIED: `docs/adr/0014-testing-strategy.md:8-26`; `mix.exs:55-66`]

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| RENDER-01 | Both arities use shared detached path; typed unsupported result; digest ignores request noise but preserves authored content | unit/property + host smoke | `mix test test/fablebook/render_test.exs`; host Canvas test | ❌ Wave 0 |
| TEST-01 | One discoverable test per resolved compiled Scenario; earliest failures for missing situation, invalid attr/slot and broken citation | unit/integration | `mix test test/fablebook/testing_test.exs` | ❌ Wave 0 |
| TEST-02 | Independent endpoint/component fixture and `mount_scenario/2` use isolated LiveView mount for both forms | LiveView integration | `cd hosts/operator && mix test test/scenario_fixture_test.exs` | ❌ Wave 0 |
| RULE-01 | Stable rules, strict/Draft/Waiver behavior; exact scope; missing evidence/crash unsupported not pass | unit/property | `mix test test/fablebook/rules_test.exs` | ❌ Wave 0 |
| MANIFEST-01 | Canonical two-file output, permutation stability, stale committed output rejected | unit/property + drift | `mix test test/fablebook/manifest_test.exs` | ❌ Wave 0 |
| REG-01 | Dispatcher route and Scenario switching; Journey gaps; fixed Bundle identity/provenance; production exclusion and inner Canvas | host integration + browser + required CI | `cd hosts/operator && mix test test/catalog_ui_test.exs test/bundle_test.exs`; focused existing browser workflow; core/floor CI | ✅ UI/Bundle tests exist; browser check/test linkage needs plan-time confirmation |

### Sampling Rate

- **Per task commit:** run the focused module(s) for the changed boundary (`mix test <focused-path>` or host equivalent).
- **Per plan/wave merge:** core `mix ci`; host fixture and focused E2E when their files change.
- **Phase gate:** exact required core/floor lanes and focused inner Canvas browser check green on reviewed head; production exclusion retained. Existing visual baseline policy remains unchanged.

### Wave 0 Gaps

- [ ] Add focused tests for generic detached arity-0 and arity-1 render scenarios and comparable digest allowlist.
- [ ] Add generated-test enumeration/identity and authoritative test-only citation source fixture.
- [ ] Add an independent Phoenix function-component + endpoint fixture and `mount_scenario/2` integration test.
- [ ] Add bounded rule registry tests for strict/Draft/Waiver, wrong-rule/wrong-target, zero-Waiver valid fixture and non-passing missing evidence/crash cases.
- [ ] Add deterministic local Manifest projection, permutation-byte equality and stale-file failure checks.
- [ ] Bind existing focused browser check to the real Canvas inner surface; do not add a second browser framework.

## Security Domain

Security enforcement is enabled at ASVS level 1 and blocks high findings. [VERIFIED: `.planning/config.json:49-51`]

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | No auth/session feature changes. |
| V3 Session Management | yes | Keep Canvas host session, CSRF and CSP path unchanged; request metadata normalization is comparison-only. |
| V4 Access Control | no | No new route/API or permissions surface. |
| V5 Input Validation | yes | Validate component attrs/slots against declared metadata; reject unknown/malformed values; preserve no-input-atoms and no-eval rules. |
| V6 Cryptography | no | No cryptographic implementation changes. |

### Known Threat Patterns for Elixir/Phoenix

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Scenario data or slot content interpreted as executable HEEx | Tampering / Elevation | Accept compiled functions/Rendered values and validated data only; never evaluate request strings. |
| Input-derived atom or module/function lookup | Elevation | Resolve exact string IDs against the already-compiled Catalog; never convert request strings to atoms/modules. |
| Normalization strips authored identity or citation and makes digest falsely stable | Tampering | Small explicit allowlist; paired semantic-preservation tests for IDs, references, dates and authored values. |
| Waiver or Draft acts as global error suppression | Tampering / Repudiation | Scope Waiver by exact rule and Story/Scenario, require reason, expose/count it; keep crashes and missing evidence non-passing. |
| Manifest leaks absolute source paths or request secrets | Information Disclosure | Emit relative repository provenance only; no timestamps or absolute paths; keep output local. |

## Sources

### Primary (HIGH confidence)

- `.planning/phases/11-render-seam-rules-and-generated-tests/11-CONTEXT.md` — locked D-01–D-06 and phase boundaries.
- `.planning/REQUIREMENTS.md`, `.planning/ROADMAP.md`, `.planning/STATE.md`, `.planning/research/2026-12-03-render-seam-successor.md` — active requirement text, success criteria, current handoff, implementation gap and delivered Phase 10 prerequisite.
- `docs/adr/0003`, `0004`, `0009`, `0010`, `0014`, `0021`, `0022`, `0024`, `0027`, `0028` — rendering boundary, safety, manifest, Bundle, tests, delivery limits, renderer contract, strict rules, production exclusion and test client.
- `lib/fablebook/render.ex`, `lib/fablebook/render/slots.ex`, `lib/fablebook/book_live.ex`, `lib/fablebook/catalog.ex`, `hosts/operator/storybook/operator_book.ex`, `hosts/operator/test/bundle_test.exs`, `hosts/operator/test/catalog_ui_test.exs` — current source-of-truth implementations and analogs.
- `mix.exs`, `hosts/operator/mix.exs`, root/host lockfiles, `.tool-versions`, `.tool-versions.floor`, `.planning/config.json` — existing stack, pinned lanes, security and validation workflow settings.
- `AGENTS.md`, `CLAUDE.md`, `.planning/references/PLANNING-LIFECYCLE.md`, `.planning/VERIFICATION.md`, `docs/adr/README.md`, `FABLEBOOK-SEED.md`, `docs/adr/*`, `docs/research/*` — project vocabulary, workflow and architectural constraints reviewed this session.

### Official documentation (MEDIUM confidence)

- [Phoenix.Component — Phoenix LiveView 1.2](https://phoenix-live-view.hexdocs.pm/Phoenix.Component.html) — function component, `~H`, `attr/3` and slot behavior.
- [Phoenix.LiveViewTest — Phoenix LiveView 1.2.9](https://phoenix-live-view.hexdocs.pm/1.2.9/Phoenix.LiveViewTest.html) — pinned floor API; `live_isolated/3` creates an isolated connected mount. ADR 0028 bounds the DOM parser dependency to operator-host tests and requires both locked host toolchains be exercised. [VERIFIED: `docs/adr/0028-operator-liveview-test-client.md:7-17`]
- [Phoenix.Endpoint — Phoenix 1.8](https://phoenix.hexdocs.pm/Phoenix.Endpoint.html) — endpoint is the Plug boundary for the independent fixture.

No source was used as an authority for deterministic map ordering; byte determinism is treated as a test requirement per ADR 0009, not presumed from encoder iteration semantics.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — repo manifests, locks and toolchain pins read directly.
- Architecture: HIGH — current source and locked ADRs establish the boundaries; internal module split remains discretionary.
- Pitfalls: HIGH — current render dispatch and fixed Bundle tests demonstrate the main divergence and regression risks.
- External API details: MEDIUM — official Phoenix LiveView documentation verified the function-component and isolated-mount contracts.

**Research date:** 2026-12-03
**Valid until:** 2027-01-02 for stable local architecture; recheck Phoenix docs if the supported library floor changes.

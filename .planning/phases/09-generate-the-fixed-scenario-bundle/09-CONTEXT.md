# Phase 9: Generate the fixed Scenario bundle - Context

**Gathered:** 2026-11-26
**Status:** Ready for planning

<domain>
## Phase Boundary

Generate one deterministic, local, no-browser context bundle for the shipped Logistify operator Book's compiled Scenario `operator/dispatcher_recovery/failed_shipment` (“A failed shipment”). The bundle must show its situation, declared component Contract, the sanitized content actually rendered, and citations checked against the pinned source. The hosted Canvas and the local bundle must use the same presentational renderer. The command writes `BUNDLE.md` and `bundle.json` using `fablebook.bundle/1`, rejects unsupported selections, and runs only in development or test. Browser checks are `not-run`.

Keep output inside the approved ignored local destination and exclude host paths, environment values, credentials, and session or CSRF material. Preserve the production exclusion checks and existing Canvas navigation. This phase does not change the guard aggregate, the Walking Skeleton block, or other recorded safety stops.

</domain>

<decisions>
## Implementation Decisions

### Fixed Scenario and source fidelity
- **D-01:** Select only the existing compiled Book, Story, and Scenario identity: Book `operator`, Story `dispatcher_recovery`, Scenario `failed_shipment`. Resolve the exact string IDs through the existing catalog and fail closed for any unsupported selection. Do not evaluate caller input, derive module/function atoms from it, or add general selectors.
- **D-02:** Ground content and citations in the reviewed Logistify repository/tag/commit and Phase 8 source manifest. Keep the source repository, exact revision, repository-relative file, and section or JSON Pointer with each claim. Do not invent facts, fill source gaps, copy the full sourcebook, or import its assets. Keep the brand's name explicitly demo-only and uncleared.

### Shared rendering and bundle contents
- **D-03:** Use the render seam already specified by ADR 0022 for both Canvas and bundle output. There must be one presentational rendering path, with Canvas host behavior and navigation preserved; do not create a second bundle-only template.
- **D-04:** Retain ADR 0010's task-framing-first reading order. In this narrow no-browser bundle, follow framing with the Scenario situation, declared Contract, sanitized rendered markup, source evidence, and applicable check/staleness status. Omit sections that have no Phase 9 evidence, such as screenshots and ARIA captures. Label browser checks `not-run`, never passed.
- **D-05:** Present citations in `BUNDLE.md` as a compact claim-to-source table. State the public source repository and pinned revision once, then identify the source file and section/pointer for each supported claim. Keep structured citations in `bundle.json`. Distinguish missing material from present evidence, and never imply an unsupported value is source-backed.
- **D-06:** Keep `bundle.json` on the accepted `fablebook.bundle/1` contract. Emit deterministic files for identical source, Scenario, fixture, and configuration inputs; the render digest must change when the Scenario value changes. Use the required text golden and retain the existing pin, redaction, and containment boundaries.

### Local command and safety boundary
- **D-07:** Keep the documented `--out` argument required. Relative paths follow the current working directory, consistent with Elixir file APIs. Accept destinations only within the repository-root `_build/operator_host/bundles/` directory, which is ignored by the repository. Resolve and check canonical containment before writing; reject traversal and symlink escapes.
- **D-08:** Restrict generation to development/test and keep the operator Book and bundle task unreachable in production. Exclude host paths, environment values, credentials, and session/CSRF data from artifacts. Preserve the clean production build and reachable-mount rejection control.
- **D-09:** Begin verification with inexpensive source-pin, fixed-identity, artifact-shape, and output-boundary checks before longer render, production, or hosted suites. Add no dependency or Node requirement; use the existing Elixir/Phoenix stack and dependencies.

### the agent's Discretion
- Choose internal module/function names and the smallest serializer/formatter boundary that follows the shared renderer and accepted bundle schema.
- Choose exact field ordering, escaping, stable serialization details, and safe replacement behavior for an existing output directory, provided identical inputs remain byte-identical and failed writes do not escape or expose partial sensitive output.
- Resolve how the current Book's declared component Contract is represented before implementing it. The visible Phase 8 Scenario map and `Fablebook.Story` metadata do not expose a Contract field; reuse an existing declared contract if present, and do not infer a contract from rendered HTML.
- Keep the task focused on `failed_shipment`; the other Scenario in the Story is not part of this bundle.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase scope, requirements, verification, and inherited gates
- `.planning/PROJECT.md` — product intent and non-negotiable implementation boundaries.
- `.planning/ROADMAP.md` — Phase 9 goal, success criteria, dependencies, and bounded scope.
- `.planning/REQUIREMENTS.md` — BND-01 through BND-05 and explicitly deferred scope.
- `.planning/VERIFICATION.md` — evidence policy and verification order.
- `.planning/STATE.md` — current phase handoff and unchanged safety stops.
- `.planning/references/PLANNING-GATES.json` — guard aggregate and Walking Skeleton status; this phase does not close either.
- `.planning/references/PHASE-DELIVERIES.json` — merged Phase 8 delivery receipt.
- `GLOSSARY.md` — required product terms, especially Book, Story, Scenario, Canvas, and Citation.
- `docs/domain/DOMAIN-MODEL.md` — module boundaries, error types, and render/bundle vocabulary.

### Owner direction and pinned source custody
- `.planning/intent/sources/2026-11-26-01-explore-fixed-logistify-scenario-bundle.md` — selected the fixed-Scenario-first exploration path.
- `.planning/intent/sources/2026-11-26-02-select-fixed-logistify-scenario-bundle.md` — owner selection of this bounded bundle scope.
- `.planning/intent/sources/2026-11-26-03-approve-fixed-logistify-bundle-roadmap.md` — approved Phase 9 scope and boundaries.
- `.planning/intent/sources/2026-11-21-01-public-pinned-brand-sources.md` — public pinned-source policy and citation authorization.
- `.planning/intent/sources/2026-11-13-01-ai-assisted-ui-quality-and-dogfood.md` — cited, useful context for owner and coding-agent consumers.
- `.planning/milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-CONTEXT.md` — fixed Book content, source limits, and preserved Phase 8 boundaries.
- `.planning/milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-LOGISTIFY-SOURCE.json` — exact approved source excerpt and citation manifest.
- `brand_sources.lock.json` — source repository/tag/commit pin.
- `bin/verify_logistify_source` — source pin and excerpt verification.

### Locked architecture, bundle, and delivery contracts
- `docs/adr/README.md` — index of accepted decisions.
- `docs/adr/0001-stories-are-compiled-modules.md` — compiled Story boundary.
- `docs/adr/0002-scenarios-are-plain-functions.md` — Scenario identity, data/template rules, and declaration metadata.
- `docs/adr/0003-iframe-canvas-through-host-pipeline.md` — Canvas must continue through the host pipeline.
- `docs/adr/0004-no-eval-no-new-atoms.md` — no runtime evaluation or input-derived atoms; path containment precedent.
- `docs/adr/0006-dependency-available-in-all-envs.md` — production compile and mount boundary.
- `docs/adr/0008-catalog-discovery-and-ids.md` — compiled catalog and stable IDs.
- `docs/adr/0010-llm-context-bundle.md` — CLI shape, `fablebook.bundle/1`, bundle layout, reading order, sanitization, citations, and deterministic tests.
- `docs/adr/0014-testing-strategy.md` — cheapest useful test boundary and existing test layers.
- `docs/adr/0021-delivery-rules.md` — contract-test delivery rule.
- `docs/adr/0022-static-export-v1x.md` — shared `Fablebook.Render.render/3` seam and Canvas/bundle consumers.
- `docs/adr/0027-operator-host-development-adapter.md` — operator host's dev-only serving boundary.
- `docs/research/LLM-CONTEXT-AND-CANON.md` — bundle reading order, scope-specific content priorities, and consumer context.

### Existing code and local output conventions
- `lib/fablebook/catalog.ex` — exact string identity resolution for the compiled Book/Story/Scenario.
- `lib/fablebook/story.ex` — current compiled Scenario metadata shape.
- `lib/fablebook/book_live.ex` — current Canvas rendering integration; `scenario_content/1` is a private HEEx renderer.
- `hosts/operator/storybook/operator_book.ex` — fixed Scenario data and current citations.
- `hosts/operator/test/operator_host_test.exs` — existing rendered-content and source-citation checks.
- `hosts/operator/lib/operator_host.ex` — operator host endpoint and development adapter.
- `hosts/operator/README.md` — local host commands, pinned source workflow, and `_build/operator_host` convention.
- `hosts/operator/mix.exs` — host Mix project, environment-specific source paths, and existing dependencies.
- `.gitignore` — root `_build/` output is ignored.
- `bin/verify_operator_host_prod` — production route/story exclusion and reachable-mount controls.
- [Mix.Task v1.18.4 documentation](https://mix.hexdocs.pm/1.18.4/Mix.Task.html) — Mix task argument contract.
- [Elixir File v1.18.3 documentation](https://elixir.hexdocs.pm/1.18.3/File.html) — relative filesystem paths are current-working-directory relative.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Fablebook.Catalog.build/1` and `Fablebook.Catalog.resolve/4` build and resolve the fixed compiled identity using exact strings.
- `OperatorHost.Book.DispatcherRecovery.failed_shipment/0` already provides the selected fixed data and public source citations.
- `08-LOGISTIFY-SOURCE.json` and `bin/verify_logistify_source --check-pinned` provide the reviewed source pin and excerpt proof.
- `hosts/operator/test/operator_host_test.exs` already checks rendered Scenario facts and the boundary that citations do not leak into the hosted Canvas.

### Established Patterns
- `Fablebook.Story` compiles Scenario IDs, functions, and declared metadata. `Fablebook.Catalog` resolves a user-facing route from exact strings; do not turn request values into atoms or modules.
- The operator host keeps its development-only files in `hosts/operator/storybook/`, uses the host pipeline for the Canvas, and stores build output under the repository's ignored `_build/operator_host/` tree.
- ADR 0010 defines the bundle's entry point, schema, source citations, markup sanitization, and deterministic artifact expectations. The approved phase is a narrow no-browser slice of that format.

### Integration Points
- The current Canvas markup is built by private `Fablebook.BookLive.scenario_content/1` in `lib/fablebook/book_live.ex`; there is no `Fablebook.Render` module in the current checkout. Extract or add the ADR 0022 seam and route both Canvas and bundle output through it.
- The visible Scenario map and `Fablebook.Story` metadata do not currently expose a declared component Contract. Planning must trace the existing contract model before choosing how to include it; do not synthesize one from the final HTML.
- The Mix task belongs to the local operator host flow. Keep its outputs under root `_build/operator_host/bundles/` and preserve the existing production guard.

</code_context>

<specifics>
## Specific Ideas

- Produce the bundle for exactly “A failed shipment” using the existing `operator/dispatcher_recovery/failed_shipment` identity.
- Show the actual content rendered by the Canvas with the pinned source behind its facts. Include only public source citations and never expose host-local paths or secrets.
- Use the accepted task-framing-first bundle order, then a compact claim-to-source table. Show the repository and revision once and map each claim to its source file and section or JSON Pointer.
- Keep the output local, deterministic, and no-browser. Label browser checks `not-run` and represent unsupported or missing evidence honestly.
- Run source-pin and cheap structural checks before longer tests or hosted CI. Prefer the current Elixir/Phoenix stack; add no dependency.

</specifics>

<deferred>
## Deferred Ideas

- The general selector surface (Stories, sections, tiers, tags, all), broad multi-Scenario bundles, and full bundle distribution.
- Browser capture, screenshots, ARIA, measurements, accessibility scans, contact sheets, budget allocation, and evidence ingestion.
- Controls, URL overrides, custom redaction hooks, applied canon, and adopter dogfood.
- Release, deployment, production bundle access, and any change to the open guard aggregate, Walking Skeleton block, R9 stop, or SEC-01 ownership.
- A broader developer-agent CLI or API; its seed remains dormant.

</deferred>

---

*Phase: 9-generate-the-fixed-scenario-bundle*
*Context gathered: 2026-11-26*

# Phase 9: Generate the fixed Scenario bundle - Research

**Researched:** 2026-11-30  
**Domain:** Elixir/Phoenix rendering, local Mix command, deterministic serialization and filesystem containment  
**Confidence:** HIGH for codebase boundaries; MEDIUM for official Mix/File guidance; MEDIUM overall

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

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

### Deferred Ideas (OUT OF SCOPE)

- The general selector surface (Stories, sections, tiers, tags, all), broad multi-Scenario bundles, and full bundle distribution.
- Browser capture, screenshots, ARIA, measurements, accessibility scans, contact sheets, budget allocation, and evidence ingestion.
- Controls, URL overrides, custom redaction hooks, applied canon, and adopter dogfood.
- Release, deployment, production bundle access, and any change to the open guard aggregate, Walking Skeleton block, R9 stop, or SEC-01 ownership.
- A broader developer-agent CLI or API; its seed remains dormant.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| BND-01 | A developer can run the local no-browser command for the compiled “A failed shipment” Scenario and receive `BUNDLE.md` and `bundle.json` (`fablebook.bundle/1`). Selection uses the existing Book, Story and Scenario identity. The entry point rejects unsupported selections without evaluating input or creating atoms. | Existing exact-string Catalog resolution, fixed compiled Book, and Mix task contract. |
| BND-02 | The bundle contains the situation, the declared component Contract, sanitized Scenario content markup and citations that identify the pinned source repository, revision, relative file and section or pointer. The command distinguishes missing material from present evidence and labels browser checks `not-run`. | Scenario source data, source lock/manifest verifier, ADR 0010 bundle contract; Contract remains a surfaced implementation question. |
| BND-03 | The disconnected bundle render and the hosted Canvas use the same presentational renderer. The Scenario content agrees across both consumers. Existing Canvas navigation and host behavior continue to work. | ADR 0022 specifies `Fablebook.Render.render/3`; extract the current private Canvas renderer without changing host shell/navigation. |
| BND-04 | Two runs from identical source, fixture and configuration inputs produce byte-identical bundle files. A changed Scenario value changes the render digest. A text golden checks the expected artifact shape using approved fixture content. | ADR 0010 and ADR 0014 define deterministic text golden and cheapest useful test boundaries; fixed fixture is already present. |
| BND-05 | Bundle output is confined to the local development/test project and excludes host paths, environment values, credentials and session or CSRF material. The command refuses output outside its approved destination, and production excludes the operator Book and bundle entry point. A clean production build and the existing reachable-mount rejection control continue to pass. | Existing production-verification script, dev/test-only compiled story path and ADR 0004/0006/0010 containment and redaction boundaries. |
</phase_requirements>

## Summary

Phase 9 is an integration slice over existing code: the operator Book already compiles a fixed Story and Scenario, the Catalog resolves exact route IDs, the Canvas currently invokes the Scenario and formats its data through private HEEx in `Fablebook.BookLive.scenario_content/1`, and the pinned-source manifest already carries verified citations. [VERIFIED: `lib/fablebook/catalog.ex:24-64`, `lib/fablebook/book_live.ex:292-316`, `lib/fablebook/book_live.ex:395-401`, `lib/fablebook/book_live.ex:457-499`, `hosts/operator/storybook/operator_book.ex:1-50`, `.planning/milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-LOGISTIFY-SOURCE.json:1-34`]

Plan around three narrow boundaries: (1) extract the presentational HEEx to `Fablebook.Render.render/3`, with Canvas and bundle as consumers; (2) keep selection as fixed compile-time modules plus existing exact string IDs, while the CLI remains a thin development/test-only Mix task; (3) serialize from explicit approved fields into stable bytes after source verification, redaction, and canonical output-path validation. ADR 0022 specifies this seam and return shape; official Mix docs describe the task argument list. [CITED: `docs/adr/0022-static-export-v1x.md`; `https://mix.hexdocs.pm/1.18.0/Mix.Task.html`]

**Primary recommendation:** Implement the small pure renderer/serializer/bundle core and a thin host-local Mix task, reusing the existing Catalog, pinned-source verification and production control; plan the Contract representation as an explicit checkpoint because the current metadata/source does not declare one. [VERIFIED: `lib/fablebook/story.ex:18-34`, `hosts/operator/storybook/operator_book.ex:24-50`; ASSUMED: a dedicated decision/checkpoint is the lowest-risk way to honor the missing Contract requirement]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Scenario identity resolution and fixed data | API / Backend | — | Compiled Elixir modules and `Fablebook.Catalog` own the trusted identity and exact string matching. [VERIFIED: `lib/fablebook/catalog.ex:24-64`, `hosts/operator/storybook/operator_book.ex:1-50`] |
| Presentational content rendering | API / Backend | Browser / Client | Pure Elixir HEEx render function owns markup; Canvas consumes it through LiveView, bundle consumes its iodata. [CITED: `docs/adr/0022-static-export-v1x.md`; VERIFIED: `lib/fablebook/book_live.ex:457-499`] |
| Bundle serialization and source citations | API / Backend | Database / Storage | A pure backend serializer emits markdown/JSON from explicit scenario and pinned source metadata; files are local build artifacts, not database state. [VERIFIED: `hosts/operator/storybook/operator_book.ex:20-49`, `08-LOGISTIFY-SOURCE.json:1-34`] |
| Local command and output confinement | API / Backend | Database / Storage | Mix task gates the environment, validates resolved filesystem destination and writes under ignored `_build`. [VERIFIED: `hosts/operator/mix.exs:30-50`, `.gitignore:1-3`; CITED: `https://elixir.hexdocs.pm/1.18.3/File.html`] |
| Production exclusion | API / Backend | — | Host build paths and router compile-time guards exclude dev/test Book and routes; existing script proves positive and negative controls. [VERIFIED: `hosts/operator/mix.exs:30-38`, `hosts/operator/lib/operator_host.ex:137-157`, `bin/verify_operator_host_prod:49-85`] |

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Elixir / Mix | Environment: Elixir 1.20.4, OTP 29; project floor is Elixir 1.18 | Renderer, serializer, local command, file operations | Already the project's runtime; Mix tasks are the repo-native command mechanism. [VERIFIED: command output; `hosts/operator/mix.exs:8-16`; CITED: `https://mix.hexdocs.pm/1.18.0/Mix.Task.html`] |
| Phoenix LiveView / HEEx | Host declares `phoenix_live_view >= 1.2.9 and < 2.0.0`; resolved lock remains the actual build pin | Render the same presentational markup used by Canvas and bundle | Existing Canvas already uses HEEx and Phoenix; avoid a second template engine. [VERIFIED: `hosts/operator/mix.exs:40-50`, `lib/fablebook/book_live.ex:457-499`] |
| Existing `:json` / OTP JSON facility | Current project API | Encode `bundle.json` without adding Jason to core library | Root project uses the built-in facility; no external package is needed for this phase. [VERIFIED: `docs/adr/0007-version-floors.md`, `docs/adr/0010-llm-context-bundle.md`] |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `Fablebook.Catalog` | In-repo | Exact compiled Book/Story/Scenario lookup | Always resolve the fixed IDs through the existing catalog. [VERIFIED: `lib/fablebook/catalog.ex:24-64`] |
| `OperatorHost.Book.DispatcherRecovery` | In-repo | Fixed scenario data and current citations | Bundle only the selected function’s data. [VERIFIED: `hosts/operator/storybook/operator_book.ex:17-50`] |
| `bin/verify_logistify_source` and Phase 8 source manifest | In-repo | Verify pinned revision, excerpt bytes and source pointers before citing | Run source check as the earliest bundle acceptance check. [VERIFIED: `bin/verify_logistify_source:240-403`, `08-LOGISTIFY-SOURCE.json:1-34`] |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Shared HEEx render seam | Bundle-only markdown/HTML template | Rejected by locked D-03: it can drift from what Canvas actually renders. [CITED: `docs/adr/0022-static-export-v1x.md`, 09-CONTEXT.md D-03] |
| Existing compiled identity and Catalog | Input-derived `String.to_atom/1`, dynamic module/function lookup, or a general selector | Rejected: adds untrusted code/atom surface and expands scope. [CITED: `docs/adr/0004-no-eval-no-new-atoms.md`, `docs/adr/0008-catalog-discovery-and-ids.md`] |
| Existing JSON encoder and plain Markdown | New serializer or HTML parser dependency | Rejected by D-09 and dependency ADR; explicit field mapping is sufficient. [CITED: `docs/adr/0018-dependency-budget.md`, 09-CONTEXT.md D-09] |

**Installation:** None. Add no package or Node requirement. The operator host already has its isolated dev/test dependencies; the phase is a local extension of that stack. [VERIFIED: `hosts/operator/mix.exs:40-50`, 09-CONTEXT.md D-09]

## Architecture Patterns

### System Architecture Diagram

```mermaid
flowchart LR
  IDs[Fixed Book / Story / Scenario IDs] --> Catalog[Compiled Book + Fablebook.Catalog]
  Catalog --> Scenario[Fixed Scenario data]
  Scenario --> Source[Pin and excerpt verification]
  Scenario --> Renderer[Fablebook.Render.render/3]
  Renderer --> Canvas[BookLive Canvas wrapper and navigation]
  Renderer --> Sanitize[Deterministic markup normalization and redaction]
  Source --> Bundle[Bundle serializer]
  Sanitize --> Bundle
  Contract[Declared component Contract] --> Bundle
  Bundle --> Boundary[Canonical allowed output containment]
  Boundary --> Files[BUNDLE.md + bundle.json]
  Boundary --> Reject[Reject unsupported identity or unsafe path]
```

### Recommended Project Structure

```text
lib/fablebook/
├── render.ex                 # shared presentational renderer seam
└── bundle.ex                 # pure artifact schema/serialization
hosts/operator/lib/mix/tasks/
└── fablebook.bundle.ex       # thin local host task, development/test only
hosts/operator/test/
└── bundle_test.exs           # fixed identity, artifacts, safety, deterministic output
```

These are suggested boundaries, not verified current paths. Keep private implementation modules `@moduledoc false` per project conventions. [ASSUMED]

### Pattern 1: Fixed identity through compiled catalog

**What:** Build the Catalog from the fixed compiled Book, then resolve the selected strings before invoking the catalog’s trusted module/function reference. Unsupported IDs return an error before invoking the Scenario. [VERIFIED: `lib/fablebook/catalog.ex:24-64`, `lib/fablebook/catalog.ex:137-159`]

**When to use:** Both the command and any tests that exercise fixed selection.

**Implementation facts:** the exact quote from the source is: “Request strings are resolved by exact comparison and are never converted to atoms or modules.” [VERIFIED: `lib/fablebook/catalog.ex:3-8`]

### Pattern 2: Extract Canvas presentational HEEx into one renderer

**What:** Move the body of the current private `scenario_content/1` into the ADR 0022 render module, return `{:ok, iodata} | {:error, %Fablebook.Error{}}`, and call it from both Canvas and bundle paths. Keep LiveView Canvas wrapper, `phx-hook`, shell, iframe and navigation outside the presentation module. [CITED: `docs/adr/0022-static-export-v1x.md`; VERIFIED: `lib/fablebook/book_live.ex:167-205`, `lib/fablebook/book_live.ex:457-499`]

**When to use:** To establish BND-03 while minimizing changes to Canvas host behavior.

### Pattern 3: Bundle write as validated, explicit deterministic projection

**What:** Map only allowed fields from the scenario and source manifest to stable-key-order JSON and stable section-order Markdown; compute the render digest from the actual renderer output, and write only after the resolved destination passes canonical containment. Prefer staging in the approved parent followed by an atomic replacement strategy. [CITED: `docs/adr/0010-llm-context-bundle.md`; `[CITED: https://elixir.hexdocs.pm/1.18.3/File.html]`; ASSUMED: staging/replace details depend on existing output-tree state]

**When to use:** Every local artifact generation.

**Code example — Mix task boundary:**

```elixir
def run(args) do
  with {:ok, opts} <- parse_fixed_options(args),
       :ok <- ensure_dev_or_test(),
       {:ok, scenario} <- resolve_compiled_scenario(opts),
       {:ok, bundle} <- Fablebook.Bundle.build(scenario),
       {:ok, destination} <- Fablebook.Bundle.allowed_destination(opts.out),
       :ok <- Fablebook.Bundle.write(destination, bundle) do
    Mix.shell().info("bundle written")
  else
    {:error, reason} -> Mix.raise("bundle generation failed: #{inspect(reason)}")
  end
end
```

This is a planning sketch, not verified implementation; use `Mix.Task.run/1` argument handling and retain project-selected IDs from the locked context. [CITED: `https://mix.hexdocs.pm/1.18.0/Mix.Task.html`; ASSUMED]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|---------|-----|
| Scenario identity dispatch | Input-to-atom/module conversion or arbitrary selector parser | `Fablebook.Catalog` exact string resolution | It already pairs exact route IDs with compiled function references. [VERIFIED: `lib/fablebook/catalog.ex:43-64`] |
| HTML rendering | A second bundle template | The shared `Fablebook.Render.render/3` seam | Single output owner prevents Canvas/bundle divergence. [CITED: `docs/adr/0022-static-export-v1x.md`] |
| Source citation validation | Trusting labels/URLs in scenario data alone | Existing pin and excerpt verifier/manifest | It checks exact source revision and verifies excerpt bytes and JSON pointers. [VERIFIED: `bin/verify_logistify_source:248-403`] |
| Filesystem containment | String prefix checks against raw `--out` | Canonicalize, reject symlinks/traversal, then verify strict containment | Raw prefix comparisons can confuse sibling paths and symlink targets. [CITED: `https://elixir.hexdocs.pm/1.18.3/File.html`; source context D-07] |
| JSON/Markdown escaping | Ad hoc JSON interpolation | Existing OTP JSON encoder; explicit markdown escaping | Avoid malformed schema and an unnecessary dependency. [CITED: `docs/adr/0007-version-floors.md`, `docs/adr/0018-dependency-budget.md`; ASSUMED for exact encoder API details]

**Key insight:** The critical risks are boundary mismatches: rendered markup that differs between consumers, citation claims detached from the pinned excerpt, filesystem path checks before symlink resolution, and accidentally expanding the fixed selector into a general interface. Keep each as a pure boundary with one negative control. [INFERENCE from ADRs 0004/0010/0022 and D-01/D-07]

## Common Pitfalls

### Pitfall 1: Duplicate renderer implementation
**What goes wrong:** Canvas and bundle show subtly different content.  
**Why it happens:** Keeping current `scenario_content/1` and building a second bundle-only template.  
**How to avoid:** Extract the current HEEx once and have both consumers call the same seam.  
**Warning signs:** Two independently maintained templates or differing golden/Canvas text. [CITED: `docs/adr/0022-static-export-v1x.md`; VERIFIED: `lib/fablebook/book_live.ex:457-499`]

### Pitfall 2: Unsupported selection reaches code dispatch
**What goes wrong:** Malformed CLI input can select dynamic code or create atoms.  
**Why it happens:** Turning supplied strings into function/module atoms.  
**How to avoid:** Resolve against the compiled Catalog exact-string IDs and fail closed before invocation.  
**Warning signs:** `String.to_atom`, `Module.concat` fed from args, `apply/3` using a value derived from input. [CITED: `docs/adr/0004-no-eval-no-new-atoms.md`; VERIFIED: `lib/fablebook/catalog.ex:43-64`]

### Pitfall 3: Path prefix/symlink escape or partial output
**What goes wrong:** An apparently in-root path writes outside the approved ignored directory or leaves partial artifacts after an error.  
**Why it happens:** Validating raw user text or resolving only the final path when it does not yet exist.  
**How to avoid:** Resolve relative `--out` against cwd, canonicalize existing ancestors and the destination, reject symlink/traversal escapes, check containment before side effects, and define safe replacement/staging behavior. [CITED: `https://elixir.hexdocs.pm/1.18.3/File.html`; 09-CONTEXT.md D-07]
**Warning signs:** Validation after `mkdir_p`, `Path.expand` without symlink checks, or write-as-you-render.

### Pitfall 4: Bundle leaks incidental runtime context
**What goes wrong:** Absolute host paths, environment secrets, CSRF/session tokens, or other volatile values end up in artifacts and break determinism.  
**Why it happens:** Serializing whole assigns, Plug.Conn/session values, raw exception text or environment maps.  
**How to avoid:** Construct bundle structs only from explicit approved fields; redact synthetic canaries; render with deterministic globals; keep error output generic. [CITED: `docs/adr/0010-llm-context-bundle.md`; context D-08]
**Warning signs:** Artifacts contain cwd/home strings, `*_SECRET*` canaries, `csrf-token`, `data-phx-*`, timestamps or random CSP nonces.

### Pitfall 5: Incorrectly claiming source proof or component Contract
**What goes wrong:** A citation table implies unverified Scenario data is source-grounded, or bundle invents a component Contract from HTML.  
**Why it happens:** Treating rendered appearance as component declaration or source citation description as an independently verified excerpt.  
**How to avoid:** Tie each claim to verified manifest citation identifiers and report missing evidence explicitly; investigate contract declarations before choosing representation. [VERIFIED: `hosts/operator/storybook/operator_book.ex:20-50`, `08-LOGISTIFY-SOURCE.json:1-34`; context Discretion]
**Warning signs:** Contract fields synthesized from tags/classes or citation rows lacking the locked repo/revision/path/pointer.

## Contract Representation: Planning Checkpoint

The current compiled Story metadata records id, function, arity and a generic metadata map; the displayed Scenario returns only id/title/status/summary/facts/actions/citations, and `scenario_content/1` formats that data without a component declaration. [VERIFIED: `lib/fablebook/story.ex:18-34`, `hosts/operator/storybook/operator_book.ex:24-50`, `lib/fablebook/book_live.ex:457-499`]

Current source excerpt, quoted verbatim: `scenario = %{ id: Atom.to_string(name), function: name, arity: length(args), metadata: Map.new(metadata) }`. [VERIFIED: `lib/fablebook/story.ex:20-27`]

No inspected Phase 8 source in this slice declares a component `Contract`; therefore its representation remains unresolved, not a verified absence in every repository location. Planner should assign a bounded source-of-truth investigation first. If no existing declared contract is found, keep the source gap visible and propose one minimal explicitly declared representation for owner/phase approval; do not infer it from HTML. [ASSUMED]

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / Mix | Host Mix task, rendering and tests | ✓ | Elixir 1.20.4, OTP 29; project floor Elixir 1.18 | — |
| Existing deps/build tree | Operator host compile/test | ✓ | `_build/operator_host` and root `deps` present | Run locked dependency setup if absent |
| Node | None | Not required | Present in environment, unused | — |
| Browser/Playwright | Explicitly out of scope | Not required | — | Browser checks are `not-run` |
| Pinned source cache | Citation check | Not confirmed in this audit | — | `bin/fetch_brand_sources`, then `bin/verify_logistify_source --check-pinned` |

Environment probes confirmed the installed runtime and build/dependency directories; source-cache availability was not probed. [VERIFIED: command output; `hosts/operator/README.md:14-28`]

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit (existing operator host tests) [VERIFIED: `hosts/operator/test/operator_host_test.exs:1-3`] |
| Config file | Existing host `mix.exs`; add no new framework [VERIFIED: `hosts/operator/mix.exs:1-16`] |
| Quick run command | `cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs` [ASSUMED: proposed test path] |
| Full suite command | `cd hosts/operator && MIX_ENV=test mix test` [ASSUMED: standard project invocation] |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| BND-01 | Only exact compiled identity succeeds; unknown ID rejected with no input-derived atom/eval | unit/security | `cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs` | No — plan test |
| BND-02 | Situation, declared Contract state, sanitized markup, verified citations and `not-run` browser status appear | unit/golden | same | No — plan test; Contract source investigation first |
| BND-03 | Bundle markup matches Canvas renderer; Canvas routing/navigation wrapper remains | renderer seam + host integration | `cd hosts/operator && MIX_ENV=test mix test test/operator_host_test.exs` | Existing host suite; add focused assertion |
| BND-04 | Same inputs produce byte-identical Markdown/JSON; changed Scenario value changes digest; golden shape | property/unit | `cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs` | No — plan test/golden |
| BND-05 | Sensitive synthetic markers absent; traversal/symlink escape writes rejected; dev/test only; prod exclusion remains | security + script | `bin/verify_operator_host_prod` plus focused host tests | Existing prod script; bundle tests new |

### Sampling Rate
- **Per task commit:** focused host ExUnit test file and `bin/verify_logistify_source --check-pinned`.
- **Per wave merge:** operator host test suite and production-boundary script.
- **Phase gate:** exact pinned-source check, bundle deterministic/golden tests, operator-host tests, and existing clean production/reachable-mount controls pass; hosted CI remains required at delivery.

### Wave 0 Gaps
- [ ] Add focused host bundle test(s) and text golden for `BUNDLE.md` / `bundle.json` shape.
- [ ] Resolve declared Contract source before settling the expected golden content.
- [ ] Add negative tests for traversal, symlink escape, redaction canaries, and unsupported identity.

These are planning recommendations; current tests are present for Canvas facts/citations, but no bundle test exists. [VERIFIED: `hosts/operator/test/operator_host_test.exs:136-155`; ASSUMED for new test path]

## Security Domain

Security enforcement is enabled at ASVS level 1 by `.planning/config.json`. [VERIFIED: `.planning/config.json` read this session]

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | Local development command has no auth/session consumer. [INFERENCE from local CLI scope] |
| V3 Session Management | yes, exclude | Never serialize session or CSRF-bearing Canvas host context into artifacts. [CITED: `docs/adr/0010-llm-context-bundle.md`] |
| V4 Access Control | yes | Environment gate; refuse production invocation and output beyond approved directory. [CITED: context D-07/D-08; VERIFIED: `hosts/operator/mix.exs:30-38`] |
| V5 Input Validation | yes | Exact allowlisted identity strings and canonical path containment; no dynamic dispatch. [CITED: `docs/adr/0004-no-eval-no-new-atoms.md`; `https://elixir.hexdocs.pm/1.18.3/File.html`] |
| V6 Cryptography | yes, narrow | Use OTP SHA-256 for render digest if schema requires; do not add custom crypto or expose tokens. [CITED: `docs/adr/0010-llm-context-bundle.md`; ASSUMED on exact digest fields] |

### Known Threat Patterns for Elixir/Phoenix local bundle

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| CLI input converted to atom/module or evaluated | Elevation of privilege | Fixed ID allowlist through Catalog; no eval/input-derived atoms. [CITED: `docs/adr/0004-no-eval-no-new-atoms.md`] |
| Path traversal or symlink escapes approved root | Tampering | Canonical containment before creating/replacing files; test both existing and missing destinations. [CITED: context D-07; `https://elixir.hexdocs.pm/1.18.3/File.html`] |
| Artifact spills host/env/session data | Information disclosure | Explicit field projection plus synthetic secrets/paths/CSRF redaction tests. [CITED: `docs/adr/0010-llm-context-bundle.md`] |
| Dev-only operator routes/story enter production | Elevation of privilege | Retain clean prod build, no story beams/routes, and reachable-mount negative control. [VERIFIED: `bin/verify_operator_host_prod:49-85`] |
| Bundle digest omits content changes | Tampering / repudiation | Digest canonical render bytes, test digest change using changed Scenario value. [CITED: context D-06] |

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Private Canvas-only `scenario_content/1` | Shared pure `Fablebook.Render.render/3` for Canvas and bundle | ADR 0022 specified seam in phase 2; extraction not yet implemented in this checkout | Reuse presentation output and keep consumer differences in host wrappers/serialization. [CITED: `docs/adr/0022-static-export-v1x.md`; VERIFIED: `lib/fablebook/book_live.ex:457-499`] |
| General multi-scope bundle capture | Fixed local no-browser Scenario bundle | Phase 9 context, 2026-11-26 | Prove a narrow consumer path without activating deferred browser/general selector scope. [CITED: `.planning/phases/09-generate-the-fixed-scenario-bundle/09-CONTEXT.md`] |

**Deprecated/outdated:** A bundle-only renderer is out of bounds for this phase because it duplicates the Canvas presentation path. [CITED: D-03]

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | A dedicated bounded Contract investigation/checkpoint is the safest response if no declaration is found in current app/metadata sources. | Summary, Contract Representation | Could create an extra owner decision or delay golden content. |
| A2 | Suggested test file paths and standard `mix test` commands fit the host project's existing layout. | Validation Architecture | Plan may need to adjust test path/command to existing host config. |
| A3 | Explicit allowlisted serializer fields plus canonical staging/replacement will satisfy redaction and atomicity expectations without extra dependencies. | Architecture Patterns | Existing destination edge behavior may require a different safe strategy. |
| A4 | The installed host lock resolves the declared compatible LiveView range to the intended reviewed version. | Standard Stack | Recheck against host lock before implementation if exact version is needed. |

## Open Questions

1. **What is the declared component Contract for this fixed Scenario?**
   - What we know: current Story metadata records `id`, `function`, `arity`, and `metadata`; selected map is plain display data. [VERIFIED: `lib/fablebook/story.ex:20-27`, `hosts/operator/storybook/operator_book.ex:24-50`]
   - What's unclear: where a declared component contract exists for the presentational operator content, if anywhere.
   - Recommendation: assign a source-of-truth scan first; if absent, make the smallest explicit declaration required by BND-02 without deriving it from rendered markup.

2. **What output replacement semantics should a repeat run use when the destination already exists?**
   - What we know: output must remain within the ignored root build path and identical inputs must produce byte-identical files. [VERIFIED: `.gitignore:1-3`; CITED: context D-06/D-07]
   - What's unclear: whether to replace a dedicated scenario directory atomically or reject nonempty targets.
   - Recommendation: decide in implementation around safe staging and no partial sensitive output; include a repeated-run test.

## Sources

### Primary (HIGH confidence)
- `Fablebook.Catalog` and compiled Story source: exact ID resolution and metadata shape (`lib/fablebook/catalog.ex`, `lib/fablebook/story.ex`).
- Phase 8 Scenario and source manifest (`hosts/operator/storybook/operator_book.ex`, `.planning/milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-LOGISTIFY-SOURCE.json`).
- Production guard script (`bin/verify_operator_host_prod`).
- Accepted ADRs 0001, 0002, 0003, 0004, 0006, 0008, 0010, 0014, 0018, 0021, 0022, 0027 and the locked phase context.

### Secondary (MEDIUM confidence)
- [Mix.Task v1.18.0 documentation](https://mix.hexdocs.pm/1.18.0/Mix.Task.html) — local task module and argument contract.
- [Elixir File v1.18.3 documentation](https://elixir.hexdocs.pm/1.18.3/File.html) — relative-path behavior, `Path.expand/1`, `File.lstat/2`, and symlink observations.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — existing code and host project configuration specify Elixir/Mix/Phoenix and no new dependency.
- Architecture: HIGH — ADR 0022 and current Canvas integration agree on one shared renderer boundary.
- Pitfalls: HIGH — fixed identity, output root, redaction and production controls are explicit in context/ADRs and current code.

**Research date:** 2026-11-30  
**Valid until:** 2026-12-30

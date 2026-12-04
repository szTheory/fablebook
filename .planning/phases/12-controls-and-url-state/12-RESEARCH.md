# Phase 12: Controls and URL State - Research

**Researched:** 2026-12-04  
**Domain:** Elixir/Phoenix LiveView controls, URL state and safe generated source  
**Confidence:** MEDIUM

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Derive controls from compiled Scenario declarations: boolean, integer, float and string inputs; a select for declared `values:`; compiled presets for complex values. Put the controls in the Inspector's Attrs area for the selected Scenario in the single-Scenario Playground. Do not turn Unstoried component rows or the reflection-failure fallback into a general editor.
- **D-02:** Apply valid edits immediately to the Canvas and URL. Group a rapid text-entry burst into one browser history step; discrete select, toggle and preset changes each get a step. Restoring a Scenario is its own history step, so Back can recover the overrides it clears. Back and Forward restore the exact URL state.
- **D-03:** If a typed value is invalid, keep the entered text visible and show an inline typed error. Keep the Canvas and URL at the last valid value until the input is corrected.
- **D-04:** Enforce the `o` limit of 2 KiB. If its payload is oversized or malformed, reject the whole override set atomically; never apply a partial set. Keep the selected Scenario open at its base values and show an inline typed error with a clear or Restore scenario action. Do not redirect or silently discard the bad value.
- **D-05:** Round-trip the selected Scenario and the CTRL-03 URL parameters: `o`, `vw`, `frame`, `scheme`, `theme`, `direction`, `dir`, `locale`, `motion`, `zoom`, `twin` and `check`. Reload, Back and Forward must reproduce the URL's valid view state.
- **D-06:** Copy as scenario produces Elixir text for a Draft Scenario with the selected valid overrides and a TODO `desc`. Use the existing `desc` field; where user-facing wording is needed, say “case” and avoid “situation,” following the owner's higher-priority vocabulary direction. Copy typed and compiled values only; do not evaluate code, create atoms from input, or write files. Follow the existing clipboard convention and give copy feedback.
- **D-07:** Keep SEC-01's checks at the real URL and control boundaries, including arbitrary `handle_params` input, XSS escaping, Credo-ban mutation proofs, and the required Muex floors for Cast and URLState. Do not weaken the security or delivery gates.

### the agent's Discretion
- Choose the internal Cast and URLState API, exact control markup, and an accessible error presentation consistent with these decisions.
- Prefer the existing Phoenix/LiveView stack and dependencies. Follow the closed error catalogue and the cheapest-boundary testing strategy; do not add a dependency or broaden this phase to the full long-term UI catalog design.

### Deferred Ideas (OUT OF SCOPE)
None — discussion stayed within the approved Phase 12 scope.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| CTRL-01 | An author can edit Scenario attributes using controls derived from declared metadata: boolean, integer, float and string inputs, a select for declared `values:`, and compiled presets for complex attributes. Invalid values return typed errors instead of crashing. [VERIFIED: `.planning/REQUIREMENTS.md:13-13`] | Cast against compiled declarations; normalize select values to declared terms; return closed typed errors. |
| CTRL-03 | The selected view state round-trips through the URL and reload, including the Scenario, `o` overrides capped at 2 KiB, `vw`, `frame`, `scheme`, `theme`, `direction`, `dir`, `locale`, `motion`, `zoom`, `twin` filter and `check`; browser Back restores the prior view. [VERIFIED: `.planning/REQUIREMENTS.md:14-14`] | URI codec plus LiveView patch/history path and one validated URLState decoder. |
| CTRL-06 | From an edited control, an author can copy Elixir text for a Draft Scenario containing the overridden attributes and a TODO situation. The text uses values from typed controls, creates no atoms, and is not written to disk. [VERIFIED: `.planning/REQUIREMENTS.md:15-15`] | Fixed serializer for values accepted by Cast or compiled presets; D-06 clarifies `desc` and user-facing “case.” |
| SEC-01 | The application does not call `Code.eval*`, compile EEx/HEEx at runtime, or call `String.to_atom` on input. Credo bans enforce these boundaries, and property and mutation-proven tests demonstrate that hostile URL and control input cannot bypass them. [VERIFIED: `.planning/REQUIREMENTS.md:19-19`] | ADR 0004 and D-07 require atom/eval/XSS properties, Credo bans and mutation-proven coverage at actual URL/control boundaries. |
</phase_requirements>

## Summary

Use a pure Cast module and a pure URLState module, integrating them only through the selected Scenario path in `BookLive.handle_params/3` and a distinct Scenario control event. Today `handle_params/3` stores params/URI and delegates route assignment; `catalog_component_preview` is narrowly limited to reflection-failure fallback controls. Do not broaden that event into Scenario editing. [VERIFIED: `lib/fablebook/book_live.ex:29-34,65-97,546-556`]

Keep editable draft strings separate from accepted typed overrides. A failed cast leaves the draft visible and preserves the last valid values used by Canvas and URL. Decode and validate every `o` item into temporary state before committing; reject the entire set if any item is bad, leaving the selected Scenario at base values with its recovery error/action. [VERIFIED: CONTEXT D-03–D-04]

**Primary recommendation:** Treat compiled declarations as the closed capability list. Normalize all event and URL strings to declared values before render, encode, or copy. Reuse the existing Phoenix stack, keep all errors typed, and test through the real callback/event boundary. [VERIFIED: `lib/fablebook/story.ex:145-157`, `lib/fablebook/catalog.ex:734-746`; CONTEXT D-01, D-07]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Cast control and declared choices | API / Backend (LiveView process) | Browser / Client | Server owns typed values; browser submits untrusted strings. [VERIFIED: `lib/fablebook/book_live.ex:65-97`] |
| Decode/encode view URL | API / Backend (LiveView process) | Browser / Client | Server validates params; patch navigation updates URL/history and re-enters `handle_params`. [VERIFIED: `lib/fablebook/book_live.ex:29-34`; CITED: https://phoenix-live-view.hexdocs.pm/Phoenix.LiveView.html] |
| Render validated state | API / Backend | Host Canvas | Existing `Render.prepare/2` and shared renderer are the integration seam. [VERIFIED: `lib/fablebook/render.ex:93-115`, `lib/fablebook/book_live.ex:914-926`] |
| Copy Draft text | API / Backend generates; Browser clipboard copies | — | Fixed source template plus allowlisted values; no file write/eval. [VERIFIED: CONTEXT D-06] |

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Elixir `URI`, `Integer`, `Float` | Existing runtime; project constraint `~> 1.18` | Query codec and scalar parsing | Standard library, no new package. Integer.parse returns an unconsumed remainder, so require empty remainder. [VERIFIED: `mix.exs:8-11`; CITED: https://hexdocs.pm/elixir/URI.html, https://hexdocs.pm/elixir/Integer.html] |
| Phoenix LiveView | Locked `1.2.14` | `handle_params`, form events, `push_patch` | Existing dependency; patch updates same-LiveView URL and history. [VERIFIED: `mix.exs:42-46`, `mix.lock:18`; CITED: https://phoenix-live-view.hexdocs.pm/Phoenix.LiveView.html] |
| Phoenix Component / HEEx | Existing Phoenix dependency | Controls, errors and visible text | HEEx interpolation escapes special values; keep request text out of `raw`. [VERIFIED: `mix.exs:42-46`; CITED: https://hexdocs.pm/phoenix/components.html] |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `Phoenix.LiveView.JS` / `phx-change` | Locked LiveView `1.2.14` | Patch and typed input delivery | Same-LiveView URL updates and form events; choose history replacement explicitly. [VERIFIED: `mix.lock:18`; CITED: https://phoenix-live-view.hexdocs.pm/js-interop.html, https://phoenix-live-view.hexdocs.pm/bindings.html] |
| `Fablebook.Error` | In-repo | Typed errors | Use existing closed error catalogue; it includes `:cast_failed` and `:state_too_large`. [VERIFIED: `docs/domain/DOMAIN-MODEL.md:72-79`] |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Elixir URI functions | New query package | New dependency/review surface without need; context says prefer existing deps. [CITED: https://hexdocs.pm/elixir/URI.html; CONTEXT discretion] |
| Safe fixed serializer | Eval or generic `inspect/1` of arbitrary terms | Eval is prohibited; Inspect does not guarantee valid Elixir syntax for every term. Use an explicit safe value grammar. [VERIFIED: `docs/adr/0004-no-eval-no-new-atoms.md`; CITED: https://hexdocs.pm/elixir/Kernel.html#inspect/2] |

**Installation:** None. Reuse existing project dependencies. [VERIFIED: `mix.exs:42-50`]

## Architecture Patterns

### System Architecture Diagram

```mermaid
flowchart LR
  Browser[Control text and URL] -->|untrusted strings| LiveView[BookLive]
  LiveView --> URLState[Decode and validate]
  LiveView --> Cast[Cast against declarations]
  Declarations[Compiled Story metadata] --> Cast
  Declarations --> URLState
  Cast -->|typed value or error| LiveView
  URLState -->|whole state or error| LiveView
  LiveView -->|valid values| Render[Shared Render path]
  LiveView -->|valid compiled values| Draft[Fixed serializer]
  Draft --> Clipboard[Browser clipboard]
  Render --> Canvas[Host Canvas]
  URLState -->|patch/history| Browser
```

### Recommended Project Structure

```text
lib/fablebook/
├── controls/cast.ex   # typed validation against declarations
├── url_state.ex       # bounded URL codec and state validation
├── book_live.ex       # callback/event integration
└── render.ex          # shared renderer, validated values only
```

The existing paths `book_live.ex` and `render.ex` are verified; exact new paths are recommendations. The domain model assigns Controls/Cast and URLState to one bounded context. [VERIFIED: `docs/domain/DOMAIN-MODEL.md:83-97`; ASSUMED for exact new file paths]

### Pattern 1: Strict Cast from compiled declarations

Resolve a control name against trusted compiled metadata first. Parse only the declared scalar type; for `values:` compare input strings against trusted declared values and return the declared term. Require full numeric input, enforce per-type byte limits, and return typed errors for all invalid input. ADR 0004 explicitly requires select matching against declared values and size caps. [VERIFIED: `docs/adr/0004-no-eval-no-new-atoms.md`; CONTEXT D-01, D-03]

```elixir
def cast_integer(text) when is_binary(text) do
  case Integer.parse(text) do
    {value, ""} -> {:ok, value}
    _ -> {:error, Fablebook.Error.new(:cast_failed, "Enter a whole number")}
  end
end
```

The project error catalogue includes `:cast_failed`; Integer.parse may return a parsed prefix plus remainder, so require the empty remainder. [VERIFIED: `docs/domain/DOMAIN-MODEL.md:76-79`; CITED: https://hexdocs.pm/elixir/Integer.html#parse/2]

For float, boolean and string values use explicit full-input rules; strings remain bounded. For complex values, accept only a compiled preset identifier and return its precompiled value. [ASSUMED: exact lexical policy for these types; constrained by CONTEXT D-01 and ADR 0004]

### Pattern 2: Atomic URLState decode at `handle_params/3`

Normalize the fixed URL keys, validate selection and globals against compiled Book metadata, then cast all overrides against the selected Scenario. Commit one complete normalized state only on success. On malformed/oversized `o`, keep base Scenario and typed error/action; do not redirect or silently drop it. [VERIFIED: `lib/fablebook/book_live.ex:29-34`; CONTEXT D-04–D-05]

`URI.decode_query/3` returns binary keys and values. Where duplicate-key rejection matters, use pair iteration instead of accepting ambiguous collapsed values. Bound the raw and decoded `o` payloads before expensive parsing; reject unknown/duplicate names. Request keys stay binaries and match known declarations—never convert input to atoms. [CITED: https://hexdocs.pm/elixir/URI.html; VERIFIED: `docs/adr/0004-no-eval-no-new-atoms.md`]

### Pattern 3: Push history boundaries, replace within typing bursts

Use `push_patch` or `JS.patch` for same-LiveView navigation; `replace` selects replacing the current history entry or creating a new one, and patching re-enters `handle_params`. Push the first accepted typing change in a burst; replace subsequent values in that burst. Select/toggle/preset and Restore each push a distinct step. [CITED: https://phoenix-live-view.hexdocs.pm/Phoenix.LiveView.html, https://phoenix-live-view.hexdocs.pm/js-interop.html; VERIFIED: CONTEXT D-02]

`phx-debounce` limits event frequency; history grouping remains an explicit product policy. Test several typed changes, idle/blur, a later separate edit, discrete action, Restore, Back and Forward. [CITED: https://phoenix-live-view.hexdocs.pm/bindings.html; ASSUMED: exact burst state machine]

### Pattern 4: Draft text from an allowlisted grammar

Generate from fixed source fragments and values accepted by Cast or compiled presets. Use compiled names only. Do not treat generic `inspect/1` as a safe code serializer: official docs warn its output is not necessarily valid Elixir. Reject unsupported terms; never parse/evaluate/compile the generated result or write it to disk. [VERIFIED: `docs/adr/0004-no-eval-no-new-atoms.md`; CITED: https://hexdocs.pm/elixir/Kernel.html#inspect/2; CONTEXT D-06]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| URL query escaping | Custom percent encoder/parser | Elixir `URI.encode_query`, `decode_query`, `query_decoder` | Standard library covers query form encoding; decoded data still needs validation. [CITED: https://hexdocs.pm/elixir/URI.html] |
| LiveView history | Direct browser history mutation | `push_patch` / `JS.patch` with explicit replace policy | Patch synchronizes URL and invokes `handle_params`. [CITED: https://phoenix-live-view.hexdocs.pm/Phoenix.LiveView.html] |
| Arbitrary input to code | Sanitizer then eval, source parsing or input-derived atoms | Closed Cast and fixed Draft serializer | ADR 0004 rejects runtime eval and atoms from input. [VERIFIED: `docs/adr/0004-no-eval-no-new-atoms.md`] |
| HTML escaping | Handwritten escaping or raw user content | Escaped HEEx interpolation | HEEx already escapes special values. [CITED: https://hexdocs.pm/phoenix/components.html] |

**Key insight:** Keep draft strings (possibly invalid) apart from accepted typed overrides (the only values rendered, serialized to URL or copied). [VERIFIED: CONTEXT D-03]

## Common Pitfalls

1. **Prefix parse:** `Integer.parse/1` and `Float.parse/1` can leave a suffix; require full consumption and test malformed tails. Otherwise `42junk` could become `42`. [CITED: https://hexdocs.pm/elixir/Integer.html]
2. **Partial `o` apply:** Parse/cast into a temporary result, then commit all at once. A bad later key must not leave earlier overrides visible. [VERIFIED: CONTEXT D-04]
3. **Size checked too late:** Encoded input can exceed decoded size; duplicate keys can become ambiguous. Check raw and decoded payload sizes, reject duplicates, and define exact 2 KiB accounting. CONTEXT does not specify whether the cap is raw or decoded. [CITED: https://hexdocs.pm/elixir/URI.html; ASSUMED on exact accounting]
4. **Debounce mistaken for history grouping:** Rate limiting does not by itself group multiple edits into one Back step. Make burst closure explicit. [CITED: https://phoenix-live-view.hexdocs.pm/bindings.html; ASSUMED for burst implementation]
5. **XSS through control values/errors:** Use escaped HEEx interpolation; never `raw` user text. Exercise hostile input at rendered URL/control boundaries. [CITED: https://hexdocs.pm/phoenix/components.html; VERIFIED: CONTEXT D-07]
6. **Generic Inspect output copied as code:** Inspect may produce diagnostic/non-source notation for some terms; use a closed serializer and do not execute generated output. [CITED: https://hexdocs.pm/elixir/Kernel.html#inspect/2, https://hexdocs.pm/elixir/Inspect.html]
7. **Testing only helpers:** Pair pure properties with LiveView tests that invoke actual `handle_params` and control events; assert rendered safety and atom-count invariance after warm-up. [VERIFIED: CONTEXT D-07; `lib/fablebook/book_live.ex:29-34,65-97`; ADR 0014]

## Code Examples

### URL patch mechanics

```elixir
{:noreply, Phoenix.LiveView.push_patch(socket, to: local_path, replace: replace?)}
```

Use a path assembled from the existing route and validated state, never an arbitrary request URL. Patch supports same-LiveView URL/history updates and calls `handle_params/3`. [CITED: https://phoenix-live-view.hexdocs.pm/Phoenix.LiveView.html]

### Fixed URL vocabulary

The keys are exactly: “`o`, `vw`, `frame`, `scheme`, `theme`, `direction`, `dir`, `locale`, `motion`, `zoom`, `twin` and `check`.” [VERIFIED: `.planning/phases/12-controls-and-url-state/12-CONTEXT.md:24-24`]. Canonical globals include `vw` values `320`, `375`, `768`, `1280`, `1440`, `fill` or px; `scheme` `light`, `dark`, `system`; `dir` `ltr`, `rtl`; `motion` `full`, `reduce`, `off`; and `frame` `none`, `phone`, `tablet`, `laptop`, `desktop`. [CITED: `docs/research/UX-DESIGN.md:177-193`]

## Project Constraints (from AGENTS.md)

- Never use runtime eval, runtime EEx/HEEx compilation, or atoms created from input; preserve the Credo bans. [VERIFIED: `CLAUDE.md` Non-negotiables; ADR 0004]
- Reuse existing Phoenix/LiveView dependencies; a new dependency needs an ADR. [VERIFIED: `CLAUDE.md` Non-negotiables; CONTEXT discretion]
- Keep scope to CTRL-01, CTRL-03, CTRL-06 and SEC-01; no persistence, arbitrary code, file writes, general Journey authoring, publication, release, deployment or wider guard closure. Preserve guard aggregate open, Walking Skeleton blocked, SEC-01/SEC-04 Pending and local `act` no-retry stop. [VERIFIED: CONTEXT Phase Boundary; `.planning/STATE.md` Active Handoff]
- Use canonical product terms and place controls in Inspector Attrs; do not generalize fallback controls. [VERIFIED: `GLOSSARY.md`; CONTEXT D-01]
- Keep contract tests separate from implementation PR changes as ADR 0021 requires. [VERIFIED: `CLAUDE.md` Non-negotiables; ADR 0014]

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit; existing tests are under `test/fablebook/*_test.exs`. [VERIFIED: `test/fablebook/catalog_test.exs`] |
| Properties | ADR 0014 names StreamData for cast/URL round-trip and arbitrary no-atom checks. [CITED: `docs/adr/0014-testing-strategy.md`] |
| LiveView | LiveViewTest/PhoenixTest for navigation, control updates, URL patch/back and reconnect behavior. [CITED: ADR 0014] |
| Mutation | Muex floors for Cast/URLState, per D-07. [CITED: ADR 0014; VERIFIED: CONTEXT D-07] |
| Commands | Use existing project CI commands after planning; no test command was run in this research task. [VERIFIED: `mix.exs:51-61`; task scope] |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| CTRL-01 | Strict typed casts, invalid draft retained, last valid render unchanged | Unit/property + LiveView | Existing project ExUnit CI lane | Phase-specific tests not yet present |
| CTRL-03 | URL round-trip, 2 KiB atomic rejection, reload and history | Property + LiveView/browser | Existing project ExUnit and browser lanes | Phase-specific tests not yet present |
| CTRL-06 | Generated Draft has only accepted overrides and TODO `desc`; no eval/write | Unit + LiveView copy behavior | Existing project ExUnit CI lane | Phase-specific tests not yet present |
| SEC-01 | No new atoms, ban enforcement, XSS corpus escaped through callback/control paths | Property + contract/mutation + LiveView | Existing CI and pinned Muex floor lane | Extend/add phase-specific boundary tests and floors |

### Sampling Rate

- Per task: focused tests for touched Cast/URLState or LiveView contracts.
- Per wave: existing core test/CI lane.
- Phase gate: required CI, security review and exact-head evidence. Research ran no tests or app runtime.

### Wave 0 Gaps

- Add Cast and URLState round-trip/arbitrary-input properties.
- Cover real callback and control event input: atomic rejection, valid state, typed error retention, Canvas/URL synchronization, copy output, XSS and atom count after warm-up.
- Cover grouped typing, discrete actions, Restore and Back/Forward; use browser history coverage if unit LiveView tools cannot observe it.
- Add negative Credo-ban/mutation-proven checks and required Cast/URLState Muex floors.

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | No auth behavior in scoped phase. [ASSUMED from phase scope] |
| V3 Session Management | no | No session lifecycle change. [ASSUMED from phase scope] |
| V4 Access Control | no | No authorization model change. [ASSUMED from phase scope] |
| V5 Input Validation | yes | Declaration allowlist, strict Cast, fixed URL keys, size caps and atomic failure. [VERIFIED: ADR 0004; CONTEXT D-01–D-04; CITED: https://asvs.owasp.org/] |
| V6 Cryptography | no | No cryptographic mechanism introduced. [ASSUMED from phase scope] |

### Known Threat Patterns

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Request string converted to atom | Denial of Service | Keep keys/values binary and compare against precompiled declarations; retain Credo and atom-count proofs. [VERIFIED: ADR 0004] |
| Partial override application | Tampering | Decode and cast to temporary state, then atomically commit. [VERIFIED: CONTEXT D-04] |
| User text inserted as markup | Tampering | HEEx escape and hostile XSS tests at actual render boundary; no raw request text. [CITED: https://hexdocs.pm/phoenix/components.html] |
| Draft text executed or compiled | Elevation of Privilege | Generate output only; no parse/eval/compile or file write. [VERIFIED: ADR 0004; CONTEXT D-06] |
| Large or nested untrusted payload | Denial of Service | Apply size limits before parsing; only accept declared scalar types and compiled preset references. [VERIFIED: ADR 0004; CONTEXT D-04] |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Exact `o` nested format is not fixed in context; a deterministic string-key codec should be selected. | URLState | May conflict with an existing canonical codec. |
| A2 | Cap should be enforced on both raw encoded and decoded payload; exact 2 KiB accounting is not specified. | Pitfalls | Boundary tests could differ from intended byte definition. |
| A3 | Typing burst needs an explicit idle/blur boundary. | History | Incorrect grouping merges separate edits or creates too many Back steps. |
| A4 | Float parsing needs full-consumption and finite/range rules. | Cast | Malformed or non-finite values may enter state. |
| A5 | Authentication/session/access/cryptography do not change in scope. | Security | New behavior could change applicable ASVS areas. |

## Open Questions

1. **What is the canonical `o` grammar and size accounting?** UX research says “encoded overrides” and ≤2 KiB, but does not define raw/decoded accounting or duplicate behavior. Recommendation: deterministic bounded string-key encoding, reject duplicates/unknown names, validate all items before commit. [CITED: `docs/research/UX-DESIGN.md:177-193`; recommendation ASSUMED]
2. **What ends a rapid typing burst?** D-02 does not state idle or blur policy. Recommendation: start with the existing debounce cadence and explicitly verify blur/idle plus a later edit. [VERIFIED: CONTEXT D-02; CITED: https://phoenix-live-view.hexdocs.pm/bindings.html]

## Package Legitimacy Audit

**Audit date:** 2026-12-04. Muex is the existing ADR-approved mutation-testing tool; this audit verifies the current Hex release and the repository's test-lane fit. No package was installed and no tests or mutation runs were executed.

| Package | Registry | Age | Downloads | Source Repo | Verdict | Disposition |
|---------|----------|-----|-----------|-------------|---------|-------------|
| `muex` 0.13.1 | Hex | About 10 months since 0.1.0 was published on 2026-01-18 | 3,549 in the previous week; 38,238 total at the audit snapshot | [Oeditus/muex](https://github.com/Oeditus/muex) | `[CITED: official Hex metadata and Hex-linked upstream; no automated Hex verdict]` | Suitable to plan as the exact-pinned test-only dependency `{:muex, "== 0.13.1", only: :test, runtime: false}` under ADR 0018. |

The official [Hex package metadata](https://hex.pm/api/packages/muex) links the package to `Oeditus/muex`, lists MIT, reports 0.13.1 published on 2026-11-09, and shows 38,238 total downloads including 3,549 in the previous week at the audit snapshot. The [0.13.1 release metadata](https://hex.pm/api/packages/muex/releases/0.13.1) declares Elixir `~> 1.14` and one required dependency, Jason `~> 1.4`; the [Hex activity log](https://hex.pm/packages/muex/audit-logs) records the first 0.1.0 release on 2026-01-18. The upstream repository is MIT-licensed, not archived, and was pushed on 2026-11-09 ([repository](https://github.com/Oeditus/muex), [latest commit](https://github.com/Oeditus/muex/commit/1d04088dfa7859b11bf95a9e6bc42f43d1806bf6)). These sources establish package identity, current version, license and recent maintenance; they do not claim an independent security audit.

The GSD `package-legitimacy` seam accepts only npm, PyPI and crates, so it cannot return an automated Hex verdict. The attempted `--ecosystem hex` check rejected Hex as unsupported. A crates lookup is not relevant to a Hex package and is not used as evidence. This audit therefore records cited primary-source evidence rather than presenting an automated `OK`.

The exact pin is compatible with the accepted dependency policy: ADR 0018 allows Muex exactly pinned in test, and its Jason requirement remains a test-only transitive dependency when Muex is declared `only: :test, runtime: false`; it does not justify a direct Jason dependency or any production/runtime dependency. Muex's [official usage guide](https://muex.hexdocs.pm/usage.html) documents the `mix muex` task, scoped file selection, JSON reports and `--fail-at` threshold. The project-owned `test/mutation_floor.exs` and invocation still need to be added; Muex does not supply that project-specific floor contract.

**Target CI fit and Q3 resolution:** The checked-in core lane in `.github/workflows/ci.yml` uses `MIX_ENV=test`; `.github/actions/setup/action.yml` restores dependencies and runs `mix deps.get --check-locked`; the core lane then runs `mix ci`. The floor lane sets `FABLEBOOK_FLOOR=1`, installs the floor lock in test environment, and runs ExUnit. These workflows can resolve a `:test` dependency and run a mutation task once explicitly wired, but they currently contain no Muex invocation and no mutation-floor file. StreamData is already present in the project lock; its availability was not re-probed here. The package is suitable to plan at exact pin 0.13.1, while actual dependency resolution, mutation scoring and hosted CI evidence remain execution checks.

**Packages removed due to [SLOP] verdict:** none.
**Packages flagged as suspicious [SUS]:** none returned; the automated seam has no Hex support, so it provides no Hex classification.

## Sources

### Primary (HIGH confidence)

- `docs/adr/0004-no-eval-no-new-atoms.md` — typed declarations, no eval/input atoms and proof.
- `docs/adr/0013-workbench-ux.md` — URL state and Inspector principles.
- `docs/adr/0014-testing-strategy.md` — property, LiveView and mutation methods.
- `docs/adr/0016-telemetry-and-errors.md`, `docs/domain/DOMAIN-MODEL.md` — closed errors and telemetry constraints.
- Phase context, requirements and roadmap — approved bounds and D-01–D-07.
- `lib/fablebook/book_live.ex`, `story.ex`, `catalog.ex`, `component_info.ex`, `render.ex` — current boundary seams.

### Secondary (MEDIUM confidence)

- [Phoenix LiveView push_patch](https://phoenix-live-view.hexdocs.pm/Phoenix.LiveView.html), [JS interoperability](https://phoenix-live-view.hexdocs.pm/js-interop.html), and [bindings](https://phoenix-live-view.hexdocs.pm/bindings.html) — navigation/history and input rate limiting.
- [Elixir URI](https://hexdocs.pm/elixir/URI.html), [Integer](https://hexdocs.pm/elixir/Integer.html), [Kernel.inspect](https://hexdocs.pm/elixir/Kernel.html#inspect/2), [Inspect](https://hexdocs.pm/elixir/Inspect.html) — codecs, strict parsing, Inspect limits.
- [Phoenix Components/HEEx](https://hexdocs.pm/phoenix/components.html) — escaping.
- `docs/research/UX-DESIGN.md` — canonical URL key values and clipboard feedback.
- [Hex Muex 0.13.1 package metadata](https://hex.pm/api/packages/muex), [release metadata](https://hex.pm/api/packages/muex/releases/0.13.1), [official usage guide](https://muex.hexdocs.pm/usage.html), and [linked upstream repository](https://github.com/Oeditus/muex) — current package identity, version, requirements, license and supported mutation-task options.

## Metadata

**Confidence breakdown:**
- Standard stack: MEDIUM — dependency versions opened in project sources and framework behavior cited to official docs; no runtime probe.
- Architecture: HIGH — current callback/catalog/render seams and phase decisions read directly.
- Pitfalls: MEDIUM — security rules locked; exact URL grammar and burst closure remain unspecified.

**Research date:** 2026-12-04  
**Valid until:** 2027-01-03; reconfirm dependency versions when planning executes.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|-------------|-----------|---------|----------|
| Elixir / Mix | Cast, URLState and ExUnit implementation | yes | Elixir 1.20.4 / Mix 1.20.4 (observed with version commands) | none needed for research |
| Phoenix LiveView | URL patch and event path | locked in project files | 1.2.14 in `mix.lock` | use the existing project dependency |
| Muex | ADR 0014 Cast/URLState mutation floors | suitable for `MIX_ENV=test` in the core/floor workflows; no dependency or invocation exists yet | exact pin 0.13.1 proposed | no fallback; the accepted phase criterion requires the floors |

No application or test process was started. [Observed version-command output; `mix.lock:18`]

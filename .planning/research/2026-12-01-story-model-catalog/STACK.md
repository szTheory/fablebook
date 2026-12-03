# Technology Stack: Story Model and Catalog

**Project:** Fablebook — `story-model:1` (proposed global Phase 10)
**Researched:** 2026-12-01
**Confidence:** HIGH for declared dependencies, lockfiles and CI lanes; MEDIUM for whether the accepted future model needs additional support beyond current code.

## Recommended stack

**Recommendation:** Keep this implementation in the existing Elixir/Phoenix codebase and add no package dependency. The work is compile-time Elixir metadata, pure Catalog normalization, LiveView routing, and existing ExUnit contracts; the project already has all required runtime APIs. Component reflection, if included, should be a small in-repository adapter with a contract test, not a new discovery package.

### Core framework

| Technology | Version / floor | Purpose | Why |
|---|---|---|---|
| Elixir / OTP | Declared `~> 1.18`; current `.tool-versions`: Elixir 1.20.4-otp-29 / Erlang 29.1.2. Floor workflow is project-defined in `.github/actions/setup`; ADR 0007 records Elixir 1.18.5 / OTP 27.3.4.9. | Compile Story/Book modules, metadata callbacks, Catalog maps, Phoenix application integration. | Existing public API and compile-time story model are already implemented in Elixir. No code evaluation or generated runtime modules are needed. |
| Phoenix | Declared `>= 1.8.17 and < 2.0.0`; checked root core and floor lock both select 1.8.17. | Router macro, host pipeline integration. | Existing literal mount macro and host pipeline own the dev-only route boundary (`mix.exs:42-52`; `router.ex:23-56`). |
| Phoenix LiveView | Declared `>= 1.2.9 and < 2.0.0`; core lock selects 1.2.14; floor lock selects 1.2.9. | LiveView-based Book/Journey/Scenario navigation and Canvas. | Current BookLive and route params already consume Catalog metadata; both core and floor host checks exercise this path. |
| Phoenix HTML | Declared `~> 4.1`; core/floor locks select 4.4.0. | HEEx and safe HTML within BookLive/render path. | Already required by the existing UI; no new rendering stack is needed. |

### Runtime and development libraries

| Library | Version constraint | Purpose | Recommendation |
|---|---|---|---|
| `telemetry` | `~> 1.0`; root locks 1.4.2 | Existing Phoenix ecosystem telemetry and future Fablebook event spans. | Reuse the existing package if this scope emits Catalog events. Keep Fablebook emit-only and avoid attaching handlers per ADR 0016. |
| `nimble_options` | `~> 1.1`; core lock 1.2.0, floor lock 1.1.1 | Existing option/schema validation helper. | Reuse where appropriate; no separate schema/validation dependency is indicated by current requirements. |
| ExUnit | Ships with Elixir; CI uses warnings-as-errors. | Macro, Catalog, routing, component-adapter and lane contract tests. | Extend current host and library test projects; no test framework addition needed. |
| `bandit` (operator host only) | 1.15.0, `only: :dev` in isolated host project | Local loopback HTTP server for inspectable operator Book. | Keep host-only; it is not a Fablebook runtime dependency and not needed to implement Catalog. |
| `jason` (operator host dev/test only) | `~> 1.4`; isolated host lock 1.4.5 | Host-only JSON helper. | Do not add it to library dependencies. Root library policy uses Elixir stdlib `JSON`; bundle work already exists in the operator host. |
| `credo`, `dialyxir`, `ex_doc` | Existing dev/test tools | Static analysis, type checks, generated docs. | Use the existing checks and warning policy. |

## Compatibility and CI facts

**Observed current constraints:** `mix.exs:11,42-52` says Elixir `~> 1.18`, Phoenix `>= 1.8.17 and < 2.0.0`, LiveView `>= 1.2.9 and < 2.0.0`, Phoenix HTML `~> 4.1`, Telemetry `~> 1.0`, and Nimble Options `~> 1.1`. Current `.tool-versions` says Elixir 1.20.4 / OTP 29.1.2. The root locks select Phoenix 1.8.17 and LiveView 1.2.14 on core, while floor locks select Phoenix 1.8.17 and LiveView 1.2.9. The operator host has a separate lock/build path (`hosts/operator/mix.exs:4-18,24-52`).

`.github/workflows/ci.yml:43-52,74-87` runs operator-host bundle/navigation tests and production exclusion checks in both core and floor jobs; the floor job also compiles the core project with the floor lock. The broader product requirement mentions a `ComponentInfo` contract on floor/latest/canary, but no such adapter/test currently exists and current workflow does not expose a canary job in the inspected section. Do not infer canary support from the ADR alone.

**Compatibility policy reconciliation:** The full product register and ADR 0007 retain historical Phoenix 1.8.9 wording, but the later owner authorization INT-20261121-03 explicitly raised the Phoenix minimum and both core/floor locks to 1.8.17 for security. Current `mix.exs`, `mix.lock`, `mix.floor.lock`, Phase 8 roadmap and that intent agree. Preserve Phoenix >=1.8.17 and the existing lock pins in this milestone; do not roll them back to 1.8.9. Separately, the COMPAT-01 requirement still calls for the `ComponentInfo` contract on floor, latest and LiveView canary, but the inspected CI currently has only core/floor host lanes and no canary contract. Keep that gap visible for Phase 10 planning.

## Dependency decision

| Category | Recommendation | Alternative | Why not |
|---|---|---|---|
| Module discovery | Existing compile-time Book metadata / Elixir module references | Add runtime filesystem scan or a story loader | Runtime loading conflicts with compiled `.ex` architecture, production exclusion and no-eval rules. A loader adds dependency and weakens dev/test parity. |
| Component reflection | Small internal `Fablebook.ComponentInfo` adapter plus contract tests | External reflection/catalog library | The metadata surface is narrow and framework-version-sensitive. A local adapter is easier to pin, test across lanes and provide graceful fallback for. |
| Catalog cache | Rebuild pure Catalog at the LiveView boundary and measure | ETS, `:persistent_term`, or GenServer registry | ADR 0008 rejects these due to hot-reload invalidation/GC and supervision overhead; current process model is already zero extra processes. |
| Serialization / IDs | Elixir strings, atoms only for compiled function references, stdlib data structures | JSON/YAML schema library for Story declarations | Declarations are Elixir source and generated metadata is in-memory; parsing external config is outside this phase. The dependency policy bans YAML and JSON dependency additions. |
| Performance | ExUnit tagged proxy benchmarks or focused measurements using existing toolchain | New benchmark dependency in runtime/test closure | ADR 0015 has explicit proxy gates; any benchmark package belongs in the separate bench project if needed, not the runtime. |

The dependency policy is explicit: runtime dependencies are Phoenix, LiveView, Phoenix HTML, Telemetry and Nimble Options; new dependencies require an ADR; Fablebook favors copied/local small helpers over a new package (`docs/adr/0018-dependency-budget.md:5-22`). ADR 0015 already locates Benchee in a sibling bench Mix project, not runtime (`docs/adr/0015-performance-gates.md:22`).

## Installation

No dependency changes are recommended for `story-model:1`.

```bash
# Existing project commands; use the project’s current core/floor lane setup.
mix deps.get
mix ci

# Operator host integration path (separate host lock and dev server dependencies).
cd hosts/operator
MIX_ENV=test mix test test/operator_host_test.exs test/bundle_test.exs --warnings-as-errors
```

Those are existing commands and lane patterns, not checks run for this research task. Product intent defines separate `story-model:2` scope for the general render seam; this phase should not add render/control dependencies or browser tooling (`.planning/references/PRODUCT-ROADMAP.md:19-37`).

## Sources

- `mix.exs:7-52`, `.tool-versions`, `mix.lock`, `mix.floor.lock`.
- `hosts/operator/mix.exs:4-52`, `hosts/operator/mix.lock`.
- `.github/workflows/ci.yml:43-87`.
- `docs/adr/0007-version-floors.md`, `docs/adr/0018-dependency-budget.md`, `docs/adr/0008-catalog-discovery-and-ids.md`, `docs/adr/0015-performance-gates.md`, `docs/adr/0016-telemetry-and-errors.md`.
- `.planning/intent/sources/2026-11-21-03-authorize-phoenix-security-pin-update.md` (supersedes the historical Phoenix 1.8.9 floor wording with Phoenix >=1.8.17).
- Current implementation: `lib/fablebook/story.ex`, `lib/fablebook/catalog.ex`, `lib/fablebook/book_live.ex`, `lib/fablebook/router.ex`.

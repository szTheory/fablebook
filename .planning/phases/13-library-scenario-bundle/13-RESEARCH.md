# Phase 13: Library Scenario Bundle - Research

**Researched:** 2026-12-04
**Domain:** Elixir library (Mix task, pure-Elixir HTML tokenizer, redaction, output containment) promoted from a host-private v0.8 generator
**Confidence:** HIGH for repository facts (all probed or read this session); MEDIUM for redaction rule coverage and mutation-lane cost (unmeasured)

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Tokenizer and sanitizer**
- Vendored `Fablebook.HTML.Tokenizer` (`@moduledoc false`): a pure binary-pattern tokenizer, no regex, returning `{:ok, tokens} | {:error, reason}`. Tokens are `{:open, name, attrs, self_closing?}`, `{:close, name}`, `{:text, raw}` and `{:comment, raw}`, with a matching `serialize/1`. It fails closed on anything the HTML spec would recover from: stray `<`, `<!DOCTYPE`, CDATA, bogus comments, duplicate attributes and unterminated input. Names are ASCII-lowercased, entities are never decoded and text stays raw. It handles quoted `>` in attribute values, boolean attributes, void elements and raw-text elements, with byte and token caps. Reversibility: costly (vendored-over-gateway fixed by Q20; module internal, so token shape reversible until CANON-07, CORE-14 or UX-07 couple to it).
- Policy lives in a separate `@moduledoc false` module (`Fablebook.Bundle.Markup`): tag and attribute allowlists, dropping `id`, `data-phx-*`, csrf/session attributes and comments, dropping `on*` and `javascript:` values, whitespace-only gap collapse, balance and depth (64) checks, and canonical re-serialization. The tokenizer stays policy-free because later requirements reuse it.
- Canonical serialization is locked to byte parity with the v0.8 golden `hosts/operator/test/fixtures/bundles/failed_shipment.md`, including interior text whitespace and the 131_072-byte cap, and changes nothing else. Reversibility: one-way.
- `lazy_html` becomes a root test-only oracle dependency, with the ADR 0018 vendored-list amendment and a short ADR 0030 for the test dependency, following the ADR 0029 precedent. Oracle properties generate well-formed, balanced markup only, including `>`, `<` and quotes inside attribute values. Reversibility: costly (touches `mix.lock` and `mix.floor.lock`; fallback is to run the oracle from `hosts/operator/test`).

**Redaction and containment (SEC-04)**
- Two layers, redact then verify. Layer A is a pure `Fablebook.Bundle.Redact` over the assembled bundle data: every leaf string and key (situation, Contract text, citations, error details) plus tokenizer-level text nodes and decoded attribute values. Layer B runs after serialization over `BUNDLE.md`, every decoded string in `bundle.json` and the staged files. It rewrites nothing; any detector hit returns a typed error and writes nothing. Env values enter as data so rules stay pure and deterministic. The v0.8 reject-on-authored-private-text pre-check stays for parity.
- Closed rule ids `path`, `env`, `url-credentials`, `secret`, `token`, `custom` with a fixed marker `[redacted:<rule>]`. The marker carries no hash, matches no rule (idempotence) and avoids `<` so it cannot break the tokenizer. Reversibility: costly.
- Built-in rule set (add rules later, never delete without a mutation-proven reason): `file://` and Windows/UNC paths; POSIX paths only under known OS roots plus the literal cwd and build path; env values from the current process env only (at least 8 bytes and a secret-like variable name, or at least 4 bytes for `USER`/`LOGNAME`/`HOSTNAME`), longest first; URL credentials and sensitive query values; IPv4 except `127.0.0.1`/`0.0.0.0`; gitleaks-derived AWS, GitHub, JWT, Slack, Stripe, GCP, npm and PEM shapes plus `Bearer` and `password|secret|api_key|authorization|cookie` assignments; `_csrf_token`, `phx-session`, `phx-static`, `phx-sticky` values. No entropy-based rule, because digests such as `render_digest` must pass through. Negative controls: digests, route hrefs, `localhost` and `en_US.UTF-8`.
- `redact:` hook is a public contract: `(String.t(), %{kind: :text | :attr | :citation | :contract | :detail, key: term()}) -> String.t()` (or `{:ok, binary}`). It runs after the built-ins and before Layer B, so it can only add redactions. A crash, throw, non-binary return or timeout fails closed with `:invalid_scenario` and `%{stage: :redact_hook}`, with no output. Built-ins cannot be disabled. It is configured as a `{Module, :function}` on the Book declaration, because Mix tasks cannot take funs, config funs break releases, and `compile_env` is banned (ADR 0005/0008). Reversibility: one-way.
- Output containment keeps the v0.8 lexical check, lstat chain, exclusive staged write plus rename and identical-rerun no-op, with the root parameterized: default `File.cwd!()` at task start, default `--out` `_build/fablebook/bundles/<scenario-id>`. `--out` outside the root, symlink escapes and a differing existing destination return `:path_rejected` with no partial output. An identical existing destination remains a successful no-op, because LLM-02 requires byte-identical reruns, so SEC-04's "existing destinations" means non-identical ones.

**Library architecture**
- Public surface: add `Mix.Tasks.Fablebook.Bundle` and one behaviour `Fablebook.Bundle` (optional callbacks `enrich/1`, `redact/1`, `root/0`), taking public modules from 7 to 9 of the 25-module cap (Q24b counts Mix tasks). Everything else (`Tokenizer`, `Bundle.Builder`, `Contract`, `Redact`, `Publish`, `Markdown`, `JSON`, `Markup`) is `@moduledoc false`. Reversibility: costly (the behaviour's callback shape is public).
- The task resolves the selector to exactly three string segments and matches them against Book `id` strings from `Catalog.compiled_modules/1` (`function_exported?(m, :__fablebook_book__, 0)`), then `Catalog.build` and `Catalog.resolve/4`. No atom is created from input. Unknown selector returns `:scenario_not_found`; ambiguous or non-Scenario returns `:invalid_attrs`; both use existing closed error types. It uses `@requirements ["app.config"]` because `Mix.Task.run` is banned in `lib/` (`banned_calls_test.exs`), and probes early whether telemetry must be started.
- The generic Contract is derived from `ComponentInfo.fetch(module, function)` plus the function doc from `Code.fetch_docs`, with a parity test that the generic Contract equals `Render.operator_contract/0` for the operator subject. No new keys appear inside `contract`; optional attr `values`/`default` keys are deferred. A LiveComponent or LiveView subject yields `status: "missing"`. Reversibility: costly.
- Frozen v0.8 top-level keys stay exactly as emitted: schema, ids, `scenario_source`, task, situation, markup, `render_digest`, citations, files, checks, `est_tokens`, plus provider-only `source_sha`, `brandbook_inventory_pin` and `checks.source_verification`. Add only `"capture":"no-browser"` to the JSON now; the operator Markdown "no-browser" label line waits for an optional follow-up PR because it changes the golden. Reversibility: one-way.
- The Logistify-specific layer (pin check via `System.cmd`, claim validation, the 8 JSON pointers, private-text refusal, strict `_build/operator_host/bundles` root) stays in `hosts/operator` as a module implementing `Fablebook.Bundle`; the operator golden reproduces byte-for-byte. `OperatorHost.Bundle.{build_artifacts, sanitize_markup, render_evidence}` stay as thin delegates so v0.8 tests keep calling them. Second golden: `bulk_reassignment` through the generic path with no enrichment, proving host-agnosticism.
- Rendering uses the v0.10 seam (`Render.fragment`/`render` with `:bundle`) wrapped in a bounded `Task` for `:render_timeout` and typed `:render_failed`, never `content_digest`; `render_digest` stays `sha256` of the final, redacted, sanitized markup.
- Production exclusion: the library task module is wrapped in `if Mix.env() != :prod`, keeping `bin/verify_operator_host_prod` unchanged (`Mix.Task.get("fablebook.bundle") == nil`), plus a runtime dev/test refusal and a `Code.ensure_loaded?` refutation in the production guard host. Internal modules are inert and may ship in prod.

**Delivery sequencing and verification**
- ADR 0021: a test-only definition PR first (delete the sibling `bulk_reassignment`-rejection assertion, add the prod-absence assertion), merged green before the implementation PR. The implementation PR adds only new test and golden files, deletes the host `fablebook.bundle` task (a duplicate module name will not compile) and edits no existing contract test or golden. An optional later PR migrates delegate-based tests and adds the Markdown label. Plan 1 (tokenizer, ADR amendments) can ship as its own small PR if lock churn needs isolating.
- Cheap checks first: `mix compile --warnings-as-errors`, `test/contract` style, banned-calls and dependency_budget tests, the planning-state check, then tokenizer and redaction properties (100 runs per PR), then goldens, then hosted CI. Add `Redact`, `Containment` and the tokenizer/sanitizer to `test/mutation_floor.exs` with floors set from the first measured score (ratchet-only), weekly lane only; each security test records the mutant it kills. Add no CI job (`ci.yml` is 246 of 250 lines).

**Decided autonomously**
- Internal module names and layout under `lib/fablebook/bundle/`: Tokenizer, Markup, Builder, Contract, Redact, Publish, Markdown, JSON as moduledoc-false modules.
- Task starts the app via `@requirements app.config` plus an early probe for telemetry.
- Depth and token limits: 131_072 bytes for parity, depth 64, token cap proportional to bytes.
- Redaction: gitleaks-derived shapes and the env-name heuristic above, no entropy rule.
- Default `--out`: `_build/fablebook/bundles/<scenario-id>`.
- Property run counts: 100 per PR, heavier in the weekly lane.

### Claude's Discretion
- Test file placement and naming, internal helper boundaries, error `details` keys beyond `stage`, and the wording of task output lines. All user-visible wording follows GLOSSARY.md (Scenario, never "variant").

### Deferred Ideas (OUT OF SCOPE)
- Other selectors, `--browser` capture, allocator, focus modes, `context/` folders, zip download, JSON Schema validation and the workbench "Copy for LLM" button (later owners).
- Optional Contract attr `values`/`default` keys, and the operator Markdown "no-browser" label line (separate follow-up PR).
- Redacting rather than rejecting authored private text (golden-parity policy, revisit later).
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| LLM-01 | `mix fablebook.bundle <scenario-id>` resolves one compiled Scenario by string catalog id in any host app; unknown, ambiguous or non-Scenario selectors return a typed error and write nothing | Task structure, selector resolution, `Mix.Error` message parity (Pitfalls 3, 4), Book discovery via `compiled_modules/1` |
| LLM-02 | Writes `BUNDLE.md` and `bundle.json` (`fablebook.bundle/1`), generic Contract, sanitized markup, citations; byte-identical reruns; two committed goldens | Generic render parity probe (verified identical markup), Contract parity, Markdown data-driven renderer risk, golden file placement and CI test-list edit |
| LLM-04 | Pure-Elixir tokenizer, `lazy_html` test oracle only, bundle labelled "no-browser", browser evidence `not-run` | lazy_html root dependency mechanics, oracle API, label mapping (Open Question 3) |
| SEC-04 | Whole-bundle redaction, `redact:` hook, containment, property and mutation-proven tests | Two-layer design notes, containment parity tests, mutation floor mechanics, Validation Architecture |
</phase_requirements>

## Summary

The v0.8 generator (`hosts/operator/storybook/operator_bundle.ex`, 866 lines) is reusable almost line-for-line for containment, staged publish, stable JSON and Markdown helpers; the work is parameterizing it, replacing the `Regex.split` sanitizer with the vendored tokenizer, adding whole-bundle redaction, and building a generic (host-agnostic) assembly path. A read-only probe against `hosts/operator` confirms the hard prerequisites already hold: the generic render seam (`Render.render(entry, %{}, :bundle)` on a catalog entry) produces markup byte-identical to the operator-specific path for `failed_shipment`, and renders `bulk_reassignment` without any application started (`mix run --no-start`), including `Catalog.load/2` (telemetry spans do not require the `:telemetry` app). So the task needs only `@requirements ["app.config"]` (which compiles and loads runtime config but starts no apps).

The largest planning risks are not in the new code. They are in the guards around it: (1) root dependency changes are policed by four coupled mechanisms (`bin/verify_root_dependency_boundary` exact-line allowlist, `test/support/sweep_evidence.ex` `@test_tool_lock_entries`, `deps.unlock --check-unused`, and ADR 0028 which currently says root locks stay byte-for-byte unchanged); (2) ADR 0021's mechanical rule forbids modifying any `test/contract/**` file in a PR that also changes `lib/**` or `.github/**`, which fixes the PR order; (3) the unmodified v0.8 host tests constrain the new task's error messages, flag handling and the operator-only root; (4) a new host test file will not run in CI unless added to two hard-coded globs in `ci.yml` (the two host test steps; resolve by `run:` text, not line number).

**Primary recommendation:** Ship in three PRs: PR-A (no `lib/`, no `.github/`: ADR 0030 + ADR 0018 amendment + root `lazy_html` + both locks + boundary script + `sweep_evidence.ex` entries + the two definition-test edits), PR-B (additive `lib/` only: tokenizer, Markup, Redact, containment/publish, JSON/Markdown helpers, plus new tests), PR-C (generic builder, Contract, task, host layering, goldens, delete host task, `ci.yml` test-list edit, mutation floors). No PR may modify an existing `test/contract/**` or `test/planning/**` file together with `lib/**` or `.github/**`.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Selector parse and Book/Scenario resolution | Library Mix task (`lib/mix/tasks`) | `Fablebook.Catalog` | Strings compared against compiled catalog ids; no atoms from input (ADR 0004) |
| Scenario rendering | `Fablebook.Render` (existing seam) | Bounded transient process | Render already isolates raise/throw; only hang/timeout needs the process |
| Markup tokenizing and sanitizing | `Fablebook.HTML.Tokenizer` + `Bundle.Markup` | none | Pure functions, no policy in tokenizer |
| Redaction (layer A) and verification (layer B) | `Bundle.Redact` (pure) | host `redact:` hook | Env enters as data; hook can only add redactions |
| Contract derivation | `Bundle.Contract` over `ComponentInfo` + `Code.fetch_docs` | none | Parity with `Render.operator_contract/0` |
| Provider-specific evidence (pin check, claim validation, JSON pointers) | Host app (`hosts/operator`, behaviour `Fablebook.Bundle`) | none | Keeps Logistify out of `lib/` |
| Output containment and publish | `Bundle.Publish` (filesystem) | root from behaviour `root/0` | Parameterized v0.8 containment |
| Prod exclusion | Compile-time `if Mix.env() != :prod` around the task + runtime refusal | `bin/verify_operator_host_prod`, `test/contract/prod_guard_test.exs` | Existing probes already assert absence |

## Standard Stack

### Core
No runtime dependency changes. Runtime closure stays `phoenix`, `phoenix_live_view`, `phoenix_html`, `telemetry`, `nimble_options` [VERIFIED: mix.exs:41-49].

### Supporting (test-only, new at root)
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| `lazy_html` | 0.1.16 (2026-11-25) | Test oracle for tokenizer properties | Already the host's locked version in both host lockfiles; LiveView's own optional DOM parser; ADR 0018 already lists it under dev/test |
| `cc_precompiler` | 0.1.11 | transitive of lazy_html | locked in `hosts/operator/mix.lock:3` |
| `elixir_make` | 0.10.1 | transitive of lazy_html | `hosts/operator/mix.lock:4` |
| `fine` | 0.2.0 | transitive of lazy_html | `hosts/operator/mix.lock:5` |

Declared as `{:lazy_html, "~> 0.1.16", only: :test, runtime: false}` (matches existing test-tool declarations at `mix.exs:55-56`; `~> 0.1.16` satisfies the CVE-2026-92106 floor of 0.1.13 recorded in project STACK notes [CITED: .claude/CLAUDE.md STACK F11]). `stream_data ~> 1.4` and `muex == 0.13.1` are already present [VERIFIED: mix.exs:55-56].

lazy_html metadata: Elixir `~> 1.15`; requirements `fine ~> 0.2.0`, `elixir_make ~> 0.9`, `cc_precompiler ~> 0.1` [VERIFIED: `_build/operator_host/core/deps/lazy_html/hex_metadata.config:5,27-42`]. Floor-lane (Elixir 1.18 / OTP 27) compatibility is already exercised in CI: the floor job compiles and runs host tests with `hosts/operator/mix.floor.lock`, which pins the same four lines [VERIFIED: ci.yml:82-88; the four lines compared identical between `hosts/operator/mix.lock` and `mix.floor.lock`].

**Installation (PR-A):**
```bash
# add the one mix.exs line, then add only the four new lock lines to each lock
mix deps.get
FABLEBOOK_FLOOR=1 mix deps.get   # do NOT run bin/floor_lock: it deletes and fully re-resolves mix.floor.lock
git diff --stat mix.lock mix.floor.lock   # must show additions only; boundary script rejects any '-' line
```

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Root `lazy_html` | Oracle in `hosts/operator/test` | Fallback in CONTEXT; avoids lock churn but the oracle property would run only in the host job and not in root `mix test` |

## Package Legitimacy Audit

The `package-legitimacy` seam supports npm, pypi and crates only (`Usage: gsd-tools package-legitimacy check --ecosystem <npm|pypi|crates>`), so Hex was **not-run** through the seam. Registry checks were made with `mix hex.info` instead.

| Package | Registry | Age | Downloads | Source Repo | Verdict | Disposition |
|---------|----------|-----|-----------|-------------|---------|-------------|
| lazy_html | Hex | releases since at least 2026-02 (0.1.9); 0.1.16 on 2026-11-25 | about 36k/day | dashbitco/lazy_html (cited by ADR 0028) | not-run via seam; already locked in repo | Approved (already in-repo host lock and LiveView optional dep) |
| fine | Hex | since 2025-02 | about 220k/7d | Elixir NIF ecosystem | not-run via seam | Approved (transitive, already in-repo lock) |
| elixir_make | Hex | since 2024-03 and earlier | about 67k/day | elixir-lang | not-run via seam | Approved |
| cc_precompiler | Hex | since 2022-12 | about 46k/day | cocoa-xu | not-run via seam | Approved |

**Packages removed due to SLOP:** none. **Flagged SUS:** none. All four are tagged `[VERIFIED: mix hex.info, hosts/operator/mix.lock]` for existence and version; legitimacy beyond that is `[ASSUMED]` low-risk because each is already locked and built in this repository's CI. No `checkpoint:human-verify` is needed, but the planner must still record ADR 0030 as the justification (ADR 0018: every new dependency needs an ADR).

## Architecture Patterns

### System Architecture Diagram

```
mix fablebook.bundle <book>/<story>/<scenario> [--out DIR]
        |  (Mix.env dev/test only; @requirements ["app.config"])
        v
 parse args (OptionParser strict; exactly one --out max; 3 string segments)
        |--malformed--> Mix.raise "... Unsupported Scenario selector"  (no output)
        v
 Catalog.compiled_modules(app) --> filter function_exported?(:__fablebook_book__, 0)
        |  match Book id string; none -> :scenario_not_found; >1 -> :invalid_attrs
        v
 Catalog.load(book, "bundle") --> Catalog.resolve/4 --> entry (not a Scenario -> :invalid_attrs)
        v
 bounded render: Render.render(entry, %{}, :bundle) in transient monitored process
        |--timeout--> :render_timeout   |--raise/throw--> :render_failed
        v
 Tokenizer.tokenize --> Markup.sanitize (allowlist, drop runtime attrs, collapse gaps, serialize)
        v
 Contract.derive (ComponentInfo.fetch + Code.fetch_docs)
        v
 host enrich/1 (optional; operator: pin check, claims, citations) --> assembled data map
        v
 Layer A Redact (built-ins, then Book redact: {M,:f}) over every leaf string/key + text nodes + decoded attrs
        v
 render_digest = sha256(final markup) ; Markdown + stable JSON (sorted keys)
        v
 Layer B verify over BUNDLE.md, decoded bundle.json strings (rewrites nothing; hit => typed error)
        v
 Publish: lexical check -> lstat chain -> exclusive staged write -> rename | identical existing = no-op
```

### Recommended Project Structure
```
lib/fablebook/html/tokenizer.ex          # @moduledoc false, policy-free
lib/fablebook/bundle.ex                  # public behaviour (enrich/1, redact, root/0), optional callbacks
lib/fablebook/bundle/markup.ex           # allowlist policy + canonical serialize
lib/fablebook/bundle/redact.ex           # Layer A rules + Layer B verify
lib/fablebook/bundle/publish.ex          # containment + staged write
lib/fablebook/bundle/contract.ex  builder.ex  markdown.ex  json.ex
lib/mix/tasks/fablebook.bundle.ex        # public task, wrapped in if Mix.env() != :prod
test/fablebook/html/tokenizer_test.exs   # + oracle property
test/fablebook/bundle/*_test.exs         # redact, publish, builder, task (uses CatalogFixtures Books)
hosts/operator/storybook/operator_bundle.ex   # becomes behaviour impl + thin delegates
hosts/operator/test/generic_bundle_test.exs   # NEW: bulk_reassignment golden
hosts/operator/test/fixtures/bundles/bulk_reassignment.{md,json}  # NEW goldens
```

### Pattern 1: Book-level bundle option (where it is declared and validated)
**What:** A Book is a hand-written function returning a plain map; there is no `use Fablebook.Book` macro and no NimbleOptions call anywhere in `lib/` today.
Evidence: `hosts/operator/storybook/operator_book.ex:5-26` defines `def __fablebook_book__ do %{id: "operator", ..., otp_app: :operator_host, namespace: OperatorHost.Book, story_modules: :discover} end`; `lib/fablebook/catalog.ex:330-364` (`normalize_book/2`) pattern-matches `%{id:, title:, description:, path:}`, reads `story_modules`, `otp_app`, `namespace`, `pages`, `components`, and **silently drops every other key**. `grep NimbleOptions lib` returns nothing [VERIFIED: grep this session].
**Therefore:** a `bundle: [...]` key is invisible to the catalog until `normalize_book/2` carries it into the returned `book` map. Add validation there (return `{:error, :invalid_attrs}` on a bad shape, which `normalize_build_result/1` already maps to the closed `:invalid_attrs` Error). No existing test asserts the exact book map (`grep "catalog.book =="` found none), so adding a `bundle` key is non-breaking. `Mix.Tasks.Compile.Fablebook.valid_book_fields?/1` only checks four string keys and ignores extras [VERIFIED: lib/mix/tasks/compile.fablebook.ex:valid_book_fields?].
**Recommended shape:** `bundle: [module: OperatorHost.Bundle, redact: {MyHost.Redaction, :redact}]`, both optional; validate with `NimbleOptions` (declared required dep, STACK notes assign it Book options, first use in `lib/`) or a 10-line pattern match plus `function_exported?/3` check at use time (not at compile time, so a hook module defined later still resolves). Module and function are atoms from compile-time literals, never from input.

### Pattern 2: Task skeleton and prod exclusion
```elixir
# Source: Mix.Tasks.App.Config, Elixir 1.20.4 lib/mix/lib/mix/tasks/app.config.ex
# "Loads and configures all registered apps ... The application will be compiled if it was not compiled before."
# run/1 does Mix.Task.run("compile", args) and loads config/runtime.exs; it does NOT start applications.
if Mix.env() != :prod do
  defmodule Mix.Tasks.Fablebook.Bundle do
    use Mix.Task
    @requirements ["app.config"]
    @shortdoc "Writes a no-browser context bundle for one Scenario"
    @impl true
    def run(args), do: ...
  end
end
```
Notes: `Mix.Task.run/rerun` are banned in `lib/` (`test/contract/banned_calls_test.exs:268,372-375`), so `@requirements` is the only sanctioned way. `Credo.Check.Warning.MixEnv` is enabled strict with only `lib/fablebook/router.ex` excluded [VERIFIED: .credo.exs:14], so PR-C must add `lib/mix/tasks/fablebook.bundle.ex` to that exclusion list (follow the router precedent; do not use `credo:disable`, because `banned_calls_test.exs:2188` rejects `credo:disable` naming a ban check).

### Pattern 3: Bounded render without a supervised process
ADR 0005 states "Processes: zero. There is no application callback and no supervisor (owner rule: no `name: __MODULE__` singletons)" [VERIFIED: docs/adr/0005-livedashboard-style-packaging.md:21]. ADR 0008 forbids cache processes, ETS and `:persistent_term` for the catalog. Neither forbids a transient process inside a dev-only Mix task. No `Task`/`spawn` appears in `lib/` today and the banned-call lists do not ban them [VERIFIED: grep]. Recommend `spawn_monitor` (unlinked) plus `receive ... after timeout`, then `Process.exit(pid, :kill)` and demonitor-flush on timeout, so a brutal kill never propagates through a link. `Task.async` links the caller and a `:killed` exit would take the task down; avoid it unless `Process.flag(:trap_exit)` is handled. Add a test that the process count and registered names are unchanged after both success and timeout. The closed Error already has `:render_timeout` and `:render_memory_exceeded`, but nothing emits them yet [VERIFIED: lib/fablebook/error.ex:15-16]. Optional hardening: `spawn_opt` with `{:max_heap_size, %{size: ..., kill: true, error_logger: false}}` mapped to `:render_memory_exceeded` (not required by the four requirements).

### Pattern 4: Runtime facts probed this session
- `MIX_ENV=test mix run --no-start` in `hosts/operator`: `Application.started_applications()` filtered to telemetry/fablebook/phoenix/operator_host returned `[]`, and `Fablebook.Catalog.load(OperatorHost.Book, "bundle")` returned `{:ok, _}` [VERIFIED: probe]. **Conclusion:** no `Application.ensure_all_started(:telemetry)` is needed; the early probe in CONTEXT is answered. (`Fablebook.Telemetry.span/3` calls `:telemetry.span/3`, which tolerates a missing handler table.)
- Generic render of both Scenarios succeeds with nothing started; `Render.render(entry, %{}, :bundle)` for `failed_shipment` returned markup byte-identical to `Render.render(scenario_map, %{}, :bundle)` (probe printed `generic==operator markup: true`) [VERIFIED: probe]. `bulk_reassignment` markup tags are exactly `div,main,article,header,p,h1,dl,dt,dd,section,h2,span,footer`, the v0.8 allowlist [VERIFIED: probe].
- `ComponentInfo.fetch(Fablebook.Render, :operator_content)` returns `{:ok, %{slots: [], status: :present, attrs: [%{line: 204, name: :scenario, type: :map, opts: [], doc: "...", required: true}]}}`; `Render.operator_contract/0` maps it to `%{"status"=>"present","declaration"=>%{"component"=>"Fablebook.Render.operator_content/1","doc"=>"Renders the shared operator Scenario presentation fragment.","attrs"=>[...],"slots"=>[]}}` [VERIFIED: probe]. The function doc is the `@doc @operator_content_doc` attribute, so the generic Contract needs `Code.fetch_docs/1` for the doc string (docs chunk exists in dev/test builds; a stripped or release build yields `"missing"` doc handling, which the contract helper `contract_doc(:null)` already models).

### Anti-Patterns to Avoid
- **Regex tokenizing markup** (the v0.8 `Regex.split(~r/(<[^>]*>)/)` mishandles `>` in attribute values): use binary patterns only.
- **Resolving the selector by converting strings to atoms/modules**: compare strings to catalog ids only; keep the v0.8 `existing_atom?` test shape.
- **Calling `Mix.Task.run`/`rerun` from `lib/`** (banned).
- **Running `bin/floor_lock`** to add the dependency: it deletes and re-resolves all of `mix.floor.lock`, producing `-` lines that `bin/verify_root_dependency_boundary` rejects.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| HTML parsing in tests | A second hand-written reference parser | `LazyHTML.from_fragment/1 \|> LazyHTML.to_tree/1` as oracle | `to_tree` returns `{tag, attrs, children}`, `{:comment, text}` and strings [VERIFIED: lazy_html 0.1.16 lib/lazy_html.ex:216-234] |
| JSON encoding | A new encoder | OTP `:json` with sorted-key `encode_key_value_list` as in v0.8 `stable_json/1` (operator_bundle.ex:848-861) | Already proven byte-stable; `:json` exists on OTP 27 floor |
| Property generation | Custom random generators | `stream_data` (already a dependency, ADR 0029) | Shrinking, seeds |
| Mutation testing | Manual mutants | `muex == 0.13.1` via `test/mutation_floor.exs` | Existing runner and report verifier |
| Containment, staged write, backtick-fence, table-cell escaping | New implementations | Port `lexical_path_safe?`, `inspect_path_chain`, `publish`, `longest_backtick_run`, `table_cell` from operator_bundle.ex | The v0.8 tests encode these behaviours exactly |

**Key insight:** parity is the product. Every v0.8 test in `hosts/operator/test/bundle_test.exs` must pass unmodified, so ported logic should be moved, not rewritten.

## Runtime State Inventory

Not a rename or migration phase. State this explicitly: stored data none (bundles are regenerated files under `_build/`); live service config none; OS-registered state none; secrets/env vars none by name (the redactor reads the current process env as data); build artifacts: `_build/operator_host/{core,floor}/deps` and root `deps/` will gain `lazy_html` build output once PR-A lands; the host's `Mix.Tasks.Fablebook.Bundle` beam in `_build/operator_host/*/build/*/lib/operator_host/ebin` will go stale when the host task is deleted (a clean compile removes it; `bin/verify_operator_host_prod` already runs `clean` before each env).

## Common Pitfalls

### Pitfall 1: Root dependency policing has four coupled mechanisms
**What goes wrong:** Adding `lazy_html` fails CI in core and floor before the full suites run.
**Why:** (a) `bin/verify_root_dependency_boundary` allows only exact added lines (`allowed_test_only_change/2`, lines 12-39) and rejects any `-` line; it also self-tests. It runs at ci.yml:30 and :69 and inside `bin/verify_operator_host_prod`. (b) `test/support/sweep_evidence.ex:23-26` `@test_tool_lock_entries` strips exact `muex` and `stream_data` lock lines before comparing the archived lock sha; `remove_test_tool_entries!/1` fails unless each entry matches exactly once, and it is applied to both lanes with the same list. (c) `test/contract/sweep_evidence_lock_test.exs` compares against `@core_archive_lock_sha`/`@floor_archive_lock_sha` through (b). (d) ADR 0028 says "Keep root `mix.lock` and `mix.floor.lock` byte-for-byte unchanged" and "Revisit this ADR before adding LazyHTML to any adopter or runtime dependency set" [VERIFIED: docs/adr/0028-*.md]. Phase 12 precedent: commit `de4492f` changed `mix.exs`, both locks, `bin/verify_root_dependency_boundary` and `test/support/sweep_evidence.ex` together.
**How to avoid:** In PR-A add (with the exact lines from the lockfiles): the `mix.exs` line, the four lock lines in each lock (`cc_precompiler`, `elixir_make`, `fine`, `lazy_html`), the same five strings in the boundary script's `allowed_test_only_change` case plus its self-test accept/reject lists, and the four lock lines in `@test_tool_lock_entries`. ADR 0030 must explicitly supersede the ADR 0028 root-lock sentence.
**Warning signs:** `root dependency boundary: unexpected root dependency addition`; `source evidence test_dependency_identity`.

### Pitfall 2: ADR 0021 mechanical rule fixes PR order
`test/planning/contract_rule_test.exs` fails a change set where any `test/contract/**` file is `M` or `D` together with any `lib/**` or `.github/**` change (`A` is allowed) [VERIFIED: test/planning/contract_rule_test.exs:9-12 and ADR 0021 table]. The host tests (`hosts/operator/test/**`) and `test/support/**` are NOT in the pair table, but the roadmap forbids editing the v0.8 bundle tests and golden with the implementation. So: the `test/contract/prod_guard_test.exs` refutation edit must be in PR-A (no `lib/`, no `.github/`); `ci.yml` edits cannot share a PR with any modified contract test.

### Pitfall 3: Unmodified v0.8 host tests constrain the new task
Verified from `hosts/operator/test/bundle_test.exs`:
- Unknown selector test passes `operator/unknown_<n>` (two segments) and expects `Mix.Error` matching `~r/Unsupported Scenario selector/` (lines 218-230). The generic task's malformed or unknown selector message must still contain `Unsupported Scenario selector`.
- Path tests expect `Mix.Error` matching `~r/Output destination/` for outside, relative-escape, prefix-sibling, the approved root itself, and re-entering traversal (lines 254-272); symlink and conflict tests expect the same regex (lines 274-332). Port the messages verbatim: `"Output destination is outside the approved bundle directory"`, `"Output destination conflicts with an existing bundle"`, `"Output destination already exists and is unsafe"`.
- Malformed args loop (lines 242-251): `[]`, `[@selector]`, `[@selector, "--out"]`, `[@selector, "--out", ""]`, `[@selector, "--out", d, "--out", d]`, `[@selector, "--other", d]` must all raise `Mix.Error`. After this phase `--out` is optional (default `_build/fablebook/bundles/<id>`), so `[@selector]` raises only because the operator `root/0` rejects a default out that is not under `_build/operator_host/bundles`; confirm that holds and that duplicate `--out` is explicitly rejected (OptionParser accepts duplicates unless handled).
- Bundle destination is `@approved_root = repo/_build/operator_host/bundles`, resolved from cwd `hosts/operator`, so the lib containment must accept a host-supplied root outside `File.cwd!()` (this is what `root/0` is for) and treat the root itself as denied (strict descendant only).
- The delegates `OperatorHost.Bundle.build_artifacts/5` (both the binary-markup and `%{markup:, render_digest:}` clauses), `render_evidence/1` and `sanitize_markup/1` are called directly; `build_artifacts` with an `entry.description` of `"API_KEY=known-sensitive-canary"` must return `{:error, %Fablebook.Error{type: :invalid_scenario}}`; `sanitize_markup(canvas_markup)` must equal the bundle markup.
- `test/fixtures/bundles/failed_shipment.md` is the only committed v0.8 golden; JSON is asserted structurally, not from a file.

### Pitfall 4: A new host test file does not run in CI
The two host steps named "Check the operator host routes and Canvas" (core and floor lanes; at plan time `ci.yml` lines 46 and 88, resolve by the exact text, not the line number) run `mix test test/{bundle_test,operator_host_test,controls_security_test}.exs --warnings-as-errors` in `hosts/operator`; a second pair of steps lists another three files. A new `generic_bundle_test.exs` runs only if those two lines name it. **Do not append `,generic_bundle_test` inside the old brace list**: each line is 107 characters today, appending makes 127, and `test/contract/ci_shape_test.exs` allows at most 120 characters per line and 250 lines per file; a folded `>-` form would make the file 252 lines. [VERIFIED by measurement] The fix is to rewrite each of the two lines in place to the shared-suffix brace glob `mix test test/{bundle,operator_host,controls_security,generic_bundle}_test.exs --warnings-as-errors` (112 characters, file stays exactly 246 lines). That is an `.github/**` change, so it belongs in PR-C, which must not modify any `test/contract/**` file. Four existing host tests (`controls_control_test`, `controls_copy_test`, `controls_url_test`, `controls_tracer_test`) are not in either list; do not widen to a `*_test.exs` glob.

### Pitfall 5: Allowlist too narrow for real hosts
v0.8 allows 13 tags and 4 attributes (`div main article header p h1 dl dt dd section h2 span footer`; `aria-label class data-screen role`) [VERIFIED: operator_bundle.ex:25-26]. Any real Scenario with `button`, `a`, `ul`, `li`, `img`, `svg`, `input`, `table` or `href`/`alt`/`type` would fail closed with `:render_failed`, defeating "any host app". The generic default allowlist must be a superset that still reproduces the operator golden (superset cannot change operator output). See Open Question 2.

### Pitfall 6: Markdown parity versus generic data
The operator Markdown (operator_bundle.ex:499-537) hard-codes operator wording: the Task sentence, the "Authored framing; supporting evidence" line, a "Source evidence" section with repository/tag/commit, the "Logistify name is a fictional demo name" notice, and the Checks list including "Pinned source verification: pass". A generic Markdown renderer must reproduce those bytes for the operator while emitting sensible content for `bulk_reassignment` (Scenario `citations` there are `%{kind: :persona | :job, id: ...}` catalog citations, a different shape from the operator's JSON-pointer rows). Design the renderer as data-driven from the assembled map plus host-supplied Markdown fragments from `enrich/1`, not as `if operator`. Section order and every line of `failed_shipment.md` are the oracle.

### Pitfall 7: Redaction can make goldens environment-dependent
Layer A reads env values as data. A short `USER`/`LOGNAME`/`HOSTNAME` value (at least 4 bytes) or any substring match against a secret-named variable could rewrite benign golden text on some machine. Goldens should be produced and asserted with env passed explicitly (builder API with `env: %{}` or a fixed map); keep one task-level determinism test that asserts two real-env runs are byte-identical rather than equal to a committed golden.

### Pitfall 8: ReDoS and cap handling
Built-in rules are the only regex users in the bundle path; keep each linear (no nested quantifiers, bounded repetition) and run them only after the 131_072-byte cap. Add a property with a time bound on adversarial 128 KB input.

### Pitfall 9: Credo strict and xref cycles
`mix ci` runs `credo --strict` and `xref graph --format cycles --label compile-connected --fail-above 0` (mix.exs:59-65). A large tokenizer needs small clauses to stay under strict complexity/ABC limits, and the new modules must not form compile-connected cycles (keep Tokenizer free of calls into Markup/Redact).

### Pitfall 10: `mix docs --warnings-as-errors`
`Fablebook.Bundle` and the task are the only documented modules; any `@doc`/`@moduledoc` reference to a hidden module (`@moduledoc false`) produces a docs warning that fails `mix ci`.

### Pitfall 11: Task test coverage without a host
Root tests already compile `test/support` Books into the root test build (`elixirc_paths(:test) = ["lib", "test/support"]`, `Fablebook.CatalogFixtures` exports `DiscoveredBook`, `ExplicitBook`). `Catalog.compiled_modules(Mix.Project.config()[:app])` reads `ebin/*.beam`, so a root test can call `Mix.Tasks.Fablebook.Bundle.run/1` directly against a fixture Book (calling `run/1` directly does not invoke the banned `Mix.Task.run`). This gives cheap end-to-end task coverage in `mix test` without the operator host.

## Code Examples

### Oracle comparison (test only)
```elixir
# Source: lazy_html 0.1.16 lib/lazy_html.ex:216-234
{:ok, tokens} = Fablebook.HTML.Tokenizer.tokenize(markup)
tree = markup |> LazyHTML.from_fragment() |> LazyHTML.to_tree()
# normalize tokens -> {tag, attrs, children} | {:comment, text} | text, then assert_equal
```
Entity caveat: lazy_html decodes entities and tokenizer does not (locked). Generators should either avoid entity references in text/attr values or run both sides through a test-only decoder; do not "fix" the tokenizer to decode. Attribute order is preserved by both; lazy_html offers `sort_attributes: true` if needed.

### Stable JSON and digest (port as-is)
```elixir
# Source: hosts/operator/storybook/operator_bundle.ex:848-863
encoded = :json.encode(value, fn
  map, encode when is_map(map) -> map |> Enum.sort_by(fn {k, _} -> k end) |> :json.encode_key_value_list(encode)
  other, encode -> :json.encode_value(other, encode)
end)
IO.iodata_to_binary(encoded) <> "\n"
# digest: :crypto.hash(:sha256, markup) |> Base.encode16(case: :lower)
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Regex tag splitter, 13-tag allowlist, host-fixed selector | Binary-pattern tokenizer, generic selector over compiled catalog | this phase | Q20 answered yes |
| Redaction only on authored text fields | Two-layer whole-bundle redact then verify | this phase | SEC-04 |

**Deprecated/outdated:** the host `Mix.Tasks.Fablebook.Bundle` (hosts/operator/storybook/mix/tasks/fablebook.bundle.ex) is removed in PR-C.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Chain-of-lstat start for the generic default equals `File.cwd!()`; for a host `root/0` equals the longest common ancestor of cwd and the approved root (gives repo root for the operator) | Open Question 4 | Weaker or stricter containment than v0.8; v0.8 path tests may fail |
| A2 | The default generic allowlist should be a broad HTML5 subset (exact list not researched) | Pitfall 5 | Real hosts fail closed, or an over-broad list leaks attributes |
| A3 | Layer A rule regexes derived from gitleaks shapes can be written linear-time | Pitfall 8 | ReDoS or false positives; negative controls must pin this |
| A4 | Adding four modules to `test/mutation_floor.exs` fits the 30-minute weekly job budget | Validation Architecture | Weekly/release-please lane times out; release-please PR blocked ("Floor breach fails release-please nightly gate", 12-VALIDATION.md) |
| A5 | Root `deps.compile` of the lazy_html NIF succeeds on the hosted root lanes the same way it does in the host lanes (network fetch of the precompiled artifact) | Standard Stack | One-time cache-miss slowdown or network flake on first PR-A run |
| A6 | A transient `spawn_monitor` process inside a dev-only task is consistent with ADR 0005 "Processes: zero" | Pattern 3 | Owner may read ADR 0005 more strictly; record the reading in ADR 0030 or the plan |
| A7 | Hex package legitimacy for the four packages (not checkable via the seam) | Package Legitimacy | Low; all already locked and built in CI |

## Open Questions (RESOLVED)

1. **`Fablebook.Bundle` callbacks: `redact/1` versus the 2-arity hook.**
   - Known: CONTEXT lists optional callbacks `enrich/1`, `redact/1`, `root/0` and separately locks the hook as `(String.t(), %{kind:, key:}) -> String.t() | {:ok, binary}` configured as `{Module, :function}` on the Book.
   - Unclear: what a 1-arity `redact` callback receives. Two configuration paths for one capability is a one-way public surface.
   - Recommendation: make the behaviour callback `redact/2` with the hook's exact signature and let `bundle: [redact: {M, :f}]` be the alternative for hosts without a bundle module; settle in PR-A's ADR 0030 text or the definition plan before any public docs.
   - RESOLVED: no `redact` callback at all. Resolved as the Book-option hook only (`bundle: [redact: {M, :f}]`, the locked 2-arity signature), so the behaviour has `enrich/1` and `root/0` only. See Planning-Time Resolution 1 below and the Planning-time amendments section of 13-CONTEXT.md.

2. **Default allowlist for the generic path** (tags, attributes, URL schemes).
   - Recommendation: allow common structural/text/table/list/form tags and `class`, `role`, `aria-*`, `data-*` (excluding `data-phx-*`), `href` (http, https, mailto, relative, `#`), `alt`, `title`, `type`, `name`, `for`, `colspan`/`rowspan`; drop `style`, `srcdoc`, all `on*`, `script`/`style` elements. Keep the v0.8 list as the guaranteed subset and pin both with tests.
   - RESOLVED: Planning-Time Resolution 4 (the generic allowlist, with raw-text and RCDATA elements such as the textarea element left out so they fail closed).

3. **Where the "no-browser" label lives.** Locked: JSON gets `"capture":"no-browser"`; operator Markdown is unchanged. The Markdown already reports `Browser checks: not-run`. Recommendation: map LLM-04's "labels itself" to `bundle.json` `capture` plus `checks.browser: "not-run"` in both files, state that mapping in the plan's truths, and keep a generic-only Markdown line out unless the planner accepts a builder flag (it would make operator and generic Markdown diverge).
   - RESOLVED: Planning-Time Resolution 5 (label in `bundle.json` and in the generic Markdown Checks section; operator Markdown unchanged).

4. **`root/0` semantics.** Operator needs two roots: approved `_build/operator_host/bundles` (strict descendant; siblings inside the repo are denied) and a trusted chain start (repo root). Recommendation: `root/0 :: Path.t()` returns the approved bundles root; derive the chain start as the longest common ancestor of `File.cwd!()` and that root (repo root for the operator; cwd for the generic default). Not chosen: walking from `/` (rejects legitimate macOS `/tmp` and `/var` symlinks).
   - RESOLVED: Planning-Time Resolution 3, as recommended.

5. **Mutation-floor cost.** Unmeasured. Measure `mix muex --files <file>` locally once per module before setting floors; if the four new targets plus Cast and URLState exceed the 30-minute job budget, split by moving timeout, not by lowering a floor.
   - RESOLVED: measured during 13-05 Task 3 (one `mix muex --files <file>` run per target; each floor is the measured whole-number score and never below 80). Only the nightly job's `timeout-minutes` number may change if the summed runtime requires it; a floor never moves down. Planning-Time Resolution 7.

## Planning-Time Resolutions

These nine resolutions were made while writing plans 13-01 to 13-05 and are cited in those plans by number. Where one departs from a locked line of 13-CONTEXT.md, the departure is recorded in the `## Planning-time amendments` section of 13-CONTEXT.md and in ADR 0030 (plan 13-01 Task 1).

1. **Hook and behaviour surface (one redact path).** Redaction is carried by exactly one path: the Book option `bundle: [module: Mod, redact: {Module, :function}]`, with the locked 2-arity hook `(String.t(), %{kind, key}) -> String.t() | {:ok, String.t()}`. The public behaviour `Fablebook.Bundle` has only the optional callbacks `enrich/1` and `root/0`; there is no `redact` callback of any arity. Built-in rules always run first and cannot be disabled. Answers Open Question 1. Departure (a) in 13-CONTEXT.md.
2. **Selector rule.** The first segment is the Book id, the last segment is the Scenario id, and the middle segments rejoined with `/` are the Story id (Story ids can contain a slash), so a selector has at least three non-empty segments. Fewer, or an empty segment, is `:invalid_attrs` with a message beginning `Unsupported Scenario selector`; an unknown Book, Story or Scenario is `:scenario_not_found` with the same prefix; an ambiguous Book id is `:invalid_attrs`. Ids are compared by exact string equality and no atom is created from input. Departure (b) in 13-CONTEXT.md.
3. **`root/0` and chain start.** `root/0` returns the approved output root; the destination must be a strict descendant of it (the root itself is denied). The default root is the working directory at task start. The lstat chain, and the project root used for source provenance, start at the longest common ancestor of the working directory and the root (the repository root for the operator host, the working directory for the generic default). Walking from `/` is not used because it rejects legitimate system symlinks. Answers Open Question 4.
4. **Generic markup allowlist.** A broad structural, text, table, list, form-control and SVG-shape tag set plus `class`, `role`, `aria-*`, `data-*` (never `data-phx-*`) and a short list of content attributes; `href` and `src` only with relative, `http`, `https`, `mailto` or `tel` values after entity decoding; `id`, `on*`, the inline-style attribute, `srcdoc`, csrf and session names and comments are always dropped. Raw-text and RCDATA elements other than the two the tokenizer handles (script and the style element) are not listed, so they fail closed; this includes the textarea element, which the operator host does not render. The v0.8 13 tags and 4 attributes stay a subset and are pinned by a test. Answers Open Question 2.
5. **No-browser label.** `bundle.json` carries `"capture": "no-browser"`; `checks.browser` is `not-run` in both files. The generic Markdown Checks section states `no-browser` by default; an enrichment `:checks` override replaces it, so the operator Markdown golden stays byte-identical. A label line in the operator Markdown is a separate follow-up PR. Answers Open Question 3.
6. **Generic citations.** Citations are `%{"kind" => to_string(kind), "id" => id}` rows in declared order from the entry; the Markdown shows a kind and id table or the line `No citations declared.`; `situation.supporting_citations` is empty unless an enrichment supplies it. Evidence pointers, claims and pins belong to host enrichment, never to the generic builder.
7. **Mutation floors measured, then set.** Each new floor target is measured once locally and the floor is the measured whole-number score, at least 80, ratchet-only, weekly lane only. If the summed runtime exceeds the nightly job's timeout, only that one number may be raised. Answers Open Question 5.
8. **PR sequencing.** PR-A is plan 13-01 (definition and dependency PR, no `lib/` and no `.github/` path), merged green first (ADR 0021). PR-B is plans 13-02 and 13-03 together. PR-C is plans 13-04 and 13-05; 13-04 may ship earlier as its own additive PR because no module is defined twice until 13-05 deletes the host task.
9. **Task start-up and bounded render.** The task uses `@requirements ["app.config"]` and does not start the application (`Mix.Task.run` is banned in `lib/`). Renders and the hook run through `Bounded.run/2`, an unlinked monitored process killed on timeout, with typed `:render_timeout` and `:render_failed` errors. A host whose components need a running endpoint gets a typed `:render_failed` rather than a crash; that limit is documented in the task docs. ADR 0030 records the transient-process reading of ADR 0005 (assumption A6).

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / OTP (latest lane) | all tests | yes | 1.20.4 / OTP 29.1.2 (`.tool-versions`) | none needed |
| Floor lane toolchain | floor tests | CI only (1.18.5 / OTP 27.3.4.9 per `.github/actions/setup/action.yml`); local via `bin/lane floor` | n/a | hosted CI |
| `lazy_html` precompiled NIF fetch | root test env (PR-A) | yes in CI hosts today | 0.1.16 | none (oracle fallback: host test dir) |
| Brand source cache | v0.8 operator tests | yes (`.cache/brand_sources` present; `bin/fetch_brand_sources`) | n/a | CI fetches |
| `act` | local workflow runs | not probed; existing no-retry stop applies (CLAUDE.md) | n/a | hosted CI |
| Docker | none required | n/a | n/a | n/a |

**Missing with no fallback:** none. **Note:** `bin/verify_operator_host_prod` requires `openssl` and a resolvable `origin/main` (`FABLEBOOK_BASE_REF`) for the boundary step.

## Validation Architecture

`workflow.nyquist_validation` is `true` [VERIFIED: .planning/config.json]. Local timings below were measured this session unless marked unmeasured.

### Test Framework
| Property | Value |
|----------|-------|
| Framework | ExUnit + StreamData 1.4.0 (properties) + Muex 0.13.1 (weekly mutation) |
| Config file | `mix.exs`, `test/test_helper.exs`, `test/mutation_floor.exs`, `.credo.exs` |
| Quick run command | `mix test test/fablebook/html test/fablebook/bundle --warnings-as-errors` |
| Full suite command | `mix ci` (core, about 8-11 min hosted) and the floor lane `mix test --warnings-as-errors --include prod_guard` under `FABLEBOOK_FLOOR=1` (`bin/lane floor test`) |
| Host suite | `cd hosts/operator && mix test test/bundle_test.exs test/generic_bundle_test.exs --warnings-as-errors` (bundle_test alone: 16 tests, about 4.5 s, measured) |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| LLM-04 | Tokenizer equals lazy_html tree on generated balanced markup incl. `>`, `<`, quotes in attribute values | property (oracle) | `mix test test/fablebook/html/tokenizer_test.exs` | Wave 0 |
| LLM-04 | Fail-closed set: stray `<`, DOCTYPE, CDATA, bogus comment, duplicate attr, unterminated, over-cap, depth over 64 | unit table | same | Wave 0 |
| LLM-04 | `serialize(tokenize(x))` round-trips for accepted input; no `Regex` in module | property + source scan | same | Wave 0 |
| LLM-02 | Operator golden reproduces byte-for-byte through the new sanitizer/markdown path | golden (existing, unmodified) | `cd hosts/operator && mix test test/bundle_test.exs` | exists |
| LLM-02 | `bulk_reassignment` golden (`.md` and `.json`) reproduces through generic path | golden (new file) | `cd hosts/operator && mix test test/generic_bundle_test.exs` | Wave 0 |
| LLM-02 | Two runs byte-identical; key order independent of map construction order | property (permutation) + rerun | `mix test test/fablebook/bundle/builder_test.exs` | Wave 0 |
| LLM-02 | Generic Contract equals `Render.operator_contract/0` for the operator subject; component without attrs gives `"missing"` | parity unit | `mix test test/fablebook/bundle/contract_test.exs` (parity half needs host: place in host test) | Wave 0 |
| LLM-01 | Unknown, two-segment, four-segment, ambiguous, non-Scenario selector: typed error, no output, no new atom | unit + `existing_atom?` | `mix test test/fablebook/bundle/task_test.exs` | Wave 0 |
| LLM-01 | Sibling `bulk_reassignment` now accepted (replaces the deleted assertion) | host golden | generic_bundle_test | Wave 0 |
| SEC-04 | Synthetic secret of each rule class embedded at a random position in text node, attribute, citation, Contract text and error detail never appears in either file | property, 100 runs per PR | `mix test test/fablebook/bundle/redact_test.exs` | Wave 0 |
| SEC-04 | Idempotence (`redact(redact(x)) == redact(x)`), marker matches no rule, negative controls pass (digest, route href, `localhost`, `en_US.UTF-8`) | property + table | same | Wave 0 |
| SEC-04 | Hook: crash, throw, non-binary, timeout fail closed with `%{stage: :redact_hook}`, no output; hook cannot unredact built-ins | unit | same | Wave 0 |
| SEC-04 | Layer B: seeded detector hit after serialization returns typed error and writes nothing | unit | same | Wave 0 |
| SEC-04 | Containment: absolute/relative/prefix-sibling/re-entering paths, root itself, symlink parent/dangling/leaf, conflicting and symlinked existing artifacts, lstat-to-write race via staged rename; identical rerun is no-op (inode unchanged) | table in tmp dir | `mix test test/fablebook/bundle/publish_test.exs` | Wave 0 |
| SEC-04 | Each security test names the mutant it kills; removing a rule or containment check fails | mutation | `MIX_ENV=test elixir test/mutation_floor.exs` (weekly/dispatch/release-please) | Wave 0 (floor entries) |
| prod exclusion | Task and `OperatorHost.Bundle` absent in host prod build; present in dev/test | script + contract | `bin/verify_operator_host_prod` (existing probes, lines for `bundle_probe` and `production_probe`); plus `mix test test/contract/prod_guard_test.exs --include prod_guard` | probes exist; refutation added in PR-A |
| prod exclusion | Positive control: `Mix.Task.get("fablebook.bundle")` present in dev/test | new test file (A, allowed) | root `test/fablebook/bundle/task_test.exs` | Wave 0 |
| Process rule | Render timeout leaves no extra process or registered name | unit | task_test | Wave 0 |

### Sampling Rate and cheapest-first order
1. `bin/planning_health` (0.5 s measured).
2. `mix format --check-formatted`; `mix compile --warnings-as-errors`.
3. Cheap contract set: `mix test test/contract/banned_calls_test.exs test/contract/dependency_budget_test.exs test/contract/tarball_test.exs test/contract/sweep_evidence_lock_test.exs test/contract/mutation_floor_discovery_test.exs` (127 passed, about 5 s, measured). Also `test/planning` for the ADR 0021 diff rule.
4. `bin/verify_root_dependency_boundary` (self-test plus diff against `origin/main`; PR-A only changes its verdict).
5. `mix credo --strict`.
6. New focused tests (tokenizer, redact, publish, builder, task).
7. Host: `cd hosts/operator && mix test test/bundle_test.exs --warnings-as-errors` (v0.8 parity), then the new golden file.
8. One-time after the lock change: `mix test test/contract/tier_sweep_test.exs` (heavy; recorded graph cost minutes; check that adding test-only deps does not move its inventory, since Phase 12's identical additions did not).
9. `bin/verify_operator_host_prod` (compiles dev, test and prod with cleans; cost unmeasured here, run once before push).
10. `mix ci` core and the floor lane locally via `bin/lane`; then publish PR (standing authorization INT-20261109-01) and wait for exact-head hosted CI.
11. Mutation floors: measure locally once per new target; weekly lane only.

### Wave 0 Gaps
- [ ] `test/fablebook/html/tokenizer_test.exs`, `test/fablebook/bundle/{redact,publish,builder,contract,task}_test.exs` and a StreamData generator helper under `test/support/`.
- [ ] `hosts/operator/test/generic_bundle_test.exs` plus `hosts/operator/test/fixtures/bundles/bulk_reassignment.{md,json}`.
- [ ] New floor entries in `test/mutation_floor.exs` after first measured score.
- [ ] `ci.yml` host test lines rewritten to the shared-suffix brace glob `test/{bundle,operator_host,controls_security,generic_bundle}_test.exs` (PR-C; 246 lines, no line over 120 characters; resolve by pattern, not line number).

### Genuinely needs the owner
Nothing in the four requirements needs human judgment: all are mechanical, property, golden or script checks. Owner-only residuals: accepting the first measured mutation floors (ratchet baseline) if the planner wants an owner stop, and the one-way public choices in Open Questions 1 and 4 if not resolved by recorded intent. Everything else follows INT-20261204-06 (automate first).

## Security Domain

`security_enforcement` is enabled, ASVS level 1 [VERIFIED: .planning/config.json:workflow.security_enforcement, security_asvs_level].

### Applicable ASVS Categories
| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2/V3 Authentication, Session | no | dev-only task; prod absent |
| V4 Access Control | yes (filesystem) | root-confined `--out`, lstat chain, strict-descendant rule |
| V5 Input Validation | yes | selector of at least 3 segments (Book id, Story id with any inner `/`, Scenario id) compared by exact string to catalog ids (Planning-Time Resolution 2); OptionParser strict, one `--out`; tokenizer fail-closed with caps; no atoms from input (ADR 0004) |
| V6 Cryptography | minimal | `:crypto.hash(:sha256, ...)` only for `render_digest`; no custom crypto |
| V7 Error handling and logging | yes | closed `Fablebook.Error` types; messages and `details` pass through redaction; no stack traces to output |
| V8 Data protection | yes | two-layer redaction, no entropy rule, idempotent markers |
| V12 Files | yes | exclusive create, staged rename, identical-rerun no-op, no partial output on failure |

### Known Threat Patterns
| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Path traversal, symlink escape, TOCTOU between check and write | Tampering | lexical check, lstat chain re-run before write, `[:exclusive]` writes into a staged dir, rename |
| Secret in attribute, text node, citation, Contract text, error detail | Information disclosure | Layer A over every leaf string and key, then Layer B verify that rewrites nothing |
| Markup injection (script, event handlers, `javascript:`, comments) | Tampering | allowlist, drop `on*`, scheme filter, comments dropped, fail closed on bogus constructs |
| Markdown structure injection (fence, pipes) | Tampering | backtick-run-aware fence and `table_cell` escaping (ported) |
| Hostile Scenario hangs or raises | Denial of service | bounded render process, typed `:render_timeout`/`:render_failed` |
| Hook leaks or unredacts | Information disclosure | hook runs after built-ins and before Layer B; crash or non-binary fails closed |
| ReDoS on 128 KB inputs | Denial of service | linear rules, byte cap before rules, time-bounded property |
| Prod reachability of the task | Elevation | compile-time `Mix.env()` wrap, runtime refusal, prod probes |

## Plan Decomposition and Delivery Structure

Constraints from the repo: at most 5 plans per phase; every phase ends in a merged green PR; ADR 0021 pair rule; ci.yml has no spare job or lines; `bin/planning_health` routes phase 13.

| Plan | PR | Touches | Depends on | Notes |
|------|----|---------|------------|-------|
| 13-01 Definition, dependency and ADRs | PR-A | `docs/adr/0030-*.md`, `docs/adr/README.md` (new row, format: `| [0030](0030-....md) | title |`), ADR 0018 amendment, `mix.exs`, `mix.lock`, `mix.floor.lock`, `bin/verify_root_dependency_boundary` (+ self-test lists), `test/support/sweep_evidence.ex`, `hosts/operator/test/bundle_test.exs` (delete the sibling-rejection assertion only), `test/contract/prod_guard_test.exs` (add prod-absence refutation) | none | No `lib/**`, no `.github/**`. Both test edits pass on current main (the refutation is vacuous until PR-C; the positive control is a new file in PR-C). Template: ADR 0029 (sections: Status, Context, Decision, Alternatives considered, Reversal trigger, Evidence). Status line style: `Accepted for Phase 13 Plan 13-01 · 2026-12-04 · Cites: ADR 0010, ADR 0018, ADR 0028, ADR 0029, LLM-04`. ADR 0030 must (a) justify root `lazy_html` test-only, (b) supersede ADR 0028's "root locks unchanged" sentence, (c) record the oracle-only scope and the host-test-dir fallback as reversal trigger. ADR 0018 amendment adds `Fablebook.HTML.Tokenizer` (original code, `@moduledoc false`) to the vendored list and notes Q20 answered yes; ADR 0018 line 11 already lists `lazy_html` under dev/test. |
| 13-02 Tokenizer and Markup | PR-B (part 1) | `lib/fablebook/html/tokenizer.ex`, `lib/fablebook/bundle/markup.ex`, new tests | 13-01 (oracle) | Additive lib; operator golden untouched because the host still uses its own sanitizer until PR-C |
| 13-03 Redact, Publish, hook | PR-B (part 2) | `lib/fablebook/bundle/{redact,publish}.ex`, JSON/Markdown helper ports, new tests | 13-02 (Redact walks tokens) | Could be a separate small PR for earlier CI feedback |
| 13-04 Builder, Contract, task, host layer, goldens | PR-C | `lib/fablebook/bundle.ex`, `bundle/{builder,contract}.ex`, `catalog.ex` `normalize_book` bundle key, `lib/mix/tasks/fablebook.bundle.ex`, `.credo.exs` MixEnv exclusion, `hosts/operator/storybook/operator_bundle.ex` (behaviour impl and delegates), operator Book `bundle:` key, delete host task file, `hosts/operator/test/generic_bundle_test.exs` + goldens, `ci.yml` lines 46/88, `test/mutation_floor.exs` | 13-02, 13-03 | Must not modify any existing `test/contract/**` or the v0.8 host test and golden. If it exceeds about 3 days, split a 13-05: 13-04 = generic builder and Contract over the render seam with root-level fixture-Book tests (lib additive only); 13-05 = task, host layering, deletion, goldens, CI list |

Wave order: 13-01 then 13-02 then 13-03 then 13-04 (13-05). Parallel opportunity is limited because Redact depends on tokenizer tokens; Containment/Publish (part of 13-03) is independent of the tokenizer and may be built alongside 13-02 if two executors are used (serial work stays in the current checkout per CLAUDE.md).

Risks to carry into plans:
- PR-C is the only PR that can change what the v0.8 host tests observe; run `hosts/operator` v0.8 tests locally before pushing and treat any change to `failed_shipment.md` bytes as a stop.
- The task file defines `Mix.Tasks.Fablebook.Bundle` and the host currently defines the same module; removal and addition must be one commit set (duplicate module redefinition fails under `--warnings-as-errors`).
- A `[ci skip]`-style or note-only commit after CI starts invalidates the run; keep one final head (CLAUDE.md).
- New dependency adds a one-time cache miss on core and floor for the changed lock hash (`.github/actions/setup/action.yml` keys on the lock hash); expect a longer first PR-A run, not a trend. Dialyzer rose to about 2m50s in Phase 12 for an unverified cause; new modules add to it in PR-B and PR-C, so record the Dialyzer duration per PR.

## Sources

### Primary (HIGH confidence, read or probed this session)
- `.planning/phases/13-library-scenario-bundle/13-CONTEXT.md`, `.planning/REQUIREMENTS.md` (LLM-01/02/04, SEC-04), `.planning/ROADMAP.md` Phase 13, `.planning/config.json`, `.planning/VERIFICATION.md`, `.planning/CI-PERFORMANCE.md`, `.planning/research/2026-12-04-library-scenario-bundle-lens-findings.md`
- `mix.exs`, `mix.lock`, `mix.floor.lock`, `hosts/operator/mix.exs`, `hosts/operator/mix.lock`, `hosts/operator/mix.floor.lock`, `.credo.exs`, `.github/workflows/ci.yml`, `.github/actions/setup/action.yml`
- `lib/fablebook/{catalog,render,error,telemetry,story,component_info}.ex`, `lib/fablebook/router.ex`, `lib/mix/tasks/compile.fablebook.ex`
- `hosts/operator/storybook/{operator_bundle,operator_book}.ex`, `hosts/operator/storybook/mix/tasks/fablebook.bundle.ex`, `hosts/operator/test/bundle_test.exs`, `hosts/operator/test/fixtures/bundles/failed_shipment.md`
- `bin/verify_root_dependency_boundary`, `bin/verify_operator_host_prod`, `bin/floor_lock`, `bin/planning_health`
- `test/contract/{dependency_budget,banned_calls,prod_guard,sweep_evidence_lock,mutation_floor_discovery,tarball}_test.exs`, `test/planning/contract_rule_test.exs`, `test/support/sweep_evidence.ex`, `test/mutation_floor.exs`
- ADRs 0005, 0006, 0008, 0010, 0018, 0021, 0028, 0029
- Elixir 1.20.4 `Mix.Tasks.App.Config` source (`lib/mix/lib/mix/tasks/app.config.ex`) in the local asdf install
- `lazy_html` 0.1.16 source (`_build/operator_host/core/deps/lazy_html/lib/lazy_html.ex`, `hex_metadata.config`)
- Local probes: `mix run --no-start` in `hosts/operator` (render and telemetry facts), `mix test` for the cheap contract set (127 passed, about 5 s) and host `bundle_test.exs` (16 passed, about 4.5 s), `bin/planning_health` (0.5 s), `mix hex.info` for the four packages

### Secondary (MEDIUM)
- `.claude/CLAUDE.md` STACK notes (CVE floors, F7 canonical JSON, F11), cited as project-recorded rather than re-verified against upstream advisories this session.

### Tertiary (LOW)
- Redaction rule shapes (gitleaks-derived) were not re-fetched; they are `[ASSUMED]` until the plan pins them with tests and negative controls.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH, one test-only dependency already proven in this repo's host lanes.
- Architecture: HIGH for the task, render and containment facts (probed); MEDIUM for the generic Markdown renderer and `root/0` design (open questions 3, 4).
- Pitfalls: HIGH for the guard and test-coupling findings (read from source); MEDIUM for redaction false-positive and mutation-time risks (unmeasured).

**Research date:** 2026-12-04
**Valid until:** 2026-12-18 (repository-state findings change with any merge to main; re-check locks and `ci.yml` line numbers before planning if main moves)

# Phase 13: Library Scenario Bundle - Context

**Gathered:** 2026-12-04
**Status:** Ready for planning

<domain>
## Phase Boundary

Promote the host-private v0.8 bundle generator into the library. Any host app that mounts Fablebook runs `mix fablebook.bundle <book>/<story>/<scenario> [--out DIR]` and gets a redacted, deterministic, labelled "no-browser" `BUNDLE.md` and `bundle.json` (`fablebook.bundle/1`) for one compiled Scenario selected by its string id. Delivers LLM-01, LLM-02, LLM-04 and SEC-04 only. Out of scope: other selectors, `--browser`, allocator, `context/` layouts, Controls state in bundles, release, tag or deploy. The v0.8 operator golden and its contract tests stay byte-identical and untouched in the implementation PR (ADR 0021).

</domain>

<decisions>
## Implementation Decisions

### Tokenizer and sanitizer
- Vendored `Fablebook.HTML.Tokenizer` (`@moduledoc false`): a pure binary-pattern tokenizer, no regex, returning `{:ok, tokens} | {:error, reason}`. Tokens are `{:open, name, attrs, self_closing?}`, `{:close, name}`, `{:text, raw}` and `{:comment, raw}`, with a matching `serialize/1`. It fails closed on anything the HTML spec would recover from: stray `<`, `<!DOCTYPE`, CDATA, bogus comments, duplicate attributes and unterminated input. Names are ASCII-lowercased, entities are never decoded and text stays raw. It handles quoted `>` in attribute values, boolean attributes, void elements and raw-text elements, with byte and token caps — **Reversibility:** costly — the vendored-over-gateway choice was fixed by Q20 and is decided; the module is internal, so the token shape is reversible until CANON-07, CORE-14 or UX-07 couple to it.
- Policy lives in a separate `@moduledoc false` module (`Fablebook.Bundle.Markup`): tag and attribute allowlists, dropping `id`, `data-phx-*`, csrf/session attributes and comments, dropping `on*` and `javascript:` values, whitespace-only gap collapse, balance and depth (64) checks, and canonical re-serialization. The tokenizer stays policy-free because later requirements reuse it.
- Canonical serialization is locked to byte parity with the v0.8 golden `hosts/operator/test/fixtures/bundles/failed_shipment.md`, including interior text whitespace and the 131_072-byte cap, and changes nothing else — **Reversibility:** one-way — once `fablebook.bundle/1` goldens exist, serialization changes break them.
- `lazy_html` becomes a root test-only oracle dependency, with the ADR 0018 vendored-list amendment and a short ADR 0030 for the test dependency, following the ADR 0029 precedent. Oracle properties generate well-formed, balanced markup only, including `>`, `<` and quotes inside attribute values — **Reversibility:** costly — a new root dependency touches `mix.lock` and `mix.floor.lock`; if lock churn proves unacceptable, fall back to running the oracle from `hosts/operator/test`.

### Redaction and containment (SEC-04)
- Two layers, redact then verify. Layer A is a pure `Fablebook.Bundle.Redact` over the assembled bundle data: every leaf string and key (situation, Contract text, citations, error details) plus tokenizer-level text nodes and decoded attribute values. Layer B runs after serialization over `BUNDLE.md`, every decoded string in `bundle.json` and the staged files. It rewrites nothing; any detector hit returns a typed error and writes nothing. Env values enter as data so rules stay pure and deterministic. The v0.8 reject-on-authored-private-text pre-check stays for parity — **Reversibility:** reversible — it is internal layering; reject-versus-redact for authored text is costly because of golden parity, so it is kept.
- Closed rule ids `path`, `env`, `url-credentials`, `secret`, `token`, `custom` with a fixed marker `[redacted:<rule>]`. The marker carries no hash, matches no rule (idempotence) and avoids `<` so it cannot break the tokenizer — **Reversibility:** costly — goldens and consumers will read the markers.
- Built-in rule set (add rules later, never delete without a mutation-proven reason): `file://` and Windows/UNC paths; POSIX paths only under known OS roots plus the literal cwd and build path; env values from the current process env only (at least 8 bytes and a secret-like variable name, or at least 4 bytes for `USER`/`LOGNAME`/`HOSTNAME`), longest first; URL credentials and sensitive query values; IPv4 except `127.0.0.1`/`0.0.0.0`; gitleaks-derived AWS, GitHub, JWT, Slack, Stripe, GCP, npm and PEM shapes plus `Bearer` and `password|secret|api_key|authorization|cookie` assignments; `_csrf_token`, `phx-session`, `phx-static`, `phx-sticky` values. No entropy-based rule, because digests such as `render_digest` must pass through. Negative controls: digests, route hrefs, `localhost` and `en_US.UTF-8` — **Reversibility:** reversible.
- `redact:` hook is a public contract: `(String.t(), %{kind: :text | :attr | :citation | :contract | :detail, key: term()}) -> String.t()` (or `{:ok, binary}`). It runs after the built-ins and before Layer B, so it can only add redactions. A crash, throw, non-binary return or timeout fails closed with `:invalid_scenario` and `%{stage: :redact_hook}`, with no output. Built-ins cannot be disabled. It is configured as a `{Module, :function}` on the Book declaration, because Mix tasks cannot take funs, config funs break releases, and `compile_env` is banned (ADR 0005/0008) — **Reversibility:** one-way — a published hook signature and context shape bind adopters at 1.0.
- Output containment keeps the v0.8 lexical check, lstat chain, exclusive staged write plus rename and identical-rerun no-op, with the root parameterized: default `File.cwd!()` at task start, default `--out` `_build/fablebook/bundles/<scenario-id>`. `--out` outside the root, symlink escapes and a differing existing destination return `:path_rejected` with no partial output. An identical existing destination remains a successful no-op, because LLM-02 requires byte-identical reruns, so SEC-04's "existing destinations" means non-identical ones — **Reversibility:** reversible.

### Library architecture
- Public surface: add `Mix.Tasks.Fablebook.Bundle` and one behaviour `Fablebook.Bundle` (optional callbacks `enrich/1`, `redact/1`, `root/0`), taking public modules from 7 to 9 of the 25-module cap (Q24b counts Mix tasks). Everything else (`Tokenizer`, `Bundle.Builder`, `Contract`, `Redact`, `Publish`, `Markdown`, `JSON`, `Markup`) is `@moduledoc false` — **Reversibility:** costly — the behaviour's callback shape is public.
- The task resolves the selector to exactly three string segments and matches them against Book `id` strings from `Catalog.compiled_modules/1` (`function_exported?(m, :__fablebook_book__, 0)`), then `Catalog.build` and `Catalog.resolve/4`. No atom is created from input. Unknown selector returns `:scenario_not_found`; ambiguous or non-Scenario returns `:invalid_attrs`; both use existing closed error types. It uses `@requirements ["app.config"]` because `Mix.Task.run` is banned in `lib/` (`banned_calls_test.exs`), and probes early whether telemetry must be started — **Reversibility:** reversible.
- The generic Contract is derived from `ComponentInfo.fetch(module, function)` plus the function doc from `Code.fetch_docs`, with a parity test that the generic Contract equals `Render.operator_contract/0` for the operator subject. No new keys appear inside `contract`; optional attr `values`/`default` keys are deferred. A LiveComponent or LiveView subject yields `status: "missing"` — **Reversibility:** costly — Contract shape is part of the frozen `fablebook.bundle/1` fields.
- Frozen v0.8 top-level keys stay exactly as emitted: schema, ids, `scenario_source`, task, situation, markup, `render_digest`, citations, files, checks, `est_tokens`, plus provider-only `source_sha`, `brandbook_inventory_pin` and `checks.source_verification`. Add only `"capture":"no-browser"` to the JSON now; the operator Markdown "no-browser" label line waits for an optional follow-up PR because it changes the golden — **Reversibility:** one-way — published schema fields.
- The Logistify-specific layer (pin check via `System.cmd`, claim validation, the 8 JSON pointers, private-text refusal, strict `_build/operator_host/bundles` root) stays in `hosts/operator` as a module implementing `Fablebook.Bundle`; the operator golden reproduces byte-for-byte. `OperatorHost.Bundle.{build_artifacts, sanitize_markup, render_evidence}` stay as thin delegates so v0.8 tests keep calling them. Second golden: `bulk_reassignment` through the generic path with no enrichment, proving host-agnosticism — **Reversibility:** reversible.
- Rendering uses the v0.10 seam (`Render.fragment`/`render` with `:bundle`) wrapped in a bounded `Task` for `:render_timeout` and typed `:render_failed`, never `content_digest`; `render_digest` stays `sha256` of the final, redacted, sanitized markup — **Reversibility:** reversible.
- Production exclusion: the library task module is wrapped in `if Mix.env() != :prod`, keeping `bin/verify_operator_host_prod` unchanged (`Mix.Task.get("fablebook.bundle") == nil`), plus a runtime dev/test refusal and a `Code.ensure_loaded?` refutation in the production guard host. Internal modules are inert and may ship in prod — **Reversibility:** reversible.

### Delivery sequencing and verification
- ADR 0021: a test-only definition PR first (delete the sibling `bulk_reassignment`-rejection assertion, add the prod-absence assertion), merged green before the implementation PR. The implementation PR adds only new test and golden files, deletes the host `fablebook.bundle` task (a duplicate module name will not compile) and edits no existing contract test or golden. An optional later PR migrates delegate-based tests and adds the Markdown label. Plan 1 (tokenizer, ADR amendments) can ship as its own small PR if lock churn needs isolating — **Reversibility:** reversible.
- Cheap checks first: `mix compile --warnings-as-errors`, `test/contract` style, banned-calls and dependency_budget tests, the planning-state check, then tokenizer and redaction properties (100 runs per PR), then goldens, then hosted CI. Add `Redact`, `Containment` and the tokenizer/sanitizer to `test/mutation_floor.exs` with floors set from the first measured score (ratchet-only), weekly lane only; each security test records the mutant it kills. Add no CI job (`ci.yml` is 246 of 250 lines).

### Decided autonomously
- [Library architecture] Q: "Internal module names and file layout under lib/fablebook/bundle/" → Selected: "Tokenizer, Markup, Builder, Contract, Redact, Publish, Markdown, JSON as moduledoc-false modules" — renaming internal modules is a local refactor.
- [Library architecture] Q: "How the task starts the app" → Selected: "@requirements app.config plus an early probe for telemetry" — a one-line change if the probe fails.
- [Tokenizer] Q: "Depth and token limits" → Selected: "131_072 bytes for parity, depth 64, token cap proportional to bytes" — limits are constants that surface only as :render_failed.
- [Redaction] Q: "Exact regexes and the env-name heuristic" → Selected: "gitleaks-derived shapes and the heuristic above, no entropy rule" — adding rules is additive and tests pin the negatives.
- [Containment] Q: "Default --out location" → Selected: "_build/fablebook/bundles/<scenario-id>" — a default path change is a one-line edit with no stored data.
- [Testing] Q: "Property run counts and generators" → Selected: "100 runs per PR, a heavier run in the weekly lane" — counts are test configuration.

### Claude's Discretion
- Test file placement and naming, internal helper boundaries, error `details` keys beyond `stage`, and the wording of task output lines. All user-visible wording follows GLOSSARY.md (Scenario, never "variant").

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `hosts/operator/storybook/operator_bundle.ex` (866 lines): path containment (`lexical_path_safe?`, lstat chain, staged write, identical-rerun no-op), `stable_json`, `table_cell`, `longest_backtick_run`, runtime-attribute stripping, source-pin and claim validation (host layer).
- `Render.fragment/prepare/render_prepared/render` (v0.10 seam), `Render.operator_contract/0`, `ComponentInfo.fetch`, `Catalog.compiled_modules/1`, `Catalog.build`, `Catalog.resolve/4`, `lib/mix/tasks/compile.fablebook.ex` (beam filter pattern).
- Test infrastructure: `stream_data` and `muex == 0.13.1` (ADR 0029), `test/mutation_floor.exs`, `test/contract/banned_calls_test.exs`, `dependency_budget_test.exs`, `bin/verify_operator_host_prod`, `bin/planning_health`.

### Established Patterns
- Public modules carry docs; everything else is `@moduledoc false` (7 public today). Closed `Fablebook.Error` types. Strings only from input (ADR 0004). No processes started in the host (ADR 0005/0008).
- Contract tests are never edited in the same PR as the implementation they guard (ADR 0021).

### Integration Points
- `hosts/operator` Book and Scenarios (`operator/dispatcher_recovery/failed_shipment` and `bulk_reassignment`), its `bundle_test.exs` (652 lines) and fixtures, `bin/verify_operator_host_prod`, root `mix.exs` and both lockfiles, ADR 0018 and a new ADR 0030.

</code_context>

<specifics>
## Specific Ideas

- Two goldens: the existing operator "A failed shipment" golden (unchanged bytes) and a second golden for `bulk_reassignment` produced by the generic path.
- The no-browser label appears in `bundle.json` now (`"capture":"no-browser"`); the operator Markdown golden changes only in an optional later PR.
- Evidence and lens findings: [lens findings](../../research/2026-12-04-library-scenario-bundle-lens-findings.md) and [recommendation](../../research/2026-12-04-next-milestone-recommendation.md).

</specifics>

<deferred>
## Deferred Ideas

- Other selectors, `--browser` capture, allocator, focus modes, `context/` folders, zip download, JSON Schema validation and the workbench "Copy for LLM" button (later owners).
- Optional Contract attr `values`/`default` keys, and the operator Markdown "no-browser" label line (separate follow-up PR).
- Redacting rather than rejecting authored private text (golden-parity policy, revisit later).

</deferred>

## Planning-time amendments

Append-only record, added while planning (2026-12-05). The locked decision text above is unchanged; these two lines state where the plans depart from it, why, and where the departure is mirrored (ADR 0030 in plan 13-01 Task 1; Planning-Time Resolutions 1 and 2 in 13-RESEARCH.md).

- **(a) No `redact/1` behaviour callback.** "Library architecture" lists optional callbacks `enrich/1`, `redact/1` and `root/0`. The plans ship `enrich/1` and `root/0` only. Redaction is carried by one path: the Book option `bundle: [module:, redact: {Module, :function}]` with the locked 2-arity hook from "Redaction and containment". Rationale: a 1-arity callback has no defined input, and a second configuration path for one capability would be a second one-way public surface that must be kept in step with the first. The behaviour stays smaller and the published hook contract is unchanged. Public module count is unchanged (9 of 25).
- **(b) Selector is at least three segments, not exactly three.** "Library architecture" says the task resolves the selector to exactly three string segments. The plans use: first segment is the Book id, last segment is the Scenario id, and the middle segments rejoined with `/` are the Story id, so at least three segments. Rationale: Story ids can contain a slash (the catalog already has such ids), so an exact-three rule would make those Scenarios unselectable. Every exactly-three selector behaves as locked; fewer than three, or an empty segment, still fails with `Unsupported Scenario selector`.
- **(c) Bounded render uses an unlinked `spawn_monitor` with a timeout instead of a linked `Task`.** "Library architecture" says bounded Task. The plans use `Fablebook.Bundle.Bounded` (`spawn_monitor` plus `receive ... after`), so a crashed or slow render cannot take down the Mix task and leaves no linked or registered process behind. It is a transient dev-task process, not a host process, so ADR 0005 (zero processes started in the host) holds; ADR 0030 records the reasoning.

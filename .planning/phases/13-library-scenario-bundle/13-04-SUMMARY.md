---
phase: 13-library-scenario-bundle
plan: 04
subsystem: bundle-builder
tags: [builder, contract, markdown, json, selector, behaviour, redaction-wiring, sec-04]
requires: [13-02, 13-03]
provides:
  - Fablebook.Bundle.Builder (build/2, render_evidence/2, artifacts/2, digest/1)
  - Fablebook.Bundle.Contract (derive/1)
  - Fablebook.Bundle.Markdown (render/1 with section overrides)
  - Fablebook.Bundle.JSON (encode/1, sorted keys plus trailing newline)
  - Fablebook.Bundle.Selector (parse/1, resolve/2)
  - Fablebook.Bundle (public behaviour, optional enrich/1 and root/0)
  - "Catalog Book key bundle: [module:, redact:] validated in normalize_book/2"
affects: [13-05]
tech-stack:
  added: []
  patterns: [closed enrichment map, fixture Books under test/support, mutant-named tests, Application env as a per-run scenario input for sync properties]
key-files:
  created:
    - lib/fablebook/bundle.ex
    - lib/fablebook/bundle/builder.ex
    - lib/fablebook/bundle/contract.ex
    - lib/fablebook/bundle/json.ex
    - lib/fablebook/bundle/markdown.ex
    - lib/fablebook/bundle/selector.ex
    - test/support/fablebook/bundle_fixtures.ex
    - test/fablebook/bundle/builder_test.exs
    - test/fablebook/bundle/contract_test.exs
    - test/fablebook/bundle/markdown_test.exs
    - test/fablebook/bundle/selector_test.exs
    - test/fablebook/catalog_bundle_option_test.exs
  modified:
    - lib/fablebook/catalog.ex
key-decisions:
  - "Builder options: redact (a Redact context, carries the hook), project_root, enrich (1-arity or nil), timeout (default 10_000 ms); the host task builds the context and passes it"
  - "Enrichment :markdown overrides: task, situation_note and checks replace the section body; evidence replaces the whole citations section including its heading, so a provider can use its own heading"
  - "An enrichment checks entry may not claim a Browser run (browser must stay not-run), so the no-browser label cannot be contradicted"
  - "Contract function doc is the Code.fetch_docs text cut before the Phoenix-generated Attributes and Slots sections; an empty remainder is null; this is what makes operator parity exact"
  - "The generic Contract missing text drops the v0.8 BND-02 sentence (not in any golden)"
requirements-completed: [LLM-01, LLM-02, LLM-04, SEC-04]
duration: ~3 h (approximate, start time not recorded)
completed: 2026-12-05
status: complete
commits: 3
plan_head_before: 49882c82b8486bb20f58aecb6d4b90fc13bc69dc
plan_head_after: ab210ffff1c77d17029e21d491328ed91e5c4000
actuals:
  tokens: 28000
  tasks: 3
  commits: 3
---

# Phase 13 Plan 04: Generic Builder, Selector, Behaviour and Book Option Summary

A host-agnostic pipeline from one resolved catalog Scenario to a redacted, deterministic, `no-browser` `BUNDLE.md` and `bundle.json` pair, with the generic Contract, string-only selector, the public `Fablebook.Bundle` behaviour and the Book `bundle:` option. Additive `lib/` plus one small `catalog.ex` change; no existing test, golden or contract file changed.

## Accomplishments

- `Builder.build/2`: bounded render (`:render_timeout`, `:render_failed`), sanitize with the generic policy and the hook-aware `Redact.transform/1`, enrich (before any redaction), Layer A over every content carrier in one `Redact.guarded/3` pass, Markdown, sorted-key JSON, Layer B over both artifacts. `data` carries exactly the frozen v0.8 keys plus `capture: "no-browser"` plus provider-only `fields`; `render_digest` is the sha256 of the final markup and `content_digest` is never used. Errors pass through `Redact.error/2`.
- `Contract.derive/1` equals `Render.operator_contract/0` for the operator subject; no attrs and no slots, or a module subject, is `missing` with a null declaration.
- `Markdown.render/1` reproduces `failed_shipment.md` byte for byte when the golden's own segments are passed as overrides (test reconstructs them from the file). Hostile title, text, citation kind and id cannot add headings or break the fence or table (backtick-run-aware fences and code spans, escaped pipes, line-leading markers).
- `Selector.parse/1` (at least three non-empty segments; middle segments rejoined with `/` are the Story id) and `Selector.resolve/2` (exact string compare against compiled Books; ambiguity is `:invalid_attrs`); no atom is created (100-run atom-count property plus `String.to_existing_atom` checks).
- `Fablebook.Bundle` public behaviour with only optional `enrich/1` and `root/0`, plus the redact hook contract documented; public module count is 8.
- `Catalog.normalize_book/2` validates `bundle: [module:, redact: {Module, :function}]` (keyword or map, only those keys, shape only) and carries `bundle: %{module:, redact:}` on the Book; bad shapes are the closed `:invalid_attrs`.
- SEC-04 end to end: a 100-run property embeds every rule class in the Scenario description, a rendered text node, an attribute value, a citation id and a source path fragment, builds, publishes through `Publish.write/3` and checks both files raw and as numeric references; plus an enrichment-detail property, a per-class hook table (encoded leak refused at `:verify`, raw leak redacted again), the compile-time Contract fixture and the env-value carrier.

## Task Commits

1. Task 1 (tracer): `6b854bf` feat(13-04): tracer from catalog entry to published bundle files
2. Task 2: `0638904` feat(13-04): enrichment, both redaction layers, bounded render and carrier property
3. Task 3: `ab210ff` feat(13-04): selector, public bundle behaviour and the Book bundle option

## Verification

| Command | Result |
|---|---|
| `mix test test/contract/style_attr_test.exs test/fablebook/bundle/builder_test.exs --warnings-as-errors` (Task 1 gate) | 8 passed |
| `mix test test/contract/style_attr_test.exs test/fablebook/bundle --warnings-as-errors` (Task 2 gate) | 272 passed (19 properties) |
| `mix test test/contract/style_attr_test.exs test/contract/banned_calls_test.exs` and selector, option and catalog tests (Task 3 gate) | 118 passed; 20 passed |
| `mix format --check-formatted`, `mix compile --warnings-as-errors` | pass |
| `mix credo --strict` | no issues |
| `mix dialyzer` | 0 errors |
| `mix xref graph --format cycles --label compile-connected --fail-above 0` | No cycles found |
| `mix docs --warnings-as-errors` | pass |
| `mix test --warnings-as-errors` (full root) | 903 passed (24 properties), 16 excluded |
| `mix test test/contract --include prod_guard --include release` | 417 of 418; 1 environmental failure (tarball, `lib/.DS_Store`) |
| `cd hosts/operator && mix test test/bundle_test.exs --warnings-as-errors` | 16 passed (v0.8 parity unmodified) |
| `grep -n '@callback' lib/fablebook/bundle.ex` | exactly 2 lines (`enrich/1`, `root/0`); `@callback redact` count 0 |
| public module count (`grep -L 'moduledoc false' ...`) | 8 |
| `grep -n 'content_digest\|alias Fablebook.Bundle.JSON'` on builder and markdown | no hit; `grep -ic logistify` 0 each |
| `grep -rn 'AKIA\|ghp_'` over the builder test and fixtures | no hit |
| `git diff --name-status origin/main...HEAD` | 12 additions plus `lib/fablebook/catalog.ex`; no `.github/`, no existing test or contract file |
| `bin/planning_health`, `mix ci`, `bin/lane floor test`, Muex mutation run | not-run (left to the orchestrator and hosted CI; mutation floors belong to 13-05) |
| Hosted CI on the exact head | not-run (no push, per instructions) |

Known local failure: `test/contract/tarball_test.exs` fails with `missing: "lib/.DS_Store"`, a gitignored untracked macOS artifact; left in place, not a regression.

## Contracts 13-05 depends on

- `Selector.parse(string) :: {:ok, {book, story, scenario}} | {:error, Error}`; `Selector.resolve(modules, triple) :: {:ok, %{book_module, book, entry, ids}} | {:error, Error}`. `book.bundle` is `%{module: atom | nil, redact: {atom, atom} | nil}`. Messages begin `Unsupported Scenario selector`; ambiguity is `:invalid_attrs`.
- `Builder.build(%{ids: %{"book","story","scenario"}, entry: entry}, opts)` returns `{:ok, %{markdown, json, data}}`. `opts`: `redact:` (a `Redact.new/1` context, default `Redact.new()`), `project_root:` (absolute; used for `Catalog.relative_source/2`), `enrich:`, `timeout:`.
- `Builder.render_evidence(entry, opts) :: {:ok, %{markup, render_digest}}` and `Builder.artifacts(%{ids, entry, markup, render_digest}, opts)` (the digest must equal sha256 of the markup, else `:render_failed`); `Builder.digest/1`.
- Enrichment input: `%{ids, entry, markup, render_digest, project_root}`; return `{:ok, map}` with only `:task`, `:situation`, `:citations`, `:checks`, `:fields`, `:markdown` or `{:error, %Error{}}`. A raising enrichment or an invalid map is `:invalid_scenario` with `%{stage: :enrich}`.
- Publish wiring: `Publish.write(dest, built, %{root:, cwd:, verify: &Redact.verify_artifact(ctx, &1, &2)})`; Layer B inside `build/2` has already run, so a task need only publish.
- Fixture Books for the task tests: `bundle_fixture` (Story `journeys/badge`; Scenarios `ready`, `quiet`), `bundle_fixture_hooked`, `bundle_fixture_failing_hook`, `bundle_fixture_secrets` (Story `card`, Scenario `echo`, env name `Fablebook.BundleFixtures.Echo.env_name/0`, per-run text from application env keys `:bundle_echo_text` and `:bundle_echo_title`).

## Deviations from Plan

**1. [Rule 1 - Bug] Layer B hook table uses an encoded leak.** Redact re-runs the built-in rules over hook output, so a raw secret emitted by the hook is redacted again and Layer B never fires. The refusal row therefore uses the numeric-reference spelling of each class sample (preceded by a space), which only Layer B (it decodes entities) can see. A second row per class proves the raw leak is redacted again. Behaviour matches the plan's intent (a typed `:invalid_scenario` with `stage: :verify`, no result).

**2. [Rule 1 - Bug] Generated Contract doc included Phoenix's appended sections.** `Code.fetch_docs` returns the function doc with generated Attributes and Slots sections; `Contract.derive/1` cuts them so the operator Contract is equal and an undocumented component yields a null doc.

**3. Raw `detect` over `bundle.json` replaced by `verify_artifact`.** The plan asks `Redact.detect/2` over each file. Over raw JSON text a marker followed by an escaped quote (backslash) is re-detected, a property of the 13-03 skip rule, not a leak. The property uses `detect` on the Markdown file and `verify_artifact` (decoded JSON strings, the published instrument) on the JSON file.

**4. Source-path carrier uses three classes.** `Path.expand` in `Catalog.relative_source/2` collapses `//` and a leading slash becomes a relative component, so path and url-credentials samples cannot survive in a project-relative path in a recognizable form (a relative `lib/Users/x` is project content). The path carrier embeds the env, secret and token classes; the other four carriers embed all five.

**5. [Rule 2 - Missing critical functionality] Code spans pad a value ending in `]` or touching a backtick.** A redacted citation id ending in a marker followed by the closing backtick was re-detected by Layer B (the marker skip set has no backtick) and failed the build. The padded span is valid CommonMark and keeps the check fail-closed for real leaks. A title ending in a marker followed by `**` would still fail closed with a typed error (documented limit; Scenario titles are authored, not input).

**6. Credo directives.** One `credo:disable-for-next-line Credo.Check.Design.AliasUsage` in `Builder` (the plan forbids aliasing `Fablebook.Bundle.JSON`), and one `UnsafeToAtom` disable in the option test (test modules created per case).

**7. Sync test module.** `builder_test.exs` is `async: false` (application env, process-env and process-count assertions are global); the plan implied async fixtures.

## Known Stubs

None.

## Threat Flags

None. Plan threats T-13-20 to T-13-26 and T-13-33 each have a mutant-named test.

## Self-Check: PASSED

The twelve created files and the modified `lib/fablebook/catalog.ex` exist, the three commits are ancestors of HEAD, `git diff` shows no change under `.github/`, `hosts/`, `test/contract/`, `mix.exs` or the lockfiles, and `commits:` is measured from the ledger.

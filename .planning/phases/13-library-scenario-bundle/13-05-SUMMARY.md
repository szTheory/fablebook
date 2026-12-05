---
phase: 13-library-scenario-bundle
plan: 05
subsystem: bundle-task
tags: [mix-task, host-layering, golden, mutation-floors, ci, sec-04, prod-exclusion]
requires: [13-03, 13-04]
provides:
  - Mix.Tasks.Fablebook.Bundle (public task, 9th public module)
  - OperatorHost.Bundle as a Fablebook.Bundle implementation (root/0, enrich/1) with v0.8 delegates
  - Operator Book bundle key, second golden pair for bulk_reassignment
  - Four mutation floors (Tokenizer, Markup, Redact, Publish)
affects: [phase-13-delivery]
tech-stack:
  added: []
  patterns: [dependency-safe compile-time exclusion, closed enrichment map, injected redaction context for goldens]
key-files:
  created:
    - lib/mix/tasks/fablebook.bundle.ex
    - test/fablebook/bundle/task_test.exs
    - hosts/operator/test/generic_bundle_test.exs
    - hosts/operator/test/fixtures/bundles/bulk_reassignment.md
    - hosts/operator/test/fixtures/bundles/bulk_reassignment.json
  modified:
    - .credo.exs
    - .github/workflows/ci.yml
    - hosts/operator/README.md
    - hosts/operator/storybook/operator_bundle.ex
    - hosts/operator/storybook/operator_book.ex
    - test/mutation_floor.exs
    - test/fablebook/bundle/publish_test.exs
  deleted:
    - hosts/operator/storybook/mix/tasks/fablebook.bundle.ex
key-decisions:
  - "The task module is defined when Mix.env() is dev or test OR the build directory's basename is dev or test: a dependency compiles under Mix.env() == :prod whatever the host runs, so Mix.env() alone would have removed the task from every host"
  - "Mutation floors are the measured whole-number scores: Tokenizer 100, Markup 100, Redact 100, Publish 82 (after killing tests); no Builder floor"
  - "Every task failure, including every Selector error, is Mix.raise('bundle generation failed: ' <> message) with the message taken after Redact.error/2"
requirements-completed: [LLM-01, LLM-02, LLM-04, SEC-04]
duration: ~3 h (approximate, start time not recorded)
completed: 2026-12-05
status: complete
commits: 2
plan_head_before: 5241a70e72aed2b0a3edb64641b822d035d8988c
plan_head_after: e9adf831b3c02962e1b34e91f701bc61b98da1ef
actuals:
  tokens: 30000
  tasks: 3
  commits: 2
---

# Phase 13 Plan 05: Public Task, Host Layering, Second Golden and Mutation Floors Summary

`mix fablebook.bundle book/story/scenario [--out DIR]` is now a library task that writes redacted, deterministic, `no-browser` `BUNDLE.md` and `bundle.json` for any compiled Scenario, with the operator host reduced to its Logistify evidence layer and the unmodified v0.8 tests and golden passing byte for byte through it.

## Accomplishments

- `Mix.Tasks.Fablebook.Bundle`: strict `OptionParser` (one selector, at most one nonblank `--out`, no unknown flag), `Selector.parse/resolve` over `Catalog.compiled_modules/1`, approved root from the Book's bundle module (`root/0`) or the working directory, `Publish.resolve/2` before any render, `Redact.new/1` with the process environment, working directory, build path and the Book hook, `Builder.build/2` with the module's `enrich/1`, `Publish.write/3` with `Redact.verify_artifact/3` as the staged verify callback. Every error is one `Mix.raise` with the `bundle generation failed:` prefix; the v0.8 `Unsupported Scenario selector` and `Output destination` texts are preserved. No atom is created from any argument.
- `OperatorHost.Bundle` keeps only the provider layer (pin check, source manifest and lock, claim validation, citation projection, authored private-text refusal, Logistify Markdown wording) and returns the closed enrichment map for `failed_shipment`; any other Scenario gets `{:ok, %{}}`, which is what makes `bulk_reassignment` a pure generic build. Thin delegates `sanitize_markup/1`, `render_evidence/1` and `build_artifacts/5` keep the v0.8 shapes. The host-private task is deleted.
- All 16 unmodified v0.8 host bundle tests and the `failed_shipment.md` golden pass unchanged; the operator Book gained `bundle: [module: OperatorHost.Bundle]` in a line-neutral edit (2 added, 2 removed; `use Fablebook.Story` still on line 28).
- Second golden pair `bulk_reassignment.{md,json}` written once by the generic builder with an injected redaction context, then read by eye: no home path or secret, `capture: "no-browser"`, `checks.browser: "not-run"`, Contract present, Citations table of persona and job, scenario source `hosts/operator/storybook/operator_book.ex` line 75, no provider key.
- `ci.yml`: both host test lines rewritten in place to `test/{bundle,operator_host,controls_security,generic_bundle}_test.exs`; the file is still exactly 246 lines with no line over 120 characters; the nightly `timeout-minutes` was not changed.
- Four independent mutation floors added, each from a locally measured score.

## Task Commits

1. Tasks 1 and 2 (committed together as the plan requires): `842a20e` feat(13-05): public fablebook.bundle task and host enrichment layer
2. Task 3: `e9adf83` test(13-05): second golden, generic-path invariant, CI glob and mutation floors

## Mutation floors (local, Muex 0.13.1, `MIX_ENV=test`, runner invocation `--fail-at 0 --format json`)

| Target | Measured score | Mutants (killed / survived / equivalent) | Wall time | Floor set |
|---|---|---|---|---|
| `Fablebook.HTML.Tokenizer` | 100.0% | 98 / 0 / 32 | 86 s | 100 |
| `Fablebook.Bundle.Markup` | 100.0% | 69 / 0 / 13 | 46 s | 100 |
| `Fablebook.Bundle.Redact` | 100.0% | 98 / 0 / 12 | 100 s | 100 |
| `Fablebook.Bundle.Publish` first run | 77.34% | 99 / 29 / 19 | 88 s | below 80, tests added |
| `Fablebook.Bundle.Publish` after killing tests | 82.03% | 105 / 23 / 19 | 83 s | 82 |
| `Fablebook.Bundle.Builder` | not-run with the runner invocation | n/a | 4 s | no row |

The full local floor run (`MIX_ENV=test elixir test/mutation_floor.exs`, six rows) passed in 629 s: Cast 83.61 (floor 80), URLState 82.54 (floor 80), Tokenizer 100, Markup 100, Redact 100, Publish 82.03 (floor 82). That is well inside the nightly job's 30-minute budget, so the timeout number is unchanged.

Publish killing tests (added to the existing 13-03 `publish_test.exs`, not a contract test): identical destination passes a verify that accepts it; a destination differing in only one file is a conflict; a verify error value that is neither atom nor error names only the stage; lexical re-entry of the project directory is rejected; a project that is not a directory is rejected at write time; a directory swapped for a symlink during verification is caught before publishing. The 23 remaining survivors are swapped `error/2` arguments that raise and are caught by an existing `rescue` (equivalent in effect), `chain_start/2` argument swaps (the shared prefix is symmetric), and defensive branches reachable only through a race between two filesystem calls.

Builder: the runner invocation (`mix muex --files lib/fablebook/bundle/builder.ex ...`) stops before scoring, with Muex reporting that the whole suite fails with no mutation applied: `test/contract/banned_calls_test.exs` cannot compile in the Muex sandbox, which has no `credo/` directory (`Code.LoadError ... credo/checks/banned_calls.ex`). The cause is outside the mutant, so no score exists under the same invocation and no floor was added. Informational only: with `--test-paths test/fablebook/bundle` Builder measures 100.0% (70 killed, 0 survived, 13 equivalent, 82 s). A floor for it would need the runner to take per-row test paths; that change is left for the orchestrator to decide.

## Verification

| Command | Result |
|---|---|
| `mix format --check-formatted`, `mix compile --warnings-as-errors` | pass |
| `mix credo --strict` | no issues |
| `mix dialyzer` | 0 errors (after two task fixes, below) |
| `mix docs --warnings-as-errors`; public module count (`grep -L 'moduledoc false'`) | pass; 9 |
| `mix test test/fablebook/bundle/task_test.exs --warnings-as-errors` | 17 passed (1 property of 100 runs); stable over 3 runs |
| `mix test` (full root, `--warnings-as-errors`) | 926 passed (25 properties), 16 excluded |
| `mix test test/contract --include prod_guard --include release` | 417 of 418; 1 environmental failure, `tarball_test.exs` with `missing: "lib/.DS_Store"` (known untracked gitignored macOS artifact, left in place) |
| `cd hosts/operator && mix test test/bundle_test.exs test/generic_bundle_test.exs --warnings-as-errors` | 22 passed |
| `cd hosts/operator && mix test --warnings-as-errors` (full host suite) | 85 passed |
| `mix test test/{bundle,operator_host,controls_security,generic_bundle}_test.exs` in the host (the new CI line) | 44 passed |
| `mix format --check-formatted --dot-formatter ../../.formatter.exs` on the host files | pass; the host has no `.formatter.exs`, so a bare `mix format --check-formatted` in the host errors with a usage message, as before |
| `bin/verify_operator_host_prod` (run before the Task 1+2 commit and again at the end) | pass both times; the task and `OperatorHost.Bundle` are absent from the prod build |
| `wc -l .github/workflows/ci.yml`; lines over 120 characters; glob count | 246; 0; 2 |
| `git diff --name-status origin/main...HEAD` | no modified existing `test/contract/**`; `.github/` only `ci.yml`; `bundle_test.exs`, `failed_shipment.md` and `bin/verify_operator_host_prod` untouched |
| `bin/planning_health`, `mix ci`, `bin/lane floor test`, hosted CI on the exact head | not-run (left to the orchestrator and the PR; no push, per instructions) |

## Deviations from Plan

**1. [Rule 1 - Bug] The compile-time guard `if Mix.env() != :prod` removes the task from every host.** Mix compiles a dependency under `Mix.env() == :prod` unless the dependency is declared with `env:`; the host's own environment is invisible to it. Measured with a temporary probe: a dev and a test compile of the path dependency both saw `:prod`, so the task beam was never produced and 10 of the 16 unmodified host tests failed with `Mix.NoTaskError`. The module is now defined when `Mix.env()` is dev or test (the root project itself) or when the basename of `Mix.Project.build_path()` is `dev` or `test` (the host's per-environment build directory the dependency compiles into). A production build, or a build path with no environment name, defines nothing (fails closed). The runtime refusal for any other `Mix.env()` stays. `bin/verify_operator_host_prod` passes unchanged, which is the proof of absence in prod. Files: `lib/mix/tasks/fablebook.bundle.ex`. Adopters who set a custom `build_path` or `MIX_BUILD_PATH` without an environment directory name will not get the task; this is documented by the guard's comment and is the safe direction.

**2. [Rule 1 - Bug] Dialyzer, two findings in the new task.** `Publish.write/3` has a closed map spec, so passing the Builder result with its extra `:data` key broke the contract; the task now passes `Map.take(built, [:markdown, :json])`. The raising `fail!/1` needed `@spec ... :: no_return()`.

**3. [Rule 2 - Missing critical test coverage] Publish measured 77.34% on first run.** Killing tests were added to the existing `publish_test.exs` (a 13-03 unit test, not a contract test; one file beyond the plan's list, explicitly allowed by the plan text), reaching 82.03%.

**4. Per-class static-carrier table.** The `bundle_fixture_secrets` fixture draws its documented sample text from `SecretSamples` at compile time. Two path variants (`uniquespace`, `buildspace`) are only redactable under an injected working directory and build path, which the real-environment task cannot reproduce, so the table skips those two literals and sets the echo environment variable to the sample for the `env` class. They remain covered by 13-04's injected-context tests; the 100-run task property sets the echo variable to every class sample and passes for all of them.

**5. Builder floor not added.** See the mutation section; the runner invocation cannot score it in the Muex sandbox.

## Known Stubs

None.

## Threat Flags

None beyond the plan's register. T-13-27 (production reach) is covered by the compile-time exclusion, the runtime refusal test and the unchanged prod probe; T-13-28 by the root and host destination tests plus the Publish floor; T-13-29 by the unmodified v0.8 tests and golden; T-13-30 by the four floors; T-13-31 by `mix clean` before the host compile and the deleted task file; T-13-32 by the injected-context golden test.

## Self-Check: PASSED

The created files (`lib/mix/tasks/fablebook.bundle.ex`, `test/fablebook/bundle/task_test.exs`, `hosts/operator/test/generic_bundle_test.exs`, both goldens) exist, the deleted host task file is absent, both task commits are ancestors of HEAD, `ci.yml` is 246 lines, and `commits:` is measured from the ledger.

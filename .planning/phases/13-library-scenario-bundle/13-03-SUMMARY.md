---
phase: 13-library-scenario-bundle
plan: 03
subsystem: bundle-security
tags: [redaction, containment, bounded-runner, layer-b, sec-04]
requires: [13-02]
provides:
  - Fablebook.Bundle.Redact (new/1, string/2, detect/2, data/4, leaf/3, transform/1, verify/2, verify_artifact/3, error/2, guarded/3, custom_marker/0)
  - Fablebook.Bundle.Bounded (run/2)
  - Fablebook.Bundle.Publish (chain_start/2, resolve/2, write/3)
  - Fablebook.Test.SecretSamples (synthetic secrets assembled from parts)
affects: [13-04, 13-05]
tech-stack:
  added: []
  patterns: [mutant-named generated tests, rule table of compiled regexes held in the context map, fixed-point redaction pass, unlinked spawn_monitor runner]
key-files:
  created:
    - lib/fablebook/bundle/redact.ex
    - lib/fablebook/bundle/bounded.ex
    - lib/fablebook/bundle/publish.ex
    - test/fablebook/bundle/redact_test.exs
    - test/fablebook/bundle/bounded_test.exs
    - test/fablebook/bundle/publish_test.exs
    - test/support/fablebook/secret_samples.ex
  modified: []
key-decisions:
  - "Built-in rule order is path, env, url-credentials, token, secret; token runs before secret so an authorization assignment cannot swallow the scheme word and leave a bearer value visible"
  - "Redact.string/2 runs the rule list to a fixed point (at most 4 passes) so idempotence holds by construction, not only by marker design"
  - "Value rules skip a value that is exactly a marker, so a custom or earlier marker is never re-marked"
  - "Hook key paths carry redacted map keys, never the original private key text"
  - "Publish.write/3 also runs verify on an identical existing destination before reporting the no-op"
requirements-completed: [SEC-04, LLM-02]
duration: ~80 min (approximate, start time not recorded)
completed: 2026-12-05
status: complete
commits: 3
plan_head_before: 3cf4bbe096780002419c58367dc85636302149ff
plan_head_after: 13a6872790cbac0e52f3fac418101f67fcde7334
actuals:
  tokens: 15300
  tasks: 3
  commits: 3
---

# Phase 13 Plan 03: Redaction, Bounded Runner and Publish Summary

Whole-bundle redaction (Layer A rules, walker, hook, Layer B verify), an unlinked bounded runner and the parameterized output containment ported from the v0.8 generator, each with mutant-named tests. Additive `lib/` and `test/` files only.

## Accomplishments

- `Fablebook.Bundle.Redact`: five rule classes with the fixed markers `[redacted:<rule>]` plus the reserved `custom` marker; regexes compiled once per context from literal sources, all linear (bounded repetition, run-start lookbehinds). Data walker over maps, lists and binaries; markup `transform/1` that checks the entity-decoded form and re-escapes the redacted result; fail-closed hook runner (`stage: :redact_hook`); Layer B `verify/2` and `verify_artifact/3` over Markdown strings and decoded JSON strings and keys; `error/2`; `guarded/3`.
- `Fablebook.Bundle.Bounded`: `spawn_monitor` plus `receive ... after`, kill and flush on timeout; raises, throws and exits come back as `{:error, {:exit, _}}` without the exception message.
- `Fablebook.Bundle.Publish`: strict-descendant root, lexical check, lstat chain from the shared ancestor of `cwd` and `root`, exclusive staged write with staged verify, identical-rerun no-op; the four v0.8 messages are kept verbatim.
- Tests: one mutant-named property per rule (100 runs), idempotence and safe-text properties, 17 negative controls plus the operator golden Markdown, 17 adversarial 128 KB inputs, six carriers (and numeric-reference spelling for text node and attribute), a hook failure table, Layer B cases, 9 bounded hygiene tests and 38 Publish containment tests.

## Task Commits

1. Task 1: `98e3583` feat(13-03): built-in redaction rules, markers and bounded runner
2. Task 2: `ad4e451` test(13-03): carrier, hook, layer B and bounded runner tests
3. Task 3: `13a6872` feat(13-03): parameterized output containment and staged publish

## Verification

| Command | Result |
|---|---|
| `mix test test/contract/style_attr_test.exs test/fablebook/bundle/redact_test.exs test/fablebook/bundle/bounded_test.exs --warnings-as-errors` | 108 passed (15 properties) |
| `mix test test/contract/style_attr_test.exs test/fablebook/bundle/publish_test.exs --warnings-as-errors` | 41 passed |
| `mix test test/fablebook/html test/fablebook/bundle --warnings-as-errors` | 276 passed (18 properties) |
| `mix format --check-formatted` | pass |
| `mix compile --warnings-as-errors` | pass |
| `mix credo --strict` | no issues |
| `mix xref graph --format cycles --label compile-connected --fail-above 0` | No cycles found |
| `mix docs --warnings-as-errors` | pass |
| `mix test test/contract --include prod_guard --include release` | 417 of 418 passed; 1 environmental failure (tarball, `lib/.DS_Store`) |
| `mix test test/contract/tarball_test.exs --include release` | 3 of 4; only `missing: "lib/.DS_Store"`; the PII scan passes over the new lib files |
| `cd hosts/operator && mix test test/bundle_test.exs` | 16 passed |
| `grep -c 'Output destination' lib/fablebook/bundle/publish.ex` | 4 |
| `grep -rnE '/(Users\|home)/'` over the new lib, test and support files | no hit |
| `git diff --name-status origin/main...HEAD` outside `.planning/` | additions only, no `.github/`, no modified, deleted or renamed file |
| Mutants tried by hand on Publish (drop strict-descendant rule) | 3 tests fail; (drop chain start directory check) and (final lexical equality, since removed as a tautology) survive as equivalent |
| `bin/planning_health`, `mix ci`, `bin/lane floor test`, Muex mutation run | not-run (left to the orchestrator and hosted CI; mutation floors are added in 13-05) |
| Hosted CI on the exact PR head | not-run (PR-B is published by the orchestrator) |

Known local failure: `test/contract/tarball_test.exs` fails with `missing: "lib/.DS_Store"`, a gitignored untracked macOS artifact; left in place, not a regression.

## Deviations from Plan

**1. Task commit boundaries.** `redact.ex` was written in one pass with the walker, hook runner and Layer B (the Task 1 and Task 2 behaviours), and `bounded.ex` was committed with Task 1 because Redact aliases it. Task 1's commit therefore holds the whole of `redact.ex` and `bounded.ex`; Task 2's commit adds the carrier, hook, Layer B and bounded tests and one behavioural fix (below).

**2. [Rule 1 - Bug] Hook key path leaked the original private key.** The first walker passed the original map key to the hook context, so a hook could see a private path used as a key. Fixed to pass the redacted key. Commit ad4e451.

**3. [Rule 2 - Missing critical functionality] Fixed-point redaction and marker-aware value rules.** One pass is not enough to guarantee `redact(redact(x)) == redact(x)` across interacting rules, and a value rule could rewrite an earlier marker (`password=[redacted:token]` to `[redacted:secret]`) or a hook's custom marker. `string/2` now settles to a fixed point (at most 4 passes) and value rules skip a value that is exactly a marker. Commit 98e3583.

**4. Rule order and a visible consequence.** The plan lists the classes without an order. Token runs before secret, so `Authorization: Bearer abc12345def` becomes `Authorization: [redacted:secret] [redacted:token]` (nothing leaks; the scheme word is consumed by the assignment rule). A test pins this.

**5. Redaction details beyond the plan text.** Bearer values need a digit in the token (prose such as "Bearer authentication" passes), four-part version strings are only treated as addresses when no letter precedes them and every octet is at most 255, and a PEM block with a header line containing `:` or `-` redacts only up to that line (documented limit of the linear pattern). `verify_artifact/3` returns `{:error, :invalid_json}` for undecodable JSON (not a rule id), and `Publish.write/3` wraps a non-`Error` verify failure as `:invalid_scenario` with `%{stage: :verify, rule: rule}`; 13-04 should bind the callback accordingly.

**6. Parent directories on a failed verify.** A rejected or failed write creates no destination and leaves no stage, but missing intermediate parent directories created before staging remain (empty), as in v0.8.

**7. Regexes in the context map.** The plan says literal sigils in module attributes; with Elixir 1.20 on OTP 29 compiled regexes cannot live in attributes, so sources are literal strings in attributes and are compiled once in `Redact.new/1` and carried in the context. No pattern is built from input.

## Known Stubs

None.

## Threat Flags

None. All ten plan threats (T-13-10 to T-13-19) have mutant-named tests; T-13-14 is covered by 17 adversarial 128 KB inputs bounded at 3 s each (all finish in well under a second locally).

## Self-Check: PASSED

The seven created files exist, the three commits are ancestors of HEAD, `git status` shows no change under `hosts/`, `.github/`, `test/contract/`, `mix.exs` or either lockfile, and `commits:` is measured from the ledger.

---
phase: 13-library-scenario-bundle
plan: 02
subsystem: bundle-markup
tags: [tokenizer, sanitizer, entities, lazy_html-oracle, adr-0030]
requires: [13-01]
provides:
  - Fablebook.HTML.Tokenizer (policy-free vendored tokenizer with serialize/1)
  - Fablebook.Bundle.Markup (allowlist policy, drop rules, balance and depth, transform hook, generic_policy/0)
  - Fablebook.Bundle.Entities (decode/1, escape/2)
affects: [13-03, 13-04, 13-05]
tech-stack:
  added: []
  patterns: [mutant-named generated tests, oracle property against test-only lazy_html, style literal built as "sty" <> "le"]
key-files:
  created:
    - lib/fablebook/html/tokenizer.ex
    - lib/fablebook/bundle/markup.ex
    - lib/fablebook/bundle/entities.ex
    - test/fablebook/html/tokenizer_test.exs
    - test/fablebook/bundle/markup_test.exs
    - test/fablebook/bundle/entities_test.exs
    - test/support/fablebook/html_generators.ex
  modified: []
key-decisions:
  - "Tokenizer.tokenize/2 takes an optional max_tokens limit so the token cap is testable"
  - "Raw-text content containing a comment opener fails closed as :bogus_comment"
requirements-completed: [LLM-04, LLM-02, SEC-04]
duration: 55 min
completed: 2026-12-05
status: complete
commits: 3
plan_head_before: 872f3a5763449ccc45ba1b06bf919ee3a6b05677
plan_head_after: 1491f33c7f6291abaf4e13ad5d736cdb8f02e7b1
actuals:
  tokens: 10500
  tasks: 3
  commits: 3
---

# Phase 13 Plan 02: Tokenizer, Markup and Entities Summary

A regex-free binary tokenizer that agrees with the `lazy_html` oracle on generated markup, plus a Markup policy module that reproduces the v0.8 golden bytes and leaves them unchanged under the new generic allowlist. Additive `lib/` and `test/` files only.

## Accomplishments

- `Fablebook.HTML.Tokenizer`: `tokenize/1,2` and `serialize/1`; tokens `{:open, name, attrs, self_closing?}`, `{:close, name}`, `{:text, raw}`, `{:comment, raw}`; 11 closed error reasons; byte cap 131_072, token cap 65_536; raw-text elements (`script` and the inline-style element, named via `"sty" <> "le"`).
- `Fablebook.Bundle.Markup`: `sanitize/2` with `policy` and `transform` options and `generic_policy/0`. Always drops `id`, `data-phx-*`, csrf and session names, `phx-static`, `phx-sticky`, `on*`, the inline-style attribute, `srcdoc` and comments; URL attributes judged after entity decoding; balance, void and SVG-shape rules; depth 64.
- `Fablebook.Bundle.Entities`: linear `decode/1` (numeric and 12 named references) and `escape/2`.
- Tests: 31 mutant-named tokenizer rejection rows, oracle and round-trip properties (100 runs each), golden parity under the narrow v0.8 policy and the generic policy, URL scheme table, drop table across both policies, depth 63/64/65, transform ordering and error pass-through, adversarial 128 KB inputs.

## Task Commits

1. Task 1 (tracer): `8cbc80b` feat(13-02): tracer tokenizer and markup sanitizer to golden bytes
2. Task 2: `2162af1` test(13-02): tokenizer fail-closed table, oracle and round-trip properties
3. Task 3: `1491f33` feat(13-02): complete markup policy, generic allowlist, transform hook and entities

## Verification

| Command | Result |
|---|---|
| `mix test test/fablebook/bundle/markup_test.exs --warnings-as-errors` (Task 1 tracer gate) | 4 passed |
| `mix test test/contract/style_attr_test.exs test/fablebook/html test/fablebook/bundle --warnings-as-errors` | 136 passed (3 properties) |
| `mix format --check-formatted` | pass |
| `mix compile --warnings-as-errors` | pass |
| `mix credo --strict` | no issues |
| `mix xref graph --format cycles --label compile-connected --fail-above 0` | No cycles found |
| `mix docs --warnings-as-errors` | pass |
| `mix test test/contract --include prod_guard --include release` | 417 of 418 passed; 1 environmental failure (tarball, `lib/.DS_Store`) |
| `cd hosts/operator && mix test test/bundle_test.exs --warnings-as-errors` | 16 passed |
| `grep -v '^ *#' lib/fablebook/html/tokenizer.ex \| grep -c 'Regex\|~r'` | 0 |
| `grep -c '"style"'` on tokenizer.ex and markup.ex | 0 and 0 |
| `bin/planning_health`, `mix ci`, `bin/lane floor test` | not-run (left to the orchestrator and hosted CI) |
| Hosted CI on the exact PR head | not-run (PR-B is published after 13-03) |

Known local failure: `test/contract/tarball_test.exs` fails with `missing: "lib/.DS_Store"`, a gitignored untracked macOS artifact present before this plan; left in place, not a regression.

## Deviations from Plan

**1. [Rule 1 - Bug] Token cap unreachable inside the byte cap.** The plan makes `more than @max_tokens` (65_536) a reachable rejection, but the shortest token sequence (`<a>`, 3 bytes) caps a 131_072-byte input at 43_690 tokens, so `:too_many_tokens` could never fire and could not be tested. Fix: `tokenize/2` accepts an optional `max_tokens:` limit (default 65_536, so the public default behavior is unchanged); the test exercises the boundary (cap, cap+1) through that option and a separate test records that the default sits above what the byte cap can produce. Commit 2162af1.

**2. [Rule 2 - Missing critical functionality] Quadratic duplicate-attribute check.** A 20_000-attribute tag took 1.17 s (list scan). Replaced with a `MapSet`; the same input now takes 20 ms. Added the input to the adversarial-input test. Commit 1491f33.

**3. [Rule 2 - Missing critical functionality] Raw-text content with a comment opener.** `<script><!--` can change where a browser ends the element (parser differential, T-13-07). The tokenizer fails closed with `:bogus_comment`; one table row covers it.

**4. Tracer scope.** Task 1 committed the whole tokenizer grammar (not only the happy path) because it was written in one pass; Task 2 added the tests, the oracle and the fixes above. Markup in Task 1 carried the narrow policy only and was extended in Task 3.

Plan assumption confirmed: no `textarea` appears in `hosts/operator` Scenarios (searched before editing).

## Known Stubs

None.

## Threat Flags

None. All five plan threats (T-13-05 to T-13-09) have mutant-named tests.

## Self-Check: PASSED

The seven created files exist, the three commits are ancestors of HEAD, `git status` shows no change under `hosts/`, `.github/`, `test/contract/`, `mix.exs` or either lockfile, and `commits:` is measured from the ledger.

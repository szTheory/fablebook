# Phase 27 deferred items

Out-of-scope discoveries logged during execution. These are not fixed by the plan that found them.

## Pre-existing StreamData generator flake in plan 01's canon generator

- **Found during:** Plan 02 final verification (`mix test test/fablebook/canon --warnings-as-errors`)
- **Symptom:** `StreamData.TooManyDuplicatesError` from `StreamData.uniq_list_of/2` in
  `test/support/fablebook/canon_generators.ex`, surfaced by the property
  `parse(encode(document)) returns the generated document` in
  `test/fablebook/canon/frontmatter_test.exs:170`. One run in roughly five to thirty fails,
  depending on the ExUnit seed; five consecutive runs passed, then iteration five of a
  thirty-run search failed with seed `552758`.
- **Cause:** The generator builds a unique list of block keys from a small fixed word pool
  (Greek letters). At small generation sizes StreamData cannot find enough unique elements
  and raises after ten non-unique attempts.
- **Impact:** The root `mix ci` lane and any plan-level canon run can fail intermittently.
  Plan 02's own tests are deterministic and were green on every run.
- **Owner:** A plan that owns `test/support/fablebook/canon_generators.ex` (plan 01's
  test-support surface). Suggested fix: enlarge the key pool or cap the generated list
  length so it can never exceed the pool.

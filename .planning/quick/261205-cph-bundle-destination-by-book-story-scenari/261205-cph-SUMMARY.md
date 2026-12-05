---
quick_id: 261205-cph
status: complete
completed: 2026-12-05
intent: INT-20261205-01
commits: 4
plan_head_before: db1e3d1d4cb420aaefe7ba10164c6424877353dd
plan_head_after: 97574595a655d2077ca44bbaaee791c2ffa26035
commit_list:
  - 87cf3d0 fix(quick-261205-cph): key the default bundle destination by Book, Story and Scenario
  - 572309c fix(quick-261205-cph): admit form, textarea, details, summary and time in bundle markup
  - a79f2b0 fix(quick-261205-cph): name the rejected tag in the bundle task error
  - 9757459 fix(quick-261205-cph): keep the Markup test visible to mutation test selection
files:
  - lib/mix/tasks/fablebook.bundle.ex
  - lib/fablebook/bundle/markup.ex
  - test/fablebook/bundle/task_test.exs
  - test/fablebook/bundle/markup_test.exs
  - test/support/fablebook/bundle_fixtures.ex
  - hosts/operator/test/generic_bundle_test.exs
---

# Quick 261205-cph: bundle destination, wider allowlist, named rejected tag

Applies INT-20261205-01 to `mix fablebook.bundle`.

- **Q39:** without `--out`, the bundle goes to `_build/fablebook/bundles/<book>/<story>/<scenario>`. Two Stories that share a Scenario id now get separate directories, and running the command again with identical output still changes nothing. `--out` works as before.
- **Allowlist:** the generic policy now admits `form textarea details summary time` and the attributes `open rows cols datetime`. `action`, `formaction`, `method`, `xlink:href` and every other unlisted attribute are still dropped. A hidden `_csrf_token` value is still redacted along the whole Builder, Redact and verify path.
- **IN-05:** a `tag_not_allowed` refusal now prints the tag name, for example `(tag: video)`, but only when the name matches `\A[a-z][a-z0-9-]*\z`. The stored `Error` is unchanged.

## Deviations

1. **[Rule 2, security] A textarea may contain only text.** The tokenizer treats `textarea` as an ordinary element, but browsers read its content as raw text up to the next `</textarea>`. Admitting it unchanged would let `<textarea><p title="</textarea><img src=x onerror=alert(1)>">` through: the attribute value would close the textarea in a browser and run the `img` handler. `balanced/3` now refuses any tag inside a textarea (`reason: :textarea_markup`), and a mutant-named test covers it. `textarea` came off the `@raw_text_like` list in `markup_test.exs`. That file is not under `test/contract/**`.
2. **[Rule 1] Alias split for mutation selection.** Grouping the aliases as `alias Fablebook.Bundle.{Markup, Redact}` hid `markup_test.exs` from muex's dependency analyzer, which skips multi-alias forms. Muex then fell back to the whole suite, and the Markup run stopped because the muex sandbox has no `credo/` directory. Fixed with two separate alias lines (commit 9757459).
3. Operator host test `generic_bundle_test.exs` now points at the new default path (`@selector` under `_build/fablebook/bundles`).
4. The commit trailer uses the session's attribution (`Claude Opus 5.5`), not the `Claude Sonnet 5.5` written in the plan.

## Verification (run locally on 2026-12-05)

| Check | Result |
|---|---|
| `mix format --check-formatted` | pass |
| `mix compile --warnings-as-errors --force` | pass |
| `mix credo --strict` | pass, no issues |
| `mix dialyzer` | pass, 0 errors |
| `mix test` | pass, 1022 (29 properties, 993 tests), 16 excluded |
| operator host `bundle`, `operator_host`, `controls_security`, `generic_bundle` tests with `--warnings-as-errors` | pass, 44 tests |
| `mix docs --warnings-as-errors` | pass |
| goldens `hosts/operator/test/fixtures/bundles/*` | unchanged; covered by the operator host and Markup golden tests |
| Hosted CI | not-run (no push) |

## Mutation floors

The machine was loaded by unrelated processes, with load average about 8 to 9.

| Module | Floor | Score | Run |
|---|---|---|---|
| Controls.Cast | 80 | 83.61 | script (×2) |
| URLState | 80 | 82.54 | script (×2) |
| HTML.Tokenizer (unchanged) | 100 | 100.0 in 1 of 3 runs; 98.98 in 2 of 3 (0 survived, 1 timeout: line 270, `+` to `-`) | script (×2), alone (×2) |
| Bundle.Markup | 100 | 100.0 (0 survived) | alone, after the alias fix |
| Bundle.Redact | 100 | 100.0 | alone |
| Bundle.Publish | 82 | 82.03 | alone |

The script stops at its first failure. In both script runs that was the Tokenizer timeout, so Markup, Redact and Publish were scored with the script's own `mix muex` command, one module at a time. A clean pass of the whole script is still needed on an idle machine or in CI.

## Self-Check: PASSED

All four commits are ancestors of HEAD, and every listed file exists.

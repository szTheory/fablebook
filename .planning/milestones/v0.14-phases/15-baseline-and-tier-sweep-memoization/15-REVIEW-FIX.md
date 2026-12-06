---
phase: 15
review: 15-REVIEW.md
status: fixes_applied
loops: 1
---

# Phase 15 review fixes

One review loop (cap 2). No critical findings; two warnings and four info items.

| Finding | Disposition | Evidence |
|---|---|---|
| WR-01 archive bytes not keyed | Accepted residual, no code change. The key includes `evidence` minus only `:archive_root`, and `evidence.manifest` (which carries every extracted file's declared digest, validated at extraction by `validate_manifest!`) is in the key. A hit can go stale only if a test mutates an extracted archive file after extraction and then calls a memoized entry point with equal evidence. No such call site exists, and the security audit accepted it as low (15-SECURITY.md). | `test/support/sweep_evidence.ex:352-354`, `test/support/memo.ex` |
| WR-02 silent fail-open guard | Fixed in part. The guard stays because `test/contract/floor_selection_test.exs` runs the real helper in a bare subprocess where `Fablebook.Test.Memo` is not compiled, and that contract test must not change. `create!` is now idempotent, and a new test asserts the suite created the table, so a miswired `test/support` can no longer silently drop the speedup. | `test/support/memo.ex`, `test/fablebook/test_memo_test.exs` |
| IN-01 language-semantics test | Fixed: removed. | `test/fablebook/test_memo_test.exs` |
| IN-02 redundant `assert_raise` | Fixed: removed. | `test/fablebook/test_memo_test.exs` |
| IN-03 per-test `installed` paths | No change; noted beside the profile figure: the 14-to-1 count covers real-evidence tests. | 15-02-SUMMARY.md |
| IN-04 CI-PERFORMANCE wording | Fixed. | `.planning/CI-PERFORMANCE.md` |

The Nyquist audit also added `test/fablebook/debugger_settings_memo_test.exs`, covering the wrong-lane and omitted-root controls on the real wrappers, which is kept. Cheap checks after the fixes: format, `compile --warnings-as-errors --force`, and 69 tests (the two memo tests, `floor_selection_test.exs` unedited and `test/planning`) pass.

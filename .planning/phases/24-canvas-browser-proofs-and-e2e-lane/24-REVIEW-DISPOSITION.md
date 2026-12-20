# Phase 24 — Review Disposition

Source: `24-REVIEW.md` (1 critical, 3 warnings, 11 info). Every finding is dispositioned below.

| ID | Severity | Finding | Disposition | Where |
|----|----------|---------|-------------|-------|
| CR-01 | critical | Fragment and query-bearing links were swallowed and logged as a bogus page navigation | **fixed** | `hosts/vanilla/assets/js/app.js` — `sameDocument/1` skips same-path/same-query anchors; `destination/1` logs `pathname + search` |
| WR-01 | warning | The signed-ready check could be satisfied by the unsigned document via a live `event.source` | **fixed** | The hook posts `search: window.location.search` in the ready payload; all four recorders read `data.search` |
| WR-02 | warning | The README fence showed the fixture-only `:browser_csp` pipeline without warning adopters | **fixed** | `README.md` prose now says to omit `canvas_pipeline` unless the host defines that pipeline |
| WR-03 | warning | A submitter's `formaction` was ignored | **fixed** | `app.js` uses `submitter.formAction` only when the submitter declares `formaction`; otherwise the form's action |
| IN-01 | info | Dead `|| window.location.href` fallback | **fixed** | Removed with the `formaction` change |
| IN-02 | info | `:csp_nonce` key is hardcoded rather than reading `csp_nonce_assign_key` | **deferred** | A host-configurable key is a library API change beyond this phase's scope; recorded for the install/DX follow-up |
| IN-03 | info | The CSP gate is a runtime `System.get_env`, not config | **accepted** | Intentional: the pipeline is a test-only fixture gate, and the canvas routes are compile-time `dev_routes`-only |
| IN-04 | info | `set -e` is disabled inside `run_mix`/the npm subshell under `||` | **fixed** | `bin/verify_e2e` adds `cd … || exit 1` in both subshells |
| IN-05 | info | The reload test could pass on zero observed `src` values | **accepted** | The test also asserts the last value's canvas path and that the array does not grow, so zero values cannot pass |
| IN-06 | info | The default `browser_proofs` Scenario depends on discovery ordering | **accepted** | Documented in the fixture; the ordering is module-sorted and stable, and the FIDEL-03 proof asserts the rendered `h1` |
| IN-07 | info | The e2e job re-downloads apt/npm/tailwind/esbuild every run | **recorded** | Added to `SEED-261209-ci1` and the Phase 24 CI-performance entry; no safe cache change without a measured run |
| IN-08 | info | The client sends an unbounded path before the server clips it | **accepted** | `CanvasLog` clips to 256 bytes server-side; the client is the same origin and the value is never used for navigation |
| IN-09 | info | The library emits `phx-hook="FablebookCanvas"` but ships no registration | **recorded** | ADR 0020 Phase 24 amendment records the install/DX follow-up |
| IN-10 | info | `canvas_csp_test` mutates global env | **accepted** | The host suite is `async: false`; the test restores the env in `on_exit` |
| IN-11 | info | The smoke test's div click proves only dispatch | **accepted** | The smoke test's purpose is frame traversal and readiness; the fidelity test proves a real canvas event end to end |

## Re-verification after fixes

- `bin/verify_e2e` → 6 passed, 46 excluded.
- Root `test/fablebook/book_live_csp_nonce_test.exs`, `install_docs_test.exs`, `test/contract`, `test/planning` → see the phase verification record.
- `bash -n` and `shellcheck` on `bin/verify_e2e` → clean.

**Open: 0 material findings.** IN-02 and IN-07 are recorded follow-ups, not open defects.

---
phase: 25-shipped-asset-contract-and-delivery-channel
plan: 05
subsystem: assets
tags: [elixir, phoenix, liveview, csp-nonce, router-options, session-mfa]

requires: [25-04]
provides:
  - "Validated csp_nonce_assign_key router option with a :csp_nonce default and nil/true/false rejection"
  - "Both session MFAs carrying the configured nonce assign key"
  - "End-to-end proof that a router-configured custom key places the host nonce on both asset tags"

actuals:
  tokens: 2201
  tasks: 2
  commits: 2
  plan_head_before: d3efa49759f20386fe7470c09519132ecea1ed5e
  plan_head_after: 4c20f0363a25fedb03eaca7059b85b5ef3d77d01

tech-stack:
  added: []
  patterns:
    - "Literal-atom router option validated before NimbleOptions, rejecting nil/true/false with a caller-located CompileError"
    - "Configured nonce assign key threaded into both catalog and canvas session MFAs"
    - "End-to-end nonce proof: compile a router, run the extracted session MFA, mount, render and query both tags"

key-files:
  created: []
  modified:
    - lib/fablebook/router.ex
    - test/fablebook/router_canvas_test.exs
    - test/fablebook/book_live_csp_nonce_test.exs

key-decisions:
  - "Validate csp_nonce_assign_key as a literal atom rejecting nil/true/false before NimbleOptions, keeping the existing unknown-option path"
  - "Read the configured key from the resolved option list and thread it into both session MFAs, so no literal :csp_nonce remains in emitted code"
  - "Prove the custom key end to end by extracting the catalog session MFA from a throwaway router and running it against a conn with the custom assign"

requirements-completed: [ASSET-05]

coverage:
  - id: D1
    description: "csp_nonce_assign_key is a validated router option: default :csp_nonce, custom key carried in both session MFAs, nil/true/false rejected, unknown options still typed"
    requirement: ASSET-05
    verification:
      - kind: unit
        ref: "mix test test/fablebook/router_canvas_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "A router-configured custom key places the host nonce on both the stylesheet link and the classic script; the default key and a nil nonce behave correctly"
    requirement: ASSET-05
    verification:
      - kind: unit
        ref: "mix test test/fablebook/book_live_csp_nonce_test.exs test/fablebook/assets_delivery_test.exs"
        status: pass
    human_judgment: false

duration: 8min
completed: 2026-12-20
status: complete
---

# Phase 25 Plan 05: Configurable CSP Nonce Assign Key Summary

**`csp_nonce_assign_key` is now a validated router option threaded through both session MFAs, proven end to end to place a host-configured nonce on the stylesheet link and the classic script.**

## Performance

- **Duration:** ~8 min
- **Tasks:** 2
- **Files created:** 0
- **Files modified:** 3
- **Commits:** 2

## Accomplishments

- Added `csp_nonce_assign_key: [type: :atom, default: :csp_nonce]` to the router option schema and documented the option.
- Added a `literal_option/3` clause that accepts a literal atom other than `nil`, `true` and `false`, and raises a caller-located `CompileError` naming `csp_nonce_assign_key` otherwise; the unknown-option path still raises `unknown options [...]` through NimbleOptions.
- Read the resolved key once in the macro and threaded it into both the catalog and canvas `live_session` session MFAs, replacing the literal `:csp_nonce` arguments.
- Added router tests for the default key in both MFAs, a custom key in both MFAs, the nil/true/false rejections and an unknown `csp_nonce_*` option.
- Added end-to-end render tests: compile a throwaway router with `csp_nonce_assign_key: :my_nonce`, extract the catalog session MFA, run it against a conn whose `:my_nonce` assign is `"host-nonce"`, mount `BookLive`, render, and assert the nonce on both tags; plus default-key and nil-nonce cases.

## Task Commits

Each task was committed atomically:

1. **Task 1: Validate the router option and thread it through both session MFAs** - `8839d62` (feat)
2. **Task 2: Prove the configured key end to end and cover nil nonce** - `4c20f03` (test)

**Plan metadata:** see the final docs commit for this plan.

## Files Created/Modified

- `lib/fablebook/router.ex` - `csp_nonce_assign_key` schema entry, literal-atom validation, and configured key in both session MFAs.
- `test/fablebook/router_canvas_test.exs` - Default/custom/invalid/unknown option tests.
- `test/fablebook/book_live_csp_nonce_test.exs` - End-to-end custom-key proof plus default and nil-nonce render tests.

## Decisions Made

- The literal-atom guard runs before NimbleOptions, so `nil`/`true`/`false` fail with a message naming `csp_nonce_assign_key` rather than the generic NimbleOptions atom error.
- The resolved key is read once in the macro (`Keyword.fetch!` on the validated options) and unquoted into both session MFAs, so emitted code contains no hardcoded `:csp_nonce`.
- The end-to-end test extracts the real session MFA from a compiled router rather than reconstructing it, so it exercises the macro, `scoped_path/2`, `__session__/4`, mount and render together.

## Deviations from Plan

None - plan executed exactly as written. The end-to-end test exposed no `BookLive` gap; `lib/fablebook/book_live.ex` was not changed.

## Verification Evidence

- `mix test test/fablebook/router_canvas_test.exs` → 14 passed.
- `mix test test/fablebook/book_live_csp_nonce_test.exs test/fablebook/assets_delivery_test.exs` → 20 passed.
- `mix test test/fablebook/router_canvas_test.exs test/fablebook/book_live_csp_nonce_test.exs test/fablebook/assets_delivery_test.exs` → 34 passed.
- `MIX_ENV=test mix compile --warnings-as-errors` → clean.
- `mix format --check-formatted` → clean.
- `mix credo --strict` → 0 issues.
- `git diff --name-only d3efa49..HEAD` → only `lib/fablebook/router.ex`, `test/fablebook/router_canvas_test.exs` and `test/fablebook/book_live_csp_nonce_test.exs`; no `.github/`, `mix.exs`, `bin/` or contract-test change.
- Browser-level nonce behavior remains `not-run`; Phase 26 owns the browser proof.

## Known Stubs

None.

## Threat Flags

None. The option is covered by T-25-04 (literal-atom validation, `assign_new` before nil fallback, custom-key render test) and T-25-14 (both MFAs read the configured key, render reads the configured key, default unchanged).

## Next Phase Readiness

- ASSET-05 is complete: the option is validated and a custom key is proven end to end.
- Phase 26 owns host consumption, chrome extraction from the operator stylesheet and the browser proof (ASSET-07, ASSET-08).

---

*Phase: 25-shipped-asset-contract-and-delivery-channel*
*Completed: 2026-12-20*

## Self-Check: PASSED
- `lib/fablebook/router.ex`, `test/fablebook/router_canvas_test.exs` and `test/fablebook/book_live_csp_nonce_test.exs` exist.
- Task commits `8839d62` and `4c20f03` are ancestors of HEAD.

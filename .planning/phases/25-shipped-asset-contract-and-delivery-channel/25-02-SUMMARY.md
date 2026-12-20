---
phase: 25-shipped-asset-contract-and-delivery-channel
plan: 02
subsystem: testing
tags: [elixir, exunit, contract-tests, hex-packaging, ast, phoenix-liveview]

requires: []
provides:
  - "Conditional tarball asset allowlist driven by mix.exs package files:"
  - "Session-shape-tolerant and asset-route-tolerant Book finder for the mount AST contract"
affects: [25-03, 25-04]

actuals:
  tokens: 1191
  tasks: 2
  commits: 2
  plan_head_before: c77b311ce1805d2d6ac0c5b545784367f3a868e1
  plan_head_after: 9d19d5556ee9cb3209760c4b273931bad649077e

tech-stack:
  added: []
  patterns:
    - "Derive the expected asset set from Mix.Project.config()[:package][:files] so a sequencing contract is green before the assets exist and strict once listed"
    - "Find a compiled module through both map and {Router, :__session__, [book | _]} session shapes in a macro expansion"

key-files:
  created: []
  modified:
    - test/contract/tarball_test.exs
    - test/contract/mount_literal_ast_test.exs

key-decisions:
  - "Gate the expected assets on the mix.exs package files: list, not on File.regular?, because the CSS lands in plan 03 before the package list changes in plan 04; a file-existence gate would fail in that window"
  - "Exempt only @assets from the priv/ denial rule; priv/static/app.js and every other priv/ path stay rejected"
  - "Leave ASSET-01 and ASSET-04 Pending in REQUIREMENTS.md: this test-only plan prepares their contracts and plan 25-04 completes them"

patterns-established:
  - "Tarball sequencing: expected set = lib + top_level + (assets listed in mix.exs) + hex_metadata.config"
  - "AST contract finder matches the live_session session value rather than a fixed get route"

requirements-completed: []

coverage:
  - id: D1
    description: "The tarball contract accepts exactly the two shipped asset paths when mix.exs lists them and keeps priv/static/app.js and every other priv/ path denied"
    requirement: ASSET-01
    verification:
      - kind: unit
        ref: "mix test test/contract/tarball_test.exs --only fast"
        status: pass
      - kind: integration
        ref: "mix test test/contract/tarball_test.exs --include release"
        status: pass
    human_judgment: false
  - id: D2
    description: "The mount AST contract finds the compiled Book through the live_session session in both the map shape and the future {Fablebook.Router, :__session__, [book | _]} MFA"
    requirement: ASSET-04
    verification:
      - kind: unit
        ref: "mix test test/contract/mount_literal_ast_test.exs"
        status: pass
    human_judgment: false

duration: 3min
completed: 2026-12-20
status: complete
---

# Phase 25 Plan 02: Test-only sequencing of the shipped asset contract Summary

**Two contract tests now stay green before either shipped asset exists and become strict exactly when `mix.exs` lists them, while the Book finder tolerates the future session MFA and asset `get` routes.**

## Performance

- **Duration:** ~3 min
- **Started:** 2026-12-20T06:10:34Z
- **Completed:** 2026-12-20T06:13:06Z
- **Tasks:** 2
- **Files modified:** 2

## Accomplishments
- `test/contract/tarball_test.exs` derives its expected asset set from `Mix.Project.config()[:package][:files]`, so it is green before the assets exist, green while the CSS exists but is not yet packaged, and strict once both are listed.
- The `priv/` rejection control is preserved: `priv/static/app.js`, `test/x.exs`, `.DS_Store` and `lib/x.beam` are still denied, and `lib/.DS_Store` no longer reports a false `:missing` on a developer checkout.
- `test/contract/mount_literal_ast_test.exs` finds the Book through the `live_session` session value (map now, `{Fablebook.Router, :__session__, [book | _]}` later) instead of the first router `get`, so the future asset routes cannot shadow it.

## Task Commits

Each task was committed atomically:

1. **Task 1: Sequence the tarball asset allowlist** - `185d50a` (test)
2. **Task 2: Make the mount AST test session-shape tolerant** - `9d19d55` (test)

**Plan metadata:** see the final docs commit for this plan.

## Files Created/Modified
- `test/contract/tarball_test.exs` - Adds `@assets`, derives expected assets from the package `files:` list, exempts `@assets` from denial, excludes `.DS_Store` from the `lib` glob, tags the file-checker control `:fast`.
- `test/contract/mount_literal_ast_test.exs` - Rewrites `mounted_book/1` to use `find_live_session_book/1`, matches both session shapes, removes the unused `find_router_get_args/1` clauses.

## Decisions Made
- Expected assets are gated on `mix.exs` package `files:`, not on `File.regular?/1`. The CSS lands in plan 03 before the package list changes in plan 04; a file-existence gate would fail in that window.
- Only `@assets` is exempt from the `priv/` denial rule; `priv/static/app.js` and every other `priv/` path stay rejected.
- ASSET-01 and ASSET-04 remain Pending in `.planning/REQUIREMENTS.md`. This plan updates the contract tests that guard them; plan 25-04 ships the assets, the digest routes and the nonce tags that actually satisfy the requirements.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
- Initial throwaway probe of the session matcher used explicit `do:` syntax, which merges `do:` into the keyword list (two call args) and did not match the `[_, [session: ...], _]` pattern. The real router uses the block form (three call args); re-probing with the block form confirmed both the map and MFA shapes resolve. No production code or test change was needed.

## Verification Evidence
- `mix test test/contract/tarball_test.exs --only fast` → 1 passed, 3 excluded.
- `mix test test/contract/tarball_test.exs --include release` → 4 passed.
- `mix test test/contract/mount_literal_ast_test.exs` → 3 passed.
- `./bin/pre_push` → format, warnings-as-errors compile, `credo --strict` and xref cycles all clean.
- `git diff --name-only <plan base>..HEAD` → only the two `test/contract/` files. No `lib/`, `.github/`, `mix.exs` or `bin/` change.

## Next Phase Readiness
- The test-only contract PR is complete and ADR 0021 compliant (modified `test/contract/` files only).
- Plan 25-03 (CSS) and plan 25-04 (delivery + JS + package `files:`) can land without editing these contract tests again; the allowlist becomes strict automatically when `mix.exs` lists the two assets.

---
*Phase: 25-shipped-asset-contract-and-delivery-channel*
*Completed: 2026-12-20*

## Self-Check: PASSED
- SUMMARY.md exists in the phase directory.
- Task commits `185d50a` and `9d19d55` are ancestors of HEAD.
- Both modified contract test files exist.

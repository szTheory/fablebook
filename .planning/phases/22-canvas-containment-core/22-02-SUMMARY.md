---
phase: 22-canvas-containment-core
plan: 02
subsystem: router
tags: [ctain-01, ctain-04, adr-0003, canvas-route, tracer]
requires: [22-01]
provides:
  - Fablebook.Router.fablebook/3 emits live_session :fablebook_canvas (layout: false) with three canvas routes
  - canvas_pipeline and canvas_root_layout options (NimbleOptions, literal AST)
  - vanilla ConnTest and live/2 proof of the macro-owned canvas URL
affects: [22-03, 22-04, 22-05]
key-files:
  created:
    - hosts/vanilla/test/vanilla_web/canvas_route_test.exs
    - test/fablebook/router_canvas_test.exs
  modified:
    - lib/fablebook/router.ex
    - hosts/vanilla/config/test.exs
    - bin/verify_vanilla_host
key-decisions:
  - "canvas_pipeline adds one pipeline through a nested scope \"/\" (adds no URL prefix, proven by test); naming an enclosing pipeline raises Phoenix's duplicate pipe_through error"
status: complete
commits: 3
plan_head_before: c15a48b8a9db6e14c233eb468dde5f1bbccaa7e6
plan_head_after: 6369f55fb0e9e79f74a1ee7249676e1e91bd16ce
actuals:
  tokens: 14000
  tasks: 3
  commits: 3
completed: 2026-12-09
---

# Phase 22 Plan 02: Macro-owned canvas route Summary

`fablebook/2` now emits the canvas session and routes itself, and a fresh hosts/vanilla serves a Header Scenario at the macro URL through its own pipeline and root layout with no hand-written canvas route.

## Commits
- cab5bc0 feat: canvas live_session and routes in the macro; vanilla test env mounts Fablebook; vanilla ConnTest and live/2 tests
- 1c32c9e feat: canvas_pipeline and canvas_root_layout options; router_canvas_test
- 6369f55 chore: bin/verify_vanilla_host runs the vanilla suite

## Verification
- `(cd hosts/vanilla && MIX_ENV=test mix test ... canvas_route_test.exs --warnings-as-errors)`: 4/4 pass.
- `bin/verify_vanilla_host`: exit 0, 9 vanilla tests pass, 12 s elapsed; vanilla dev compile with warnings as errors passes.
- Root: router_canvas_test (7), mount_literal_ast, banned_calls, style_attr, prod_guard_message, canvas_containment_pins, ci_shape: 307 passed together.
- `mix format --check-formatted`, `mix compile --warnings-as-errors`, `mix credo --strict` (no issues), xref cycles (none): pass.
- ci.yml 247 lines, 3 workflow files; no changes under .github, hosts/operator or test/contract against c15a48b.
- `test/contract/prod_guard_test.exs` (heavy): not-run locally. Hosted exact-head CI is the receipt.
- `bin/verify_operator_host`: not-run locally (hosts/operator/deps absent). The hosted partition-3 step is the "operator passes unchanged" receipt.
- Full root suite and `mix docs --warnings-as-errors`: not-run locally.

## Deviations from Plan
**1. [Rule 1 - Plan assumption] Workbench route in vanilla.** The macro mounts only the catalog route (`/dev/fablebook`); `/book/...` journey routes do not exist in vanilla (the operator hand-writes them), so the plan's `?scenario=` on a journey path 404s. The vanilla tests drive the workbench at the catalog root (default selection) and follow its real iframe src for the 200/csrf/CSP checks, and mount the Header Scenario via a canvas path built from catalog ids (the setup reads ids from `Fablebook.Catalog.load/2`). This stays correct once plan 22-03 adds Stories that sort before Header. Not a new route; no scope change.
**2. Test mechanism.** Plan Test 6 and invalid-option cases compile throwaway routers via `Code.compile_string` in the test; the route-table cases use module-level throwaway routers. `pipe_through` is read with `Phoenix.Router.route_info/4`.

## Known Stubs
None.

## Threat Flags
None. The canvas session sits inside the existing non-prod branch (T-22-04); options are literal-only with NimbleOptions and no eval (T-22-05); vanilla test asserts csrf meta and frame-ancestors on the real iframe src (T-22-06); fallback routes covered (T-22-07).

## Self-Check: PASSED
Files exist; commits cab5bc0, 1c32c9e, 6369f55 on branch gsd/22-02-canvas-route.

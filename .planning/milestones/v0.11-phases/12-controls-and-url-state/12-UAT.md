---
status: complete
phase: 12-controls-and-url-state
source: [12-01-SUMMARY.md, 12-02-SUMMARY.md, 12-03-SUMMARY.md, 12-04-SUMMARY.md]
started: 2026-12-04T23:29:10Z
updated: 2026-12-04T23:56:21.916Z
---

## Current Test

[testing complete]

## Tests

### 1. Validate declared Scenario controls
expected: Validate all six declared Scenario control types and input boundaries.
result: pass
source: automated
coverage_id: D1
verification: `MIX_ENV=test mix test test/fablebook/controls/cast_test.exs`

### 2. Apply accepted edits to the selected Canvas
expected: Accepted edits update the selected Canvas, while invalid drafts stay separate.
result: pass
source: automated
coverage_id: D2
verification: `hosts/operator/test/controls_tracer_test.exs`; `hosts/operator/test/controls_control_test.exs`

### 3. Restore selected Scenario and typed URL state
expected: Round-trip the selected Scenario identity, all fixed URL keys, and exact typed overrides.
result: pass
source: automated
coverage_id: U1
verification: `MIX_ENV=test mix test test/fablebook/controls/cast_test.exs test/fablebook/url_state_test.exs`

### 4. Reject invalid and oversized URL overrides
expected: Accept 2048-byte raw and decoded override payloads; reject 2049 bytes, duplicates, malformed values, and partial maps.
result: pass
source: automated
coverage_id: U2
verification: `test/fablebook/url_state_test.exs`

### 5. Restore URL history and invalid-state recovery
expected: Restore URL state through reload, patch navigation, Back/Forward patches, edit history, and invalid-state recovery.
result: pass
source: automated
coverage_id: U3
verification: `env MIX_ENV=test mix test test/controls_url_test.exs test/controls_control_test.exs test/controls_tracer_test.exs test/catalog_ui_test.exs test/catalog_reload_test.exs`

### 6. Escape hostile URL-derived text
expected: Render hostile URL-derived text as escaped Canvas content.
result: pass
source: automated
coverage_id: U4
verification: `hosts/operator/test/controls_url_test.exs`

### 7. Generate Draft Scenario source
expected: Generate deterministic Draft Scenario source from Cast-accepted overrides and compiled presets using the existing `desc` field.
result: pass
source: automated
coverage_id: C1
verification: `MIX_ENV=test mix test test/fablebook/controls/draft_scenario_test.exs`

### 8. Report copy status and preserve safe source
expected: Show copy success only after clipboard status, disable copying during invalid drafts, and expose safe source on failure.
result: pass
source: automated
coverage_id: C2
verification: `cd hosts/operator && env MIX_ENV=test mix test test/controls_copy_test.exs`

### 9. Reject hostile inputs at runtime boundaries
expected: Reject hostile URL and control inputs at real callback and render boundaries without atom growth, crashes, or unescaped XSS.
result: pass
source: automated
coverage_id: D1
verification: `bin/lane floor test --warnings-as-errors --include prod_guard`; core and floor controls security selectors

### 10. Protect security guards with a negative control
expected: Detect removal of configured Credo bans and protected runtime guards with a failing negative control.
result: pass
source: automated
coverage_id: D2
verification: `bin/lane core test test/contract/controls_security_test.exs test/contract/sweep_evidence_lock_test.exs test/contract/ci_shape_test.exs`

### 11. Enforce independent mutation floors
expected: Enforce independent Cast and URLState mutation floors at or above 80 percent.
result: pass
source: automated
coverage_id: D3
verification: `MIX_ENV=test elixir test/mutation_floor.exs` — Cast 83.61%; URLState 82.54%

### 12. Run mutation floors only on approved CI triggers
expected: Run mutation floors weekly, on dispatch, and on release-please heads without adding them to ordinary pull-request jobs.
result: pass
source: automated
coverage_id: D4
verification: actionlint compatibility check; `test/contract/ci_shape_test.exs`

### 13. Responsive Inspector, Canvas, and media
expected: At 320px, 375px, 768px, 1279px, and 1280px, plus 200% text zoom, controls and selected Canvas/media remain reachable without horizontal page overflow; long labels wrap. If displayed, the clipboard failure source remains labelled, focusable, selectable, and contained within its own code region.
result: skipped
coverage_ids: [D3, C3, D5]
reason: Deferred follow-up: The Owner accepted the residual responsive layout and Canvas/media risk and said, “I just don't have time to do this right now.” The local operator route returned HTTP 200, but the Playwright MCP tab-list call did not return within 31 seconds and the fresh navigation attempt also stalled; both were terminated. The separate agent-browser CLI could not start Chromium with its default launcher or the installed Google Chrome executable. No DOM, viewport measurement, or screenshot was captured. This is accepted unobserved risk, not a visual pass. The host and browser sessions were closed and task temporary files removed.

## Summary

total: 13
passed: 12
issues: 0
pending: 0
skipped: 1
blocked: 0

## Deferred Follow-Ups

- test: 13
  idea: "Responsive Inspector/Canvas/media viewport evidence remains unobserved and is an Owner-accepted residual risk for Phase 12; do not reopen without a concrete regression or newly authorized scope."
  deferred_at: 2026-12-04
  decision: [INT-20261204-07](../../../intent/sources/2026-12-04-07-accept-phase12-responsive-uat-risk.md)

## Gaps

Accepted unverified risk: responsive Inspector/Canvas/media behavior at the listed widths and zoom remains unobserved. It was accepted for this phase under [INT-20261204-07](../../../intent/sources/2026-12-04-07-accept-phase12-responsive-uat-risk.md); do not reopen absent a concrete regression or newly authorized scope.

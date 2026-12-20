# Phase 23: CI headroom and browser runner - Context

**Gathered:** 2026-12-10
**Status:** Ready for planning

<domain>
## Phase Boundary

Free at least 30 lines under the 250-line `ci.yml` cap by moving existing steps into the setup composite or `bin/` scripts, removing no job, gate, pin, `timeout-minutes` or required check. Then record a spike-backed browser runner decision (ADR 0011 amendment or new ADR) that answers Q1 and Q9: runner and exact pin, a missing-baseline guard, and the generated `@playwright/test` fallback. Media emulation, viewport sweeps and visual baselines are out of scope. Requirements: FIDEL-01, FIDEL-02. Intent: INT-20261210-01, INT-20261210-02.

</domain>

<decisions>
## Implementation Decisions

### Decided autonomously
- [CI refactor] Q: "Where do moved steps go?" → Selected: "The setup composite or `bin/` scripts, one refactor-only PR" — a revert restores the old steps
- [CI refactor] Q: "How are contract tests handled?" → Selected: "Any `ci_shape_test` pin change ships first in its own test-only PR with a failing control; the refactor PR touches no `test/contract/**` file" — ADR 0021 and roadmap criterion 2
- [Runner spike] Q: "Where does the spike run?" → Selected: "Locally, against a `hosts/vanilla` canvas URL; each criterion is recorded `pass`, `fail` or `not-run` with a reason" — a spike writes no shipped code
- [Runner spike] Q: "Which criteria?" → Selected: "ADR 0011 criteria relevant to containment (securitypolicyviolation listener, canvas navigation, hook mount); media emulation, viewport, screenshots and sharding recorded `not-run` out of scope" — scope fixed by REQUIREMENTS
- [Decision record] Q: "ADR amendment or new ADR?" → Selected: "Amend ADR 0011 with a dated section; add a new ADR only if the spike reverses the runner" — an amendment is a plain doc edit

### Claude's Discretion
- Exact pin for `phoenix_test_playwright` and Playwright, set by what the spike resolves; STACK.md lists 0.19.0 and Playwright 1.64.1 as the candidates.
- Choice of what to move out of `ci.yml`, subject to the 220-line target and every gate staying.
- The adding of the `phoenix_test_playwright` dev/test dependency is deferred to Phase 24 unless the spike needs it locally; ADR 0018 and the dependency budget test govern it.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `.github/actions/setup/action.yml` composite and the `bin/verify_*` scripts already hold moved steps.
- `test/contract/ci_shape_test.exs` already admits Node in an `e2e` job and rejects a separate e2e workflow.

### Established Patterns
- `ci.yml` is 247 lines; the brand-source, operator-host and vanilla-host checks repeat across `core` and `floor`, and are the main candidates to move.

### Integration Points
- `ci-gate` `needs` list and `hosts/vanilla` canvas routes (Phase 24 builds on both).

</code_context>

<specifics>
## Specific Ideas

No specific requirements - open to standard approaches. Local `act` cannot run the pinned amd64 container on this machine; hosted CI is the receipt.

</specifics>

<deferred>
## Deferred Ideas

None - discussion stayed within phase scope.

</deferred>

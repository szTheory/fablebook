---
phase: "9"
slug: "generate-the-fixed-scenario-bundle"
status: verified
# Counts only open threats at or above workflow.security_block_on (high).
threats_open: 0
asvs_level: 1
created: "2026-11-30"
---

# Phase 9 — Security

> Per-phase security contract for the fixed local Scenario bundle and its development/test boundary.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Pinned public source to local bundle | The command verifies the pinned public repository and projects only reviewed fields and pointers into local output. | Public Scenario fields, sanitized rendered markup, citation metadata |
| Development/test build to production host | The operator Book and bundle task are available only in development and test; production uses the restricted host paths. | Compiled host modules and Mix task lookup |
| Reviewed candidate to hosted CI | The existing core and floor CI lanes run the bundle and operator host suites; the exact-head hosted receipt is retained during delivery. | Reviewed source revision and CI result metadata |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-09-01 | E | Fixed Mix task and Catalog | high | mitigate | Fixed compiled Scenario identity and literal selector are checked; negative selector and argument cases are covered by `hosts/operator/test/bundle_test.exs`. | closed |
| T-09-02 | T | Output directory | high | mitigate | Canonical containment, symlink/traversal rejection, staging, and outside-sentinel checks are covered by the bundle boundary tests. | closed |
| T-09-03 | I | Markup and artifact projection | high | mitigate | The bundle projects approved public fields, sanitizes markup, and tests canaries and host/content separation. | closed |
| T-09-04 | S | Public citation provenance | high | mitigate | The pinned-source verifier gates rendering and tests citation-pointer and artifact parity behavior. | closed |
| T-09-05 | T | Canvas and bundle output | medium | mitigate | The Canvas and bundle share the renderer; bundle and operator host tests check parity and preserved host behavior. | closed |
| T-09-06 | S | Component Contract | high | mitigate | The owner-approved required `:scenario` attr is projected from the Phoenix declaration and checked by the Contract test. | closed |
| T-09-07 | R | Render digest and text golden | medium | mitigate | Reproducibility tests compare clean destinations, verify the digest against sanitized output, and cover changed rendered values and the reviewed golden. | closed |
| T-09-08 | E | Production host artifact | high | mitigate | Core and floor production checks verify Book/task exclusion, dev/test loadability, and the reachable-mount rejection control. | closed |
| T-09-09 | R | Hosted candidate evidence | medium | mitigate | Core/floor bundle and host checks passed locally, on the exact reviewed PR #110 head in [run 46686867353](https://github.com/szTheory/fablebook/actions/runs/46686867353), and on merge `941e670c60bfcffbd084e2ecc228b37e159365b1` in [main run 46689183116](https://github.com/szTheory/fablebook/actions/runs/46689183116). Timing review is recorded in [CI-PERFORMANCE.md](../../../CI-PERFORMANCE.md). | closed |
| T-09-SC | T | Package installation | low | accept | The phase adds no package or Node requirement and retains the existing locked dependencies. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above the configured high threshold count toward `threats_open`.*

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-09-SC | T-09-SC | Reuse the existing pinned dependency set; do not introduce package or Node installation risk for this local bundle. | Approved Phase 9 scope | 2026-11-30 |

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-30 | 10 | 9 | 1 (below high threshold) | execute-phase orchestrator |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer).
- [x] Accepted risks are documented in the Accepted Risks Log.
- [x] `threats_open: 0` confirmed for the configured high-severity blocking threshold.
- [x] `status: verified` set in frontmatter.

**Approval:** verified 2026-11-30

## Security Audit 2026-12-01

| Metric | Count |
|---|---|
| Threats found | 0 |
| Closed | 0 |
| Open | 0 |

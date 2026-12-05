---
phase: "12"
slug: "controls-and-url-state"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-04"
---

# Phase 12 — Security

All planned Phase 12 threat mitigations have implementation and local test evidence. This report covers only the approved Controls and URL State scope; it does not close SEC-04 or the wider guard aggregate.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|-----------|-------------|---------------|
| Browser URL and control input → `BookLive`, `URLState`, and `Cast` | Untrusted values are bounded, parsed, checked against compiled declarations, and escaped before rendering. | Arbitrary binaries, query pairs, typed control strings, UTF-8 text |
| Accepted Scenario values → Draft Scenario source and clipboard | Only allowlisted, typed values and compiled presets enter a fixed serializer; no input is evaluated or written to disk. | Cast-accepted values and browser copy status |
| Credo and mutation contracts → CI gate | Test contracts detect removed bans and guards; mutation floors are independent and run only on approved scheduled/manual/release-please triggers. | Source, lockfiles, test reports, workflow conditions |
| Hex registry → test environment | Muex is exactly pinned and test-only in both core lockfiles. | Test dependency artifact and locked metadata |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-12-01 | Tampering | `Cast` and Scenario control event | high | mitigate | Binary declaration lookup, closed typed parsing, byte caps, and atom-invariance properties; core/floor host selectors passed. | closed |
| T-12-02 | Tampering | Accepted values and invalid draft assigns | high | mitigate | Keep draft text separate from accepted values; connected controls tests preserve the last valid Canvas and URL. | closed |
| T-12-03 | Tampering | URL decoder and `BookLive.handle_params/3` | high | mitigate | Detect duplicate query pairs and validate the complete override set before assignment; malformed state keeps the base Scenario. | closed |
| T-12-04 | Denial of Service | Raw and decoded URL override payloads | high | mitigate | Enforce 2 KiB limits at both boundaries and test exact acceptance/rejection boundaries. | closed |
| T-12-05 | Tampering | URL-derived values and HEEx output | high | mitigate | Keep request strings as data and verify escaped XSS output through connected host tests. | closed |
| T-12-06 | Tampering | `Fablebook.Controls.DraftScenario` | high | mitigate | Fixed allowlisted Elixir literal grammar, string escaping, rejection of unsupported terms, and serializer tests; generated source is not evaluated or written. | closed |
| T-12-07 | Information Disclosure | Copy event, HEEx code block, browser clipboard | high | mitigate | Copy only accepted values and disable during invalid drafts; a regression contract rejects direct or aliased calls to its explicit side-effect module list and all PubSub calls except the existing subscribe in serializer/LiveView, plus named browser storage/network/download APIs in the copy hook, while allowing clipboard writes. This is not a general sandbox. Connected copy selector passed 6 tests. | closed |
| T-12-08 | Tampering | Credo bans and callback/control guards | high | mitigate | New contract checks active registration, known-bad examples, and fail-first removal controls; focused contract selector passed. | closed |
| T-12-09 | Tampering | Mutation floors, locks, and CI schedule | high | mitigate | Independent 80%+ floors, complete reports, exact lock resolution, weekly/manual/release-please condition, and CI shape/actionlint checks. | closed |
| T-12-SC | Tampering | Test-only Muex package and lockfiles (referenced by Plans 12-01 through 12-04) | high | mitigate | Exact 0.13.1 pin is test-only/runtime-false and locked in core and floor files; ADR 0029 records package evidence and scope. | closed |

## Accepted Risks Log

No accepted risks.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-04 | 10 | 10 | 0 | Codex — ASVS L1 mitigation inspection |

## Sign-Off

- [x] All threats have a disposition.
- [x] Accepted risks documented; none were accepted.
- [x] `threats_open: 0` confirmed.
- [x] `status: verified` set in frontmatter.

**Approval:** verified 2026-12-04.

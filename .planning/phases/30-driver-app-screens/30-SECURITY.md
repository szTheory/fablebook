---
phase: "30"
slug: "driver-app-screens"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-22"
---

# Phase 30 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| host-owned source records → driver components | Copy, ids and values cross into HEEx | Canon text and values |
| Scenario attrs → driver root attributes | Literal atoms and strings become `data-*` values | Structured literals |
| driver markup and CSS → host CSP | The page CSP must stay in force | Markup and styles |
| `bin/verify_operator_host` pins → recorded outputs | Manifest, position and compiled-ID pins | Generated artifacts |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-30-01 | Tampering | `StopScreen` rendered strings | high | mitigate | No `Phoenix.HTML.raw/1` in the components (verified absent); HEEx escapes every interpolation; hostile-address test present | closed |
| T-30-02 | Tampering | Driver markup and CSS vs the host CSP | high | mitigate | No `style=`, `<style>`, `phx-*` or `JS.*` in the components (verified absent); `OperatorHost.SecurityHeaders` unchanged | closed |
| T-30-03 | Tampering | `data-*` attribute values on the driver root | medium | mitigate | Values are literal atoms and strings from the Scenario; HEEx escapes attribute values | closed |
| T-30-04 | Information disclosure | Committed fixtures, Story docs and tests | medium | mitigate | Synthetic data; repo-relative paths; no email addresses or absolute home paths (verified) | closed |
| T-30-05 | Repudiation | Citation pointers on each Scenario | medium | mitigate | Pointers resolved against the pinned records (`/stops/2`, `/stops/5`, `/stops/8`); the test asserts the first pointer is the Scenario's `/cases/N` | closed |
| T-30-06 | Tampering | `HandOver` and `FailedReason` rendered strings | high | mitigate | No `raw/1`; the source-lint loop covers both modules; the hostile-address test proves escaping | closed |
| T-30-07 | Tampering | Driver root nesting and identity attributes | low | mitigate | The dispatch returns the delegated root unchanged; the test asserts exactly one `.lx-driver-screen` root per fragment | closed |
| T-30-08 | Repudiation | Invented copy, translated German or a fabricated completed state | medium | mitigate | Copy transcribed verbatim; the Story doc records every deliberate difference; the copy scope test scans rendered text and accessible names | closed |
| T-30-09 | Tampering | `hosts/operator/test/fixtures/manifest/*.json` | medium | mitigate | Regenerated with `mix fablebook.manifest`; `--check` is green; no hand edits | closed |
| T-30-10 | Repudiation | Reload position pin and compiled-ID pin | medium | mitigate | Pins updated from the tools' own output; one `Recorded-Output-Change:` trailer names every change | closed |
| T-30-11 | Tampering | Contract and planning test boundaries | high | mitigate | No `test/contract/**` or `test/planning/**` edit on the phase branch (verified against `origin/main`) | closed |
| T-30-12 | Information disclosure | Fixtures, tests and docs | medium | mitigate | Synthetic data; repo-relative paths; no email addresses or absolute home paths | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above workflow.security_block_on count toward threats_open*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

No accepted risks.

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-22 | 12 | 12 | 0 | gsd-secure-phase (L1, artifact verification) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-22

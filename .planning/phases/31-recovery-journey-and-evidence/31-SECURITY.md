---
phase: "31"
slug: "recovery-journey-and-evidence"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-23"
---

# Phase 31 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| canon journey entry → resolver | Step references and provenance cross into the catalog | Canon ids and strings |
| built Scenarios → journey steps | References resolve against the built catalog | Story/Scenario ids |
| canon values → Journey HEEx | Titles, descriptions and action names render | Canon text |
| session → Journey page | The session supplies the Book, asset base and nonce | Session keys |
| browser → evidence record | Screenshots and review notes stay outside git | Review artifacts |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-31-01 | Tampering | `resolve_journeys/2` | high | mitigate | Closed kind/status sets, nonempty strings, depth-capped parser, fail-closed typed errors | closed |
| T-31-02 | Denial of service | Journey resolution | medium | mitigate | Linear Scenario index, single reduce, inherited size/depth caps | closed |
| T-31-03 | Tampering | Journey ids and references | high | mitigate | All ids stay strings; no `String.to_atom/1` (verified absent); references split and matched | closed |
| T-31-04 | Repudiation | Test-only move | medium | mitigate | Behavior-neutral first commit; every moved assertion reproduced | closed |
| T-31-05 | Tampering | `bin/verify_operator_host` | medium | mitigate | Only the new file added; `ci_scripts_test` keeps the count honest | closed |
| T-31-06 | Tampering | Journey copy in HEEx | high | mitigate | Canon values render through HEEx interpolation; the only `raw/1` calls are the pre-existing canvas render seam, never canon prose | closed |
| T-31-07 | Tampering | Journey page markup | high | mitigate | No `style=` or `<style>` in the Journey page; `StyleAttrTest` scans `lib/**` | closed |
| T-31-08 | Information disclosure | Chrome stylesheet and Journey markup | medium | mitigate | Zero Signal hex in the chrome (verified `0`); `canon_source_test` keeps the brand rule | closed |
| T-31-09 | Tampering | Manifest fixture | medium | mitigate | Regenerated with the manifest task; `--check` current; one `Recorded-Output-Change:` trailer | closed |
| T-31-10 | Tampering | Vanilla fixture canon paths and provenance | high | mitigate | `Canon.resolve_root/2` rejects unsafe paths; provenance hashes verified at load | closed |
| T-31-11 | Spoofing | LongNames session | medium | mitigate | Session returns only `book`, `asset_base`, `csp_nonce_assign_key`, `csp_nonce`; exact key set asserted | closed |
| T-31-12 | Tampering | Route ordering | medium | mitigate | Detail routes precede `*rest` in both routers; asserted | closed |
| T-31-13 | Information disclosure | Fixture token values | low | accept | Synthetic Logistify tokens only; no Signal hex or real brand asset | accepted |
| T-31-14 | Spoofing | Session-derived page data | medium | mitigate | `journey_previews` removed from every provider (verified absent from source) | closed |
| T-31-15 | Repudiation | Long-title regression | medium | mitigate | Wrap, no-ellipsis and no-widening assertions stay; focus preserved through the native anchor | closed |
| T-31-16 | Information disclosure | Chrome and Journey markup | medium | mitigate | Zero Signal hex; the fixture uses synthetic tokens only | closed |
| T-31-17 | Tampering | Session module references | medium | mitigate | Grep gate fails on any `JourneyPreview`/`journey_previews` source reference; only an untracked local crash dump mentions the old name | closed |
| T-31-18 | Spoofing | Cross-frame access | medium | mitigate | Same-origin frames; no `bypass_csp`; the proof reads documents legitimately | closed |
| T-31-19 | Repudiation | Evidence honesty | high | mitigate | Hosted run URL and SHA recorded; local runs supplement; unrun is `not-run` | closed |
| T-31-20 | Information disclosure | Review screenshots and record | medium | mitigate | Screenshots outside git (verified none in git); synthetic data; no PII or home paths | closed |
| T-31-21 | Tampering | `ci.yml` surface | medium | mitigate | No new job; 240 lines and three workflows (verified) | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above workflow.security_block_on count toward threats_open*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| R-31-01 | T-31-13 | The vanilla fixture canon copies synthetic Logistify token values; no Signal hex or real brand asset is introduced | Phase 31 threat model (plan-time disposition) | 2026-12-23 |

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-23 | 21 | 20 | 0 (1 accepted) | gsd-secure-phase (L1, artifact verification) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-23

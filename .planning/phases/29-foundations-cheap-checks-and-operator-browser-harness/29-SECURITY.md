---
phase: "29"
slug: "foundations-cheap-checks-and-operator-browser-harness"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-21"
---

# Phase 29 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| host-owned canon data → library renderer | Canon prose, ids, statuses and difference rows cross into HEEx | Canon text and values |
| catalog.canon → Foundations markup | Token hexes and type values become SVG presentation attributes | Design token values |
| request query → BookLive routing | An untrusted `view` value selects the rendered branch | Untrusted query string |
| board source → stylesheet | Screen modules and CSS declare visual values | Visual literals |
| stylesheet → rendered board | Declarations resolve through `var(--lx-*)` into rendered values | CSS values |
| canon → conformance oracle | Canon token values decide what is allowed | Canon tokens |
| canon data → copy checks | Term `avoid` and voice phrases define forbidden wording | Canon wording |
| rendered board → copy checks | Rendered text and accessible names cross into the matcher | Rendered strings |
| host files → `bin/verify_canon` | Token files and entries are validated at the script boundary | Canon files |
| `bin/verify_e2e` → operator dev server | A background process is started and killed by PID | Process handle |
| browser context → operator CSP | The page CSP must stay in force during the proof | Browser session |
| browser console/page → test Agent | Browser errors cross into the test process only | Test-only error strings |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-29-01 | Tampering / Elevation | Foundations prose rendering | high | mitigate | Escaped paragraphs; no `Phoenix.HTML.raw` in `lib/fablebook/catalog_components/foundations.ex` (verified absent) | closed |
| T-29-02 | Tampering | Foundations swatches and specimens | medium | mitigate | SVG presentation attributes only; `style_attr_test` forbids inline style; no `font-style` (verified) | closed |
| T-29-03 | Tampering | `bin/verify_canon` validation | medium | mitigate | `token_files_check/0`, `bodies_check/1`, `term_avoid_check/1`, `job_title_check/1` fail closed; modes and roots fixed | closed |
| T-29-04 | Tampering | Conformance exception list | medium | mitigate | Literal commented exception list plus negative controls (`#123456`, `37px`) in `canon_conformance_test.exs` | closed |
| T-29-05 | Tampering | Retired-wording matcher | medium | mitigate | NFC normalization, case folding and Unicode word boundaries; seeded violations and the documented `load` exception | closed |
| T-29-06 | Elevation | Browser context CSP | high | mitigate | No `bypass_csp` in the operator browser tests or `bin/verify_e2e`; the operator CSP stays in force | closed |
| T-29-07 | Information Disclosure | Console/page error logger | low | mitigate | `OperatorHost.E2e.JsLogger` and the Agent are test-only; no production path | closed |
| T-29-SC | Tampering | Package installs | low | mitigate | `phoenix_test_playwright == 0.19.0`, test-only, already locked and exercised by `hosts/vanilla`; package audit OK | closed |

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
| 2026-12-21 | 8 | 8 | 0 | gsd-secure-phase (L1, artifact verification) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-21

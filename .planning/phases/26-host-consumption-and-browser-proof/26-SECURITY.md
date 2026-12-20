---
phase: "26"
slug: "host-consumption-and-browser-proof"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-20"
---

# Phase 26 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| browser → host `app.js` | The shipped classic script and the host's deferred script share `window.FablebookHooks` | Static hand-authored code |
| browser → operator `app.js` | The shipped global and the operator's own hooks share one `LiveSocket` map | Static hand-authored code |
| test fixture → LiveView session | A test-only Plug session value crosses into `BookLive` mount | Compile-time literal previews |
| operator session → CSP header | The nonce in the header and the nonce on the tags must match | CSP nonce string |
| dev-only routes → shipped assets | Asset routes are reachable only inside the `dev_routes` block | Public static bytes |
| documentation → host source | The docs claim a path, merge line and options the hosts must carry | Documentation |
| Playwright protocol → test Agent | Console and page-error events are recorded into a test process | Test-only events |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-26-01 | Tampering | `hosts/vanilla/assets/js/app.js` hook registration | high | mitigate | Vanilla merges `window.FablebookHooks` and defines no local hook object; the browser proof asserts all three hooks registered and mounted; the contract test guards the merge | closed |
| T-26-02 | Tampering | shipped digest asset bytes | medium | mitigate | Authored `assets/js/fablebook.js` edited and `priv/static/fablebook.js` rebuilt; the drift test guards byte equality; the plug 404s on a digest mismatch | closed |
| T-26-03 | Tampering | test-only journey preview session | low | accept | Compile-time literal gated on `FABLEBOOK_E2E=1`; `Plug.Session` signs the cookie; no production path reads it | accepted |
| T-26-04 | Information Disclosure | browser error collector | low | accept | The recorder writes only to a test Agent; the assertion is emptiness; no PII is emitted | accepted |
| T-26-05 | Tampering | operator hook registration | high | mitigate | Operator merges `{...window.FablebookHooks}` and defines no local hook object; `bin/verify_operator_host` passes; the contract test guards both hosts | closed |
| T-26-06 | Tampering | CSP nonce mismatch between header and tag | high | mitigate | `SecurityHeaders` assigns the nonce once; `JourneyPreview.session/1` reads the same `conn.assigns[:csp_nonce]`; the render tags carry it | closed |
| T-26-07 | Information Disclosure | dev-only asset routes | medium | mitigate | The routes stay inside `if dev_routes`; the plug 404s on a digest mismatch | closed |
| T-26-08 | Tampering | stale chrome CSS in the operator | low | mitigate | The operator chrome block was removed; the contract test fails if a chrome root selector reappears in the host stylesheet | closed |
| T-26-09 | Repudiation | docs drift from the host | medium | mitigate | The docs drift contract test compares the path, merge line and options against both hosts and the router schema, with a seeded-divergence negative control | closed |
| T-26-10 | Information Disclosure | PII or absolute home paths in docs | medium | mitigate | Paths stay repo-relative or `~/`-relative; a scan of the changed docs finds no home paths or email addresses | closed |
| T-26-SC | Tampering | package installs | high | mitigate | No new package; the existing `playwright@1.64.1` install path is unchanged and the CI image is digest-pinned | closed |

*Status: open · closed · accepted (documented risk)*
*Severity: critical > high > medium > low — only open threats at or above `security_block_on` count toward `threats_open`*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-26-01 | T-26-03 | The journey preview map is a compile-time literal in a test-only plug gated on `FABLEBOOK_E2E=1`; it never runs in production and carries no user data | Phase 26 plan 26-01 threat model | 2026-12-20 |
| AR-26-02 | T-26-04 | The error collector is test-only and asserts emptiness; it emits nothing | Phase 26 plan 26-01 threat model | 2026-12-20 |

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-20 | 11 | 9 | 0 (2 accepted) | Claude (gsd-secure-phase, ASVS L1) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-20

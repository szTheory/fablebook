---
phase: "25"
slug: "shipped-asset-contract-and-delivery-channel"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-20"
---

# Phase 25 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Browser → asset route | A digest path segment crosses into `Fablebook.Assets` | Public static asset bytes |
| Shipped JS → host page | The classic IIFE defines `window.FablebookHooks` for the host to merge | Static hand-authored code |
| Package build → tarball | `mix.exs` `files:` decides what ships | Package file list |
| Router option → session MFA | A compile-time option becomes a per-request nonce assign | CSP nonce string |
| Session → LiveView render | The nonce crosses into the document tags | CSP nonce string |
| Operator host CSS → shipped stylesheet | The extraction crosses the host/chrome boundary | Public CSS rules |
| ADR text → planning guards | Amended docs are read by planning contract tests | Documentation |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-25-01 | Tampering | `assets/js/fablebook.js` and shipped copy | high | mitigate | Static classic IIFE; no `eval`, `new Function`, inline styles or `innerHTML` (grep verified); `style_attr_test` and `asset_js_content_test` pass; nonce'd classic script tag | closed |
| T-25-02 | Tampering | `Fablebook.Assets.call/2` | high | mitigate | Path digest compared to the compile-time MD5; embedded bytes served only on a match; 404 otherwise; immutable header only on a match | closed |
| T-25-03 | Elevation of privilege | CSP nonce on Fablebook tags | high | mitigate | Both Fablebook-authored tags carry `nonce={assigns[assigns.csp_nonce_assign_key]}`; no `unsafe-inline` in `lib/`; the asset response carries no nonce | closed |
| T-25-04 | Tampering | `csp_nonce_assign_key` | high | mitigate | Literal-atom validation rejecting `nil`/`true`/`false`; `assign_new/3` before the nil fallback; custom-key render test; no hardcoded key in the render | closed |
| T-25-05 | Tampering | ADR 0003 amendments block | low | mitigate | One appended bullet; `canvas_claims_test` proves the single-heading and needle contract | closed |
| T-25-06 | Repudiation | ADR 0005/0019 decision text | low | mitigate | Authored, committed, drift and notice terms named exactly; docs match the implementation tests | closed |
| T-25-07 | Tampering | tarball exact-set allowlist | medium | mitigate | Expected assets derive from the package `files:` list; the denied-prefix rule and the `priv/static/app.js` rejection control remain | closed |
| T-25-08 | Repudiation | mount AST matcher | low | mitigate | Matches both session shapes; keeps the exact resolved-Book and caller-located error assertions | closed |
| T-25-09 | Tampering | shipped stylesheet | medium | mitigate | Chrome-only extraction; content test rejects host theme, font-face, body and host-only rules; base rules re-expressed under `.ui-catalog` | closed |
| T-25-10 | Tampering | committed CSS copy | medium | mitigate | Drift test compares authored and committed bytes with a mutated-copy negative control; failure names `bin/build_chrome_assets` | closed |
| T-25-11 | Elevation of privilege | Canvas subject styling | medium | mitigate | Base and reduced-motion rules scoped to `.ui-catalog`/`.canvas-document`; no global universal selector | closed |
| T-25-12 | Tampering | package `files:` allowlist | medium | mitigate | Exactly the two asset paths added; the boundary script permits only the exact old/new lines and self-tests both directions; unlisted paths stay rejected | closed |
| T-25-13 | Tampering | asset base and session MFA | medium | mitigate | Base computed with `scoped_path/2` in emitted code; configured nonce key carried in the session; a hand-wired mount defaults to nil and emits no tags | closed |
| T-25-14 | Elevation of privilege | nonce propagation | high | mitigate | Both session MFAs read `conn.assigns[configured_key]`; the render reads the configured key; the default stays `:csp_nonce` | closed |
| T-25-SC | Tampering | npm/pip/cargo installs | high | mitigate | No package installs; no new dependency; the dependency budget tests and `bin/verify_root_dependency_boundary` pass | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above `security_block_on` count toward `threats_open`*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|

*No accepted risks.*

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-20 | 15 | 15 | 0 | Claude (gsd-secure-phase, ASVS L1) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-20

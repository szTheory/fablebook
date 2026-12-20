---
phase: "24"
slug: "canvas-browser-proofs-and-e2e-lane"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-19"
---

# Phase 24 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Browser to host app | A real Chromium opens the loopback dev endpoint inside the digest-pinned e2e container | Canvas HTML, CSP header, `securitypolicyviolation` events |
| Browser to canvas LiveView | The `FablebookCanvas` hook pushes navigation and event intents over the signed socket | Link/form paths, canvas events |
| CI workflow to shell script | The `e2e` job runs `bin/verify_e2e` and installs npm Playwright | Package bytes, lane env |
| Registry to e2e container | npm `playwright@1.64.1` and the digest-pinned Playwright image | Package bytes, image layers |
| Test tree to production | `test/support` fixtures are compiled only in `:test` | Scenario fixtures, no production route |
| Evidence to decision | `24-VERIFICATION.md` verdicts cite hosted runs | Verdicts, run URLs |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-24-01 | Tampering / Elevation | Browser harness (`hosts/vanilla/test`, `PhoenixTest.Playwright`) | high | mitigate | No CSP-disabling option in the browser test tree; the real response header is read (`canvas_csp_test.exs:55,70,86`; `canvas_route_test.exs:37`) and real violation events are collected and asserted (`canvas_browser_fidelity_test.exs:17-28,96-100,246-278`) | closed |
| T-24-02 | Tampering | `bin/verify_e2e` npm install and the e2e container | high | mitigate | Exact `playwright@1.64.1` with `--no-save --no-package-lock` (`bin/verify_e2e:32`); digest-pinned image (`ci.yml:183`); SHA-pinned checkout (`ci.yml:190`); `cache: 'false'` (`ci.yml:196`); the only other install is the planned `build-essential unzip` job-body step | closed |
| T-24-03 | Tampering | Nonce CSP plug, root layout, `BookLive.assign_defaults/2` | high | mitigate | The plug assigns the nonce and replaces the header (`browser_csp.ex:13-18`); the inline script carries the nonce (`root.html.heex:11`); `assign_new(:csp_nonce, …)` (`book_live.ex:1092`); the positive control proves a nonce-less script is blocked (`canvas_browser_fidelity_test.exs:246-278`); the harness never disables CSP | closed |
| T-24-04 | Information disclosure | CSP directives (`frame-ancestors`, `connect-src`, `base-uri`, `form-action`) | medium | mitigate | `browser_csp.ex:24-30` keeps `frame-ancestors 'self'`, `base-uri 'self'`, `form-action 'self'`, allows only loopback ws origins, and has no `'unsafe-inline'` in `script-src` | closed |
| T-24-05 | Tampering | `fablebook_navigate` event and the hook listener | high | mitigate | Same-origin and http(s) only; excludes `phx-click`/`phx-submit`, `data-phx-link`, `download`, non-`_self` targets and modifier keys (`app.js:41-76`); `is_binary(path)` guard and record-only server clause (`book_live.ex:211-217`); `CanvasLog` clips the path (`canvas_log.ex:32-33,65-72`); the server never navigates | closed |
| T-24-06 | Spoofing | Canvas signed topic and socket origin | medium | mitigate | `CanvasToken` signs and verifies the topic (`canvas_token.ex:38-56`); the event broadcasts only on the signed topic (`book_live.ex:84-90`); the e2e env inherits the endpoint `check_origin` default `true` (no `config/test.exs` override; Phoenix default at `deps/phoenix/lib/phoenix/endpoint.ex:124-125`) | closed |
| T-24-07 | Information disclosure | Cross-document DOM and style leakage | medium | mitigate | Parent-DOM absence assertions and separate sibling/failing pages prove the canvas document is the boundary (`canvas_browser_containment_test.exs:56-82,115-175`) | closed |
| T-24-08 | Tampering | Test fixtures shipping in production | medium | mitigate | `browser_proofs`, `ok_control` and `raises` live in `test/support/adversarial/probe.ex:43-74`; `test/support` compiles only for `:test` (`mix.exs:36-38`); no `lib/` route or production module references them | closed |
| T-24-09 | Repudiation | `24-VERIFICATION.md` verdicts | high | mitigate | The vocabulary is only `pass`/`fail`/`not-run` (`24-VERIFICATION.md:34-43`); every pass cites a hosted run URL (`:26`); unrun checks are `not-run` (`:40-41`); the plan's structural check passes | closed |
| T-24-10 | Tampering | CI gate and lane integrity | high | mitigate | `ci-gate.needs` includes `e2e` and the gate requires every result `success` (`ci.yml:198-206`); the bypass scanner covers every `ci.yml` line (`ci_shape_test.exs:599-608,873-877`); the exact-head hosted run 50552380412 is green | closed |
| T-24-SC | Tampering | npm/Hex package supply chain | high | mitigate | `phoenix_test_playwright == 0.19.0` (`mix.exs:56`) and `playwright@1.64.1` (`bin/verify_e2e:32`); image digest matches `sha256:2f05f8a7…8768f` (`ci.yml:183`); owner approval INT-20261219-01 covers these exact pins | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above workflow.security_block_on count toward threats_open*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

None. Every registered threat is mitigated and closed.

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-19 | 11 | 11 | 0 | claude (secure-phase, L1) |

Audit note: `hosts/vanilla/config/dev.exs:13` keeps `check_origin: false` (the stock Phoenix development convenience). The e2e lane runs under `MIX_ENV=test` (`bin/verify_e2e:26`), where `config/test.exs` sets no override and the endpoint default `true` applies, so T-24-06's origin check is present in the verified environment. This is not a new risk and does not affect `threats_open`.

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-19

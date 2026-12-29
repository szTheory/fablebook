---
phase: "35"
slug: "design-system-as-a-brand-book"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-29"
---

# Phase 35 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

Audited at local head `85e39031`. Its code equals PR 196 head `6ec5452`; the three commits
between them change only `.planning/`.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| test expectations → product behavior | An edited assertion can hide a regression | Host test assertions |
| host Book declaration → catalog build | Adopter-authored data enters the library | `look_book`, `signal_note`, `type_samples` |
| chrome page ↔ Canvas iframe | Catalog ids form a frame URL; the Canvas hook scrolls and marks its frame in the chrome | Story/Scenario ids, focus geometry |
| canon files → chrome markup and SVG | Token names, descriptions and values render | Canon text and values |
| local machine → public repository | Review evidence and PR text are published | Review record, PR body |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-35-01 | Tampering | host test expectations and quality gates | high | mitigate | `35-01-PLAN.md:118-121` ties each changed assertion to an intent id; the branch changes no file in `test/contract`, `test/planning`, `.github`, `bin`, `mix.exs` or a lock file | closed |
| T-35-02 | Tampering | `look_book` option | medium | mitigate | `catalog.ex:448` and `:552-563` check the tuple shape; `look_book.ex:17-18` renders only Scenarios found in the catalog; no atom is built and the component module is only inspected | closed |
| T-35-03 | Tampering | plate titles and provenance | medium | mitigate | HEEx interpolation in `look_book.ex`; no `raw/1` in the Foundations components | closed |
| T-35-04 | Tampering | frame `src` | medium | mitigate | `book_live.ex:742` passes `canvas_path/2`, which encodes both ids (`:1867-1868`); the entry is the compiled Scenario | closed |
| T-35-05 | Information disclosure | tokenless Canvas path | low | accept | R-35-01 | accepted |
| T-35-06 | Denial of service | five Canvas LiveViews on one page | low | accept | R-35-02 | accepted |
| T-35-07 | Tampering | canon text and hex values in SVG | medium | mitigate | HEEx escaping only; `canon/tokens.ex` accepts a color only as `#RRGGBB` or computes it from checked sRGB components | closed |
| T-35-08 | Tampering | chrome CSP | medium | mitigate | No `style=` or `<style>` under `lib/`; `style_attr_test.exs` is unchanged and passes; the new JS sets an attribute and scroll position, not style | closed |
| T-35-09 | Spoofing | invented screen shares | low | mitigate | `palette.ex:250-258` and `:341`: a share prints only when declared or derived by the one-missing rule | closed |
| T-35-10 | Tampering | token values in SVG attributes and captions | medium | mitigate | HEEx escaping only; dimension, duration and easing values are type-checked by the token reader; no inline style | closed |
| T-35-11 | Spoofing | motion caption versus demo | low | mitigate | `foundations_scale_test.exs:96-113` pins the stylesheet to the canon; `scale.ex:142` plays the demo only for timing the stylesheet can draw, which is stricter than the plan | closed |
| T-35-12 | Spoofing | contrast results | medium | mitigate | `foundations.ex:630-638`: `Pass` needs the computed ratio to meet the minimum (the plan said the stated ratio); missing data reads `Not stated`; `canon/contrast.ex` also refuses a canon with a failing pair | closed |
| T-35-13 | Information disclosure | review record, screenshots, PR body | high | mitigate | No image or binary file on the branch; no home path or email address in the added lines, the phase directory or the PR 196 body. The plan's grep gate checks home paths only, not email addresses | closed |
| T-35-14 | Repudiation | recorded evidence | medium | mitigate | Unrun checks are listed as `not-run`. Not every result names its commit: in `35-UAT.md`, three rows of the INT-20261229-03 gate table (`bin/pre_push`, `mix test`, `bin/verify_e2e`) and test 13 name none | open — below high threshold (non-blocking) |
| T-35-15 | Elevation of privilege | merge and release | high | mitigate | The active `main` ruleset requires `ci-gate` with no bypass actor; PR 196 is green and unmerged at `6ec5452` (run 52575394283); no tag, release or workflow change from this phase. Pinning the reviewed head applies at merge | closed |
| T-35-SC | Tampering | npm/pip/cargo installs | high | mitigate | No dependency file changed; `bin/verify_e2e` still installs the pinned `playwright@1.64.1` | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above workflow.security_block_on count toward threats_open*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Unregistered Flags

No Phase 35 SUMMARY has a `## Threat Flags` section. These later additions have no threat ID.
Neither blocks.

| Flag | Surface | Assessment |
|------|---------|------------|
| Canvas keyboard reveal and focus ring (`assets/js/fablebook.js:25-41`, `:99-133`) | The Canvas document now scrolls its parent page and sets `data-fablebook-focus` on its own frame | Both paths return when `window.frameElement` is null, which covers a top-level or cross-origin parent. They write only scroll position and one fixed attribute name, from focus geometry. The listeners are removed in `destroyed()`. `priv/static/fablebook.js` matches the source |
| Book options `signal_note` and `type_samples` | New adopter-authored strings rendered in the chrome | Shape-checked at `catalog.ex:454` and `:460`, rendered through HEEx only. A refusal names the option, not the value. Same controls as T-35-02 and T-35-07 |

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| R-35-01 | T-35-05 | The Canvas route already answers without a token in a dev-only mount (the router macro raises under `:prod`); a token only forwards Canvas events, and this page has no event log | Phase 35 threat model (plan-time disposition) | 2026-12-29 |
| R-35-02 | T-35-06 | Local dev tool. The frames are marked `loading="lazy"`, but at desktop sizes all five load with the page (`35-02-SUMMARY.md`) | Phase 35 threat model (plan-time disposition) | 2026-12-29 |

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-29 | 16 | 13 | 1 non-blocking, 0 blocking (2 accepted) | gsd-security-auditor (L1) |

Run during the audit: `style_attr_test`, `asset_drift_test`, the four `foundations_*` tests and
`catalog_look_book_test` (41 passed). The browser and host lanes were not rerun.

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-29

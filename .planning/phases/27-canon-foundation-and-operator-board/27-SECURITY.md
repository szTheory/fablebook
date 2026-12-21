---
phase: "27"
slug: "canon-foundation-and-operator-board"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-20"
---

# Phase 27 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Canon files → library | Host-owned Markdown/JSON under `hosts/operator/design/` read by `Fablebook.Canon.load/1` | Design knowledge, paths, provenance hashes |
| Pinned brand source → host | Read-only `.cache/brand_sources/logistify-brand` at commit `6189eb2` copied into the host | Token file, two font subsets, two OFL texts |
| Canon → Catalog → Canvas | Resolved canon and Scenario data rendered through HEEx in the host pipeline | Text, ids, status words, citations |
| Host CSS → browser | Same-origin `@font-face` and role properties in `app.css` | Font files, color roles |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-27-01 | Tampering | `Frontmatter.parse/2` | high | mitigate | Rejects anchors, aliases, tags, flow maps, block scalars and directives; the rejection table asserts all five details fields and a nonempty fix | closed |
| T-27-02 | Denial of Service | `Frontmatter.parse/2` | medium | mitigate | 16 KiB/256 KiB/128-key/1000-item/depth-3 caps plus UTF-8 and NUL rejection; the production caller caps files at 1 MiB | closed |
| T-27-03 | Tampering | `Frontmatter.parse/2` | high | mitigate | String keys only; no atom creation in `lib/fablebook/canon/**`; the banned-calls contract check passes | closed |
| T-27-04 | Tampering | `Frontmatter.parse/2` | medium | mitigate | Duplicate keys, unquoted dates and YAML 1.1 booleans are rejected rather than guessed | closed |
| T-27-05 | Repudiation | `Entry.from_frontmatter/2` | medium | mitigate | Every error carries file, line, key, value and a nonempty fix | closed |
| T-27-06 | Tampering | `Tokens.normalize_color/1` | medium | mitigate | srgb components and alpha bounded 0..1; out-of-range fails `:invalid_token_set` | closed |
| T-27-07 | Tampering | `Tokens.normalize_color/1` | medium | mitigate | `hex` must match srgb components within 1/255 | closed |
| T-27-08 | Denial of Service | `Tokens.resolve_aliases/1` | medium | mitigate | Cycle detection, 16-link cap, 1 MiB/depth/token caps before traversal | closed |
| T-27-09 | Tampering | `Scheme.load/2` | medium | mitigate | A present resolver fails closed with the documented fix; never silently ignored | closed |
| T-27-10 | Information Disclosure | `Contrast.check/1` | high | mitigate | All eight pairs recompute with WCAG 2.2; stated ratios within 0.05 and minimums enforced | closed |
| T-27-11 | Tampering | `Layers.merge/2` | high | mitigate | Entry override requires a nonempty Markdown waiver; token override requires a matching `waivers.json` reason | closed |
| T-27-12 | Tampering | `Canon.load/1` | high | mitigate | One caller-facing read-only entry point; source and durable scans forbid cache references and writes | closed |
| T-27-13 | Tampering | `Provenance.verify/2` | high | mitigate | Recomputes every SHA-256 under the host-root base and fails `:canon_invalid` on mismatch; the pinned commit is enforced by the host test, guard and `bin/verify_canon` | closed |
| T-27-14 | Repudiation | `Catalog.normalize_build_result/1` | medium | mitigate | A `%Fablebook.Error{}` clause (and the `normalize_book/2` else) preserves `:canon_invalid` details | closed |
| T-27-15 | Information Disclosure | `hosts/operator/design/**` | medium | mitigate | Four-file font allowlist and asset-type scan; the existing Schibsted files are untouched | closed |
| T-27-16 | Repudiation | Book description and provenance | high | mitigate | Both carry the name-not-cleared notice; the host test and durable guard assert both | closed |
| T-27-17 | Tampering | `DispatchBoard.board/1` | high | mitigate | HEEx escapes every cell; no `raw/1`; a hostile-label test renders through the public component | closed |
| T-27-18 | Tampering | `DispatchBoard.board/1` and `app.css` | medium | mitigate | No inline style attribute; source and fragment scans assert its absence | closed |
| T-27-19 | Elevation | `DispatchBoard.board/1` | medium | mitigate | No LiveView bindings; inert `type="button"` controls; asserted | closed |
| T-27-20 | Elevation | `app.css` fonts | medium | mitigate | Same-origin `/assets/fonts/logistify/`; the host CSP allows `font-src 'self' data:` | closed |
| T-27-21 | Information Disclosure | Board color use | medium | mitigate | Signal orange appears zero times; status is always a word with chip pairs at or above 4.5 in both schemes | closed |
| T-27-22 | Repudiation | Overflow and geometry claims | medium | mitigate | Structural invariants automated; the browser measurement is recorded `not-run`, never claimed as a pass | closed |
| T-27-26 | Repudiation | `bin/verify_canon --check-source` | high | mitigate | Absent or mismatched cache prints `not-run` and exits 0; never prints `pass` | closed |
| T-27-27 | Tampering | `test/contract/canon_source_test.exs` | high | mitigate | The guard lands in its own commit; the commit diff names only the guard file | closed |
| T-27-28 | Repudiation | ADR amendments | medium | mitigate | The docs scan asserts both new headings and the preserved prior text; insert-only diffs | closed |
| T-27-29 | Tampering | `bin/verify_canon` | medium | mitigate | Three fixed modes only; module-constant paths; reads only; exit 2 on anything else | closed |
| T-27-SC | Tampering | Package installs | low | accept | No package-manager install; `mix.exs`, `mix.lock` and `mix.floor.lock` unchanged | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above `workflow.security_block_on` count toward threats_open*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-27-01 | T-27-SC | No package-manager install occurs in this phase; the canon parser, token reader and verifier are stdlib-only own code and the dependency budget check is unchanged. | Phase 27 plan (ASVS L1, low severity) | 2026-12-20 |

*Accepted risks do not resurface in future audit runs.*

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-20 | 27 | 27 | 0 | gsd-security-auditor (ASVS L1) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-20

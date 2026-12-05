---
phase: "13"
slug: "library-scenario-bundle"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-05"
---

# Phase 13 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Rendered Scenario markup to bundle | Host component output is parsed, allowlisted and redacted before it is written | HTML, text, attributes that may carry secrets, paths, tokens |
| Book hook and `enrich/1` to bundle | Host-supplied code runs inside a bounded runner and its output is re-redacted | Host strings, error details |
| `--out` to filesystem | The task writes two files under an approved root | Output path, symlinks |
| Prod build | The task must not exist in a production build | Task module |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-13-01 | Tampering | Four new lock entries | high | mitigate | Test-only `lazy_html` pinned in `mix.exs`; lock lines byte-identical to the operator host lock; boundary script and `deps.unlock --check-unused` in CI; `lib/` never references LazyHTML (ADR 0030) | closed |
| T-13-02 | Tampering | Dependency boundary allowlist | high | mitigate | `bin/verify_root_dependency_boundary` exact-match allowlist with self-test | closed |
| T-13-03 | Elevation of privilege | Task reachable in prod | high | mitigate | `prod_guard_test.exs` asserts the task is absent in a prod build | closed |
| T-13-04 | Repudiation | Contract test beside implementation (ADR 0021) | medium | mitigate | PR-A touches no `lib/` or `.github/`; PR-B/C/D/E touch no `test/contract/` | closed |
| T-13-05 | Tampering | Markup allowlist (`javascript:` URLs) | high | mitigate | `Markup.safe_url?` decodes, strips controls and fails closed on any undecodable reference; padded, hex, legacy and oversized forms tested | closed |
| T-13-06 | Denial of service | Tokenizer/Markup hostile input | medium | mitigate | 131072-byte and 65536-token caps, depth 64, no Regex in the tokenizer | closed |
| T-13-07 | Tampering | Parser differential (tokenizer vs browser) | high | mitigate | Tokenizer fails closed on recovery constructs and never decodes; raw-text elements outside the allowlist; `lazy_html` oracle property | closed |
| T-13-08 | Information disclosure | Runtime attributes in markup | high | mitigate | `id`, `style`, `srcdoc`, `phx-*`, `data-phx-*`, csrf/session and `on*` attributes always dropped | closed |
| T-13-09 | Tampering | URL scheme smuggling via entities | high | mitigate | Same as T-13-05; `Entities.decode` skips leading zeros and `unknown_reference?` flags any reference a browser decodes that it cannot | closed |
| T-13-10 | Information disclosure | Built-in rules over all carriers | high | mitigate | Layer A rules for paths, env, URL credentials, tokens and secrets with mutant-named properties; CR-01 shapes covered | closed |
| T-13-11 | Information disclosure | Secret hidden by entity encoding | high | mitigate | Layer A and Layer B decode before matching; zero-padded numeric, legacy no-semicolon and Windows-1252 references are decoded or refused (`:entity`) | closed |
| T-13-12 | Information disclosure | Hook leaks, unredacts or returns junk | high | mitigate | Built-ins run before and after the hook; hook failures become `redact_hook` errors without input; hook also covers error detail | closed |
| T-13-13 | Denial of service | Hook or render hang | medium | mitigate | Bounded runner kills on timeout and flushes late results | closed |
| T-13-14 | Denial of service | ReDoS on 128 KB input | medium | mitigate | Bounded quantifiers, lazy capped PEM match, byte cap before rules, adversarial table tests | closed |
| T-13-15 | Tampering | `--out` traversal or symlink escape | high | mitigate | Strict descendant check, lexical walk and lstat chain in `Publish`; typed `:path_rejected` | closed |
| T-13-16 | Tampering | Check-then-write race | medium | mitigate | Chain re-checked before stage and rename; exclusive writes; residual window documented (task moduledoc) | closed |
| T-13-17 | Tampering | Overwriting a differing destination | high | mitigate | Only an identical two-file directory is a no-op; anything else is refused | closed |
| T-13-18 | Information disclosure | Partial output after Layer B failure | high | mitigate | Staged verify before rename; failure removes the stage | closed |
| T-13-19 | Repudiation | Rule or check silently removed | medium | mitigate | Mutant-named tests per rule and check; floors in `test/mutation_floor.exs` | closed |
| T-13-20 | Tampering | Selector as atom or module vector | high | mitigate | Exact-string comparison, no `to_atom` or eval; atom-count properties | closed |
| T-13-21 | Information disclosure | Error messages carrying private data | medium | mitigate | `Redact.error` over message and detail; fixed-text selector and publish errors | closed |
| T-13-22 | Tampering | Markdown structure injection | medium | mitigate | Fence sized from the longest backtick run; table cell and code span neutralisation | closed |
| T-13-23 | Denial of service | Hostile Scenario hang or raise | medium | mitigate | Typed `:render_timeout` and `:render_failed` | closed |
| T-13-24 | Information disclosure | Nondeterministic bytes | medium | mitigate | Sorted-key JSON, project-relative source path with home-directory fallback | closed |
| T-13-25 | Tampering | Invalid `bundle:` option | low | mitigate | `Catalog.normalize_book/2` returns `:invalid_attrs` | closed |
| T-13-26 | Tampering | Contract drift from v0.8 | medium | mitigate | Parity test against the operator contract | closed |
| T-13-27 | Elevation of privilege | Task in a prod build | high | mitigate | Compile-time wrap plus runtime refusal; prod probes and `prod_guard_test.exs` | closed |
| T-13-28 | Tampering | `--out` misuse | high | mitigate | Strict option parsing, one `--out`, resolve before render, Book root validation | closed |
| T-13-29 | Information disclosure | v0.8 guarantee regression | high | mitigate | Operator tests and `failed_shipment.md` golden unchanged and run in CI | closed |
| T-13-30 | Repudiation | Mutation floor lowered | medium | mitigate | Floors Tokenizer 100, Markup 100, Redact 100, Publish 82 re-measured after PR-D and PR-E; ratchet-only is review policy with no mechanical guard (caveat) | closed |
| T-13-31 | Tampering | Duplicate or stale task module | low | mitigate | Host task file deleted; host lanes run with `--warnings-as-errors` | closed |
| T-13-32 | Information disclosure | Golden depends on development environment | medium | mitigate | Injected redaction context in the golden test; real-environment rerun equality test | closed |
| T-13-33 | Information disclosure | Uncovered carrier leaks end to end | high | mitigate | End-to-end property scans both files raw and encoded; hook table; Contract fixture | closed |
| T-13-SC | Tampering | npm/pip/cargo installs | high | accept | No such installs in Phase 13; Hex test-only packages covered by T-13-01 (AR-13-01) | closed |

*Status: open · closed · open — below high threshold (non-blocking)*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-13-01 | T-13-SC | No npm, pip or cargo installs in Phase 13. The four Hex packages are root test-only (`runtime: false`), byte-identical to an already CI-built host lock, and recorded in ADR 0030. The Hex legitimacy seam is not-run (it supports only npm, pypi and crates). | plan-time register (13-01-PLAN) | 2026-12-04 |

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-05 | 34 | 31 | 3 | gsd-security-auditor (main 33fca88): T-13-05, T-13-09, T-13-11 open on zero-padded numeric references |
| 2026-12-05 | 3 re-checked | 2 | 1 | gsd-security-auditor (931d459): padded references closed; found legacy no-semicolon and Windows-1252 references still decoded differently from a browser (T-13-11) |
| 2026-12-05 | 1 re-checked | 1 | 0 | Orchestrator probes after the follow-up fix: `&quot`, `&QUOT`, `&amp`, `&#128;` now refused end to end through `Builder.build/2`, and the Layer B tests cover them. Not a third independent audit. |

Evidence notes: the browser behaviour cited comes from the HTML character-reference rules, not from a browser run (not-run). Muex floors were re-measured on the final tree: Tokenizer 100, Markup 100, Redact 100, Publish 82.03. Builder and Entities have no floor.

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-05 (automated audit; no owner sign-off is required for mitigated threats)

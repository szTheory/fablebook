---
phase: "28"
slug: "citation-enforcement-and-operator-state-set"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-21"
---

# Phase 28 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Canon → Catalog | Persona/job citations resolved against the host canon at build | Ids, findings, coverage |
| Scenario metadata → Catalog | Story `section`/`state_classes`/waiver and Scenario waiver are literal compile-time metadata | Strings, atoms, reasons |
| Canon → Canon | Brand and product layers merged; Section titles validated across layers | Markdown entries |
| Board → browser | Pinned copy/ids rendered through HEEx; host CSS roles | Text, ids, status words |
| Script → repo | `bin/verify_canon` reads fixed paths; `--check-source` may read the pinned cache | Canon files, hashes |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-28-01 | Tampering | Story options | medium | mitigate | Closed option keys; literal-only values; nonempty section; duplicate-free known state atoms; compile errors name the option | closed |
| T-28-02 | Tampering | Scenario waiver | medium | mitigate | Only `%{reason: nonempty}` with `map_size == 1`; extra keys rejected | closed |
| T-28-03 | Repudiation | Section grouping | low | mitigate | One `entry_section/1` helper feeds both sidebar and overview | closed |
| T-28-04 | Tampering | Citation resolution | high | mitigate | Exact-string resolution on in-memory persona/job maps; no atom creation, no cache/network read; broken citation fails the build | closed |
| T-28-05 | Repudiation | Citation error details | high | mitigate | `kind`, `id`, `story_id`, `scenario_id`, `file`, `line`, `fix` all present and asserted | closed |
| T-28-06 | Tampering | Missing-citation waiver | high | mitigate | Only the Scenario waiver suppresses; Story waivers never do; waivers counted | closed |
| T-28-07 | Information Disclosure | Coverage report | medium | mitigate | Orphans/uncovered from the real canon; no fabricated entries; canon-less Books `:not_run` | closed |
| T-28-08 | Tampering | Product canon entries | medium | mitigate | Three source-derived entries only; no shipper persona/job/portal; no non-text asset | closed |
| T-28-09 | Tampering | Duplicate Section titles | medium | mitigate | `Entry.validate_set/1` and `Canon.load/1` reject duplicates across the merged layers | closed |
| T-28-10 | Repudiation | Provenance entries | medium | mitigate | The three new files are listed; every loaded file is listed and every listed file exists | closed |
| T-28-11 | Tampering | Board rendering | high | mitigate | HEEx escapes every cell; no `raw/1`; hostile-label test | closed |
| T-28-12 | Elevation | Board interaction | medium | mitigate | No `phx-*`, no `JS.*`, no keyboard model; all new actions are inert `type="button"`; pager/state/note actions carry `tabindex="-1"` and `aria-disabled="true"`; the bulk-bar buttons are intentionally focusable per the approved Phase 27 contract (see Accepted Risks) | open — below high threshold (non-blocking) |
| T-28-13 | Information Disclosure | Board copy | high | mitigate | Only pinned copy/ids/counts/drivers; absent values `Not provided`; exact strings incl. the curly apostrophe | closed |
| T-28-14 | Tampering | State CSS | medium | mitigate | `--lx-*` roles only; no `--fb-`, no Signal hex, no inline style; contract scans | closed |
| T-28-15 | Repudiation | Visual claims | medium | mitigate | Only structural invariants automated; browser geometry `not-run`; no baseline accepted | closed |
| T-28-16 | Repudiation | `--check-source` | high | mitigate | `not-run` with exit 0 on absent/mismatched cache; a failing check prints `fail` and exits 1; self-test 6/6 | closed |
| T-28-17 | Tampering | `bin/verify_canon` | medium | mitigate | Fixed roots; three fixed modes; no path argument; reads only outside `--self-test` | closed |
| T-28-18 | Repudiation | Wiring guard | high | mitigate | The guard is its own test-only branch/PR; no phase commit touched the existing contract tests | closed |
| T-28-19 | Tampering | CI wiring | medium | mitigate | `ci.yml` 240 lines, exactly 3 workflows, one added lint step, no new job | closed |
| T-28-SC | Tampering | Package installs | low | accept | No package-manager install; `mix.exs`/`mix.lock` unchanged | closed |

*Severity: critical > high > medium > low — only open threats at or above `workflow.security_block_on` count toward threats_open.*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-28-01 | T-28-12 | The three bulk-bar buttons are the only focusable controls; this is the approved Phase 27 contract's explicit focus model for a static depiction. They are inert (`type="button"`, no handler, `aria-disabled="true"`), so focusability carries no elevation vector. | Phase 27 approved UI-SPEC; Phase 28 plan | 2026-12-21 |
| AR-28-02 | T-28-SC | No package-manager install occurs; the parser, coverage and verifier are stdlib-only own code. | Phase 28 plan (ASVS L1, low severity) | 2026-12-21 |

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-21 | 20 | 19 | 1 (medium, non-blocking) | gsd-security-auditor (ASVS L1) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-21

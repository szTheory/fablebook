---
phase: "10"
slug: "story-model-and-catalog"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-02"
---

# Phase 10 — Security

> Per-phase security contract for Story declarations, Catalog discovery, connected operator navigation, telemetry, and delivery provenance.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Author declarations to compiled Stories | Author-provided Story and Scenario declarations cross compiler validation before Catalog discovery or rendering. | Module identity, component ownership, authored text, typed slots |
| Book metadata to Catalog | Compiled Book identities and framework ComponentInfo metadata cross a normalization boundary before display. | Component names, subjects, declaration fields, reflection outcomes |
| Browser events to operator state | Route parameters and preview events cross into connected LiveView state; selected content then crosses the HEEx and same-origin Canvas boundaries. | Scenario IDs, declared control values, rendered content |
| Catalog to host telemetry | Start/stop events are visible to arbitrary host telemetry observers. | Fixed event names, bounded measurements, allowlisted metadata |
| Reviewed candidate to hosted checks | The exact candidate runs on core/floor CI and the isolated upstream ComponentInfo canary. | Source revision, framework SHA, check result metadata |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-10-01 | Elevation of privilege | Route and namespace resolution | high | mitigate | Exact Story lookup and Book namespace containment are enforced in `lib/fablebook/catalog.ex`; positive/negative route cases are in `hosts/operator/test/operator_host_test.exs`. | closed |
| T-10-02 | Tampering | Reload completion and stale selection | high | mitigate | Only host-local successful compiler completion with changed membership triggers refresh; connected real-compiler and withheld-signal controls are in `hosts/operator/test/catalog_reload_test.exs`. | closed |
| T-10-03 | Denial of service | Large Catalog | medium | mitigate | 500/5,000-Scenario time and ratio bounds include a scoped `Code` call trace and positive control in `test/fablebook/catalog_performance_test.exs`; core and floor results are in `10-05-SUMMARY.md`. | closed |
| T-10-04 | Tampering | Story declarations and ownership | high | mitigate | Compile-time option validation and source-located errors are in `lib/fablebook/story.ex`; duplicate-owner and route-collision controls are in `hosts/operator/test/catalog_reload_test.exs`. | closed |
| T-10-05 | Tampering | Scenario text and rich slots | high | mitigate | HEEx escaping, typed slots, captured templates, and unsafe-output rejection are verified in `test/fablebook/story_test.exs` and `lib/fablebook/render/slots.ex`. | closed |
| T-10-06 | Tampering | Component metadata shape | high | mitigate | Real and malformed reflection cases are in `test/fablebook/component_info_test.exs`; fixed bundle bytes and digest checks are in `hosts/operator/test/bundle_test.exs`. | closed |
| T-10-07 | Information disclosure | Upstream canary | high | mitigate | The isolated canary checks source bytes and loaded upstream SHA and removes its temporary tree. Exact-head workflow-dispatch run [46965952568](https://github.com/szTheory/fablebook/actions/runs/46965952568) passed 8 tests against LiveView `efd5bd368d4b15d99c07784b7aeaf72604d95c0f`; tracked repository locks were unchanged and temporary files were removed. | closed |
| T-10-08 | Tampering | Failure-only preview update | high | mitigate | Server-side event matching requires the active failed entry, declared control, and finite option index; forged/stale values and two-socket isolation are in `hosts/operator/test/catalog_ui_test.exs`. | closed |
| T-10-09 | Information disclosure | Preview state | high | mitigate | Choices remain in private socket assigns and reset on mount; connected tests cover per-socket isolation and reload clearing. | closed |
| T-10-10 | Elevation of privilege | Development/test operator navigation | high | mitigate | Development routes and reload code are compile-time gated; `bin/verify_operator_host_prod` checks excluded routes/modules and a reachable-mount negative control. | closed |
| T-10-11 | Information disclosure | Observed telemetry | high | mitigate | `lib/fablebook/telemetry.ex` allowlists metadata and converts failures safely; observer checks cover successful and faulting calls in `test/fablebook/telemetry_test.exs`. | closed |
| T-10-12 | Tampering | Event catalogue and error reports | medium | mitigate | Independent emitter omission/wrong-prefix controls and parallel failure checks are in `test/fablebook/telemetry_test.exs` and `test/fablebook/error_test.exs`. | closed |
| T-10-13 | Repudiation | Delivery provenance | medium | mitigate | Current exact-head PR CI [46970591401](https://github.com/szTheory/fablebook/actions/runs/46970591401) and upstream dispatch [46970611565](https://github.com/szTheory/fablebook/actions/runs/46970611565) passed on candidate `0c964ecf5db2aead65a31c15eff096024f987488`. The current-width and ordinary Scenario keyboard review is recorded in `10-BROWSER-REVIEW.md`; Shift+Tab/deep scrolling, empty/fallback visual states, and retained image files remain outstanding. | open — below high threshold (non-blocking) |
| T-10-SC | Tampering | Dependencies | high | mitigate | Root constraints and lockfiles match `main`; the approved LazyHTML dependency is test-only in `hosts/operator/mix.exs` and confined to the two host lockfiles. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above the configured high threshold count toward `threats_open`.*

## Accepted Risks Log

No accepted risks. T-10-13 remains open at medium severity; it was not accepted or reclassified as mitigated. Its current evidence and remaining review limits are recorded in the threat register above.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-02 | 14 | 13 | 1 (below high threshold) | gsd-security-auditor |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer).
- [x] Accepted risks are documented; none were accepted.
- [x] `threats_open: 0` confirmed for the configured high-severity blocking threshold.
- [x] `status: verified` set in frontmatter.

**Approval:** verified 2026-12-02; T-10-13 remains an open, non-blocking evidence gap, with no risk acceptance implied.

## Final delivery evidence — 2026-12-03

T-10-13 is closed by the dated browser and owner acceptance receipts plus passing [PR CI](https://github.com/szTheory/fablebook/actions/runs/47158462291) and [compatibility dispatch](https://github.com/szTheory/fablebook/actions/runs/47158479608) on the exact reviewed head of [PR #114](https://github.com/szTheory/fablebook/pull/114). The additive Journey preview reads compiled, host-authored step data inside the existing development route boundary. Scenario references resolve only within the selected compiled Story. The host mounts the same Canvas endpoints and restricts the fallback to existing typed failures. Current production checks verified route and module exclusion. This closes the phase delivery evidence gap without accepting a new risk or changing broader security gates.

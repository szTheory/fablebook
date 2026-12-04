---
phase: 11-render-seam-rules-and-generated-tests
reviewed: 2026-12-03
asvs_level: 1
block_on: high
threats_open: 0
status: secured
---

# Phase 11 Security Review

## SECURED

**Threats closed:** 16/16 plan entries, including the shared dependency-closure threat repeated in each plan.
**ASVS level:** 1
**Blocking open threats:** 0

| Threat | Plan | Category | Severity | Disposition | Evidence |
|---|---|---|---|---|---|
| T-11-01 | 11-01 | Elevation | high | mitigate | `lib/fablebook/render.ex` validates compiled entries and supported forms, routes attrs/slots through `Slots.build/1`, and returns safe typed failures; `test/fablebook/render_test.exs` covers unsupported subjects and crashes. |
| T-11-02 | 11-01 | Tampering | medium | mitigate | `lib/fablebook/render.ex` removes only the four request-only metadata fields from comparison digests; `test/fablebook/render_test.exs` proves authored IDs, references, dates, values, and markup remain digest-sensitive. |
| T-11-SC | 11-01 | Tampering | high | mitigate | `mix.lock` and `mix.floor.lock` were unchanged by the implementation commit; pinned core and floor checks passed. |
| T-11-03 | 11-02 | Tampering | high | mitigate | `lib/fablebook/rules.ex` binds Waivers to known rule IDs and exact Story/Scenario scopes, validates reasons, and preserves non-passing evidence; `test/fablebook/rules_test.exs` covers unrelated, repeated, blank, and global Waivers. |
| T-11-04 | 11-02 | Information Disclosure | medium | mitigate | `Catalog.relative_source/2` checks absolute paths, project-root containment, and valid lines before returning a relative path; `test/fablebook/catalog_test.exs` covers outside, traversal, ambiguous, and malformed paths. |
| T-11-05 | 11-02 | Spoofing | medium | mitigate | `Rules.resolve_citations/2` matches exact allowed citation kinds and binary IDs against caller-supplied records, and distinguishes unavailable authority from a broken citation; `test/fablebook/rules_test.exs` covers both outcomes. |
| T-11-SC | 11-02 | Tampering | high | mitigate | The implementation adds no dependency; existing stdlib JSON and both pinned lockfiles remain in use. Core and floor suites passed. |
| T-11-06 | 11-03 | Elevation | high | mitigate | `Fablebook.Testing.mount_scenario/2` selects from compiled Book data using exact binary IDs; no input-derived atom conversion is present. `hosts/operator/test/scenario_fixture_test.exs` rejects forged IDs. |
| T-11-07 | 11-03 | Repudiation | medium | mitigate | Generated-case tests assert case cardinality, Scenario identity, source tags, and rule outcomes; the empty-suite and failure paths are checked in `test/fablebook/testing_test.exs` and the operator fixture. |
| T-11-SC | 11-03 | Tampering | high | mitigate | The LiveView test client remains in the existing pinned host test closure; the fixture and both root lanes passed locally. |
| T-11-08 | 11-04 | Information Disclosure | high | mitigate | `Manifest.files/2` projects fixed fields and obtains source data through `Catalog.relative_source/2`; `test/fablebook/manifest_test.exs` rejects absolute project paths and preserves unavailable-source status. |
| T-11-09 | 11-04 | Tampering | medium | mitigate | `Manifest.check_current/3` compares both expected byte strings without rewriting; tests cover stale, missing, and mixed pairs and assert existing bytes stay unchanged. |
| T-11-SC | 11-04 | Tampering | high | mitigate | Manifest serialization uses existing stdlib JSON and unchanged core/floor locks; the stable-byte checks passed on both lanes. |
| T-11-10 | 11-05 | Information Disclosure | high | mitigate | `OperatorHost.Bundle` verifies source pins, sanitizes bounded markup, checks the render digest, and exports relative Scenario provenance. `hosts/operator/test/bundle_test.exs` covers redaction, traversal rejection, source integrity, sanitized parity, and Manifest/test identity. |
| T-11-11 | 11-05 | Elevation | high | mitigate | `bin/verify_operator_host_prod` passed. Its production probe confirms operator routes, Story modules, Bundle modules, and the server are absent from the production build. |
| T-11-SC | 11-05 | Tampering | high | mitigate | No browser/runtime dependency or lockfile change was added; local pinned core and floor suites passed on implementation commit `eac66e4`. |

## Unregistered Flags

None. The phase summaries contain no additional `Threat Flags` entries.

## Scope Notes

This report closes the threat entries from the Phase 11 plans. It does not change the separate project-level SEC-01 or SEC-04 pending stops. Hosted security and CI receipts remain part of the reviewed-PR shipping gate.

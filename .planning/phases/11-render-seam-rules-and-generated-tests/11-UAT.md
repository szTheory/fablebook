---
status: testing
phase: 11-render-seam-rules-and-generated-tests
source:
  - 11-01-SUMMARY.md
  - 11-02-SUMMARY.md
  - 11-03-SUMMARY.md
  - 11-04-SUMMARY.md
  - 11-05-SUMMARY.md
started: 2026-12-04T01:49:51Z
updated: 2026-12-04T01:49:51Z
---

## Current Test

number: 16
name: Confirm the Phase 11 verified outcome
expected: |
  The shared renderer supports both authored Scenario forms in Canvas and detached use; generated tests, isolated mounts, strict rules, and deterministic Manifest output preserve Scenario identity and evidence limits; the fixed Bundle remains sanitized and browser-only Bundle evidence stays not-run; the Dispatcher Screen selects both authored states in the real Canvas iframe; production excludes operator routes and Story modules.
awaiting: owner response to the phase verification summary

## Tests

### 1. The Canvas, detached renderer, and compatibility caller share the compiled Scenario render path while retaining the existing host shell.
expected: Both authored Scenario forms use the shared renderer in the host Canvas and detached path.
result: pass
source: automated
coverage_id: D1

### 2. Both compiled component forms produce safe fragments and distinct typed evidence outcomes; request metadata changes do not mask authored content changes.
expected: Supported forms, typed unsupported outcomes, and authored-content-sensitive digests behave as covered by the render suite.
result: pass
source: automated
coverage_id: D2

### 3. Both authored Screens render in the host Canvas, and the Journey retains its ordered rendered choices and named gaps.
expected: Both Screen states and the Journey's two rendered states and three named gaps are present.
result: pass
source: automated
coverage_id: D3

### 4. Resolved Catalog rows retain Story controls and Waiver declarations, Scenario state/tags/citation IDs, and compiled source locations.
expected: Catalog projections preserve authored metadata and safe relative source locations.
result: pass
source: automated
coverage_id: D1

### 5. The rule evaluator checks the required situation first, validates declared inputs and citations before the subject renders, and returns visible markup or an explicit nonpassing evidence gap.
expected: Invalid evidence is reported at the earliest boundary and missing evidence stays non-passing.
result: pass
source: automated
coverage_id: D2

### 6. Strict, Draft, and reasoned exact-target Waivers preserve rule identity and cannot convert unsupported rendering, missing sources, crashes, or unreached checks into a pass.
expected: Eligible findings change severity only as specified, while evidence failures remain non-passing.
result: pass
source: automated
coverage_id: D3

### 7. Each resolved authored Scenario registers one named, sorted ExUnit case with stable identity and relative source provenance; rule failures retain their earliest boundary.
expected: Generated cases are discoverable and bind the exercised Scenario to its source.
result: pass
source: automated
coverage_id: D1

### 8. Both authored Scenario forms mount on an independent endpoint through the pinned host LiveView test client, with exact selection, isolation, forged-ID rejection, and unchanged redirect results.
expected: The independent fixture mounts both forms and rejects forged Scenario identifiers.
result: pass
source: automated
coverage_id: D2

### 9. The independent fixture and generated cases run in the two existing required operator CI lanes without changing their pins or job structure.
expected: Both pinned host lanes include the same independent fixture checks.
result: pass
source: automated
coverage_id: D3

### 10. Compiled Catalog entries project to deterministic index and component JSON with identity, render evidence, relative provenance, and explicit reflection gaps.
expected: Manifest files preserve stable identity and provenance while reporting unavailable evidence explicitly.
result: pass
source: automated
coverage_id: D1

### 11. The operator Mix task regenerates the committed pair, verifies both files on both lanes, and rejects drift or unknown arguments without rewriting fixtures.
expected: Repeated output is byte-stable; stale output and invalid arguments fail without rewriting committed fixtures.
result: pass
source: automated
coverage_id: D2

### 12. The generated failed_shipment test, committed Manifest, detached renderer, and fixed Bundle share identity, relative source provenance, and sanitized content.
expected: Generated test, Manifest, renderer, and Bundle agree on identity and provenance after existing sanitization.
result: pass
source: automated
coverage_id: D1

### 13. Rules reject placeholder-only output while excluding hidden HTML and CSS content, with isolated strict-failure cases.
expected: Visible placeholder copy fails; hidden markup and CSS content do not count as visible text.
result: pass
source: automated
coverage_id: D2

### 14. Generated Scenario tests bind discoverable case metadata to source and Manifest evidence.
expected: Each generated case resolves to matching source and Manifest evidence.
result: pass
source: automated
coverage_id: D3

### 15. The Dispatcher Screen selects both authored states in its actual Canvas iframe, and the production boundary remains closed.
expected: The real iframe displays both states with its assets; the production build excludes operator routes and Story modules.
result: pass
source: automated
coverage_id: D4

### 16. Confirm the Phase 11 verified outcome
expected: |
  The shared renderer supports both authored Scenario forms in Canvas and detached use; generated tests, isolated mounts, strict rules, and deterministic Manifest output preserve Scenario identity and evidence limits; the fixed Bundle remains sanitized and browser-only Bundle evidence stays not-run; the Dispatcher Screen selects both authored states in the real Canvas iframe; production excludes operator routes and Story modules.
result: pending
source: owner_confirmation

## Summary

total: 16
passed: 15
issues: 0
pending: 1
skipped: 0
blocked: 0

## Gaps

None reported.

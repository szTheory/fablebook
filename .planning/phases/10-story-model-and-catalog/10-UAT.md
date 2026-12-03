---
status: testing
phase: 10-story-model-and-catalog
source:
  - 10-UI-SPEC.md
  - 10-BROWSER-REVIEW.md
  - 10-VERIFICATION.md
---

## Current Test

Owner review of the refreshed Book navigation and Screen/Journey distinction.

## Tests

### 1. Book and Screen navigation
expected: The sidebar names the current Book, desktop navigation remains visible, mobile Browse starts collapsed, and Dispatcher opens the Screen and switches its Canvas states. Journeys opens a collection list, and Dispatcher recovery opens the Journey overview.
result: pass
source: automated and browser
evidence: The [browser receipt](10-BROWSER-REVIEW.md) and the 52-test core/floor operator-host suites verify route selection, Canvas states, and the narrow sidebar behavior.

### 2. Text reflow, focus and fallback
expected: Catalog text and test-only empty and fallback guidance fit narrow viewports at double text size. Keyboard navigation reaches the catalog links and native fallback control.
result: pass
source: browser and connected host tests
evidence: The [text reflow and keyboard follow-up](10-BROWSER-REVIEW.md#text-reflow-and-keyboard-follow-up--2026-12-02) records headless Chrome observations and the bounds of the static fixture run.

### 3. Current visual acceptance
expected: In the owner’s judgment, the UI hierarchy makes it clear which Book is open, which entries are Journeys and Screens, and what is selected.
result: pending
source: owner
evidence: Earlier feedback and corrections are indexed in the [Phase 10 feedback map](../../references/PRODUCT-ROADMAP.md#phase-10-feedback-follow-through). Review the current [Dispatcher Screen](http://127.0.0.1:43991/admin/dev/fablebook/book/operator/screen/dispatcher_screen) and [Journeys listing](http://127.0.0.1:43991/admin/dev/fablebook/book/operator?view=journeys).

## Summary

total: 3
passed: 2
issues: 0
pending: 1
skipped: 0
blocked: 0
